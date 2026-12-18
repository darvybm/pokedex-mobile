// The app's battle engine: Pokémon Showdown's simulator (MIT license,
// https://github.com/smogon/pokemon-showdown, packaged as @pkmn/sim) plus a
// small JSON API. Every function takes and returns JSON strings so the Dart
// side only ever passes text across the JavaScript boundary.
//
// Nothing here decides moves: the app's AI (in Dart) reads `snapshot` and
// answers with `choose`. This file only adds what the AI needs to know, such
// as damage estimates computed with Showdown's own formula.

import {Battle, Dex, Teams, PRNG, toID} from '@pkmn/sim';
import {TeamGenerators} from '@pkmn/randoms';

const FORMAT = 'gen9customgame';
const LEVEL = 100;
const dex = Dex.forFormat(FORMAT);

// ---------------------------------------------------------------- species

/**
 * PokeAPI name -> Showdown species id. PokeAPI names default forms
 * explicitly (`deoxys-normal`, `minior-red-meteor`), Showdown does not, so
 * trailing parts are dropped until a species matches.
 */
function resolveSpecies(name) {
  const parts = name.toLowerCase().split('-');
  for (let n = parts.length; n > 0; n--) {
    const species = dex.species.get(parts.slice(0, n).join(''));
    if (species.exists) return species;
  }
  return null;
}

// ------------------------------------------------------------------- sets

const RECOVERY = new Set([
  'recover', 'roost', 'softboiled', 'slackoff', 'synthesis', 'moonlight',
  'morningsun', 'shoreup', 'milkdrink', 'strengthsap', 'rest',
]);
const SETUP = new Set([
  'swordsdance', 'nastyplot', 'dragondance', 'calmmind', 'bulkup',
  'quiverdance', 'shellsmash', 'irondefense', 'agility', 'coil', 'curse',
  'shiftgear', 'tidyup', 'victorydance', 'tailglow', 'geomancy',
]);
const BANNED_MOVES = new Set([
  'focuspunch', 'lastresort', 'dreameater', 'belch', 'steelroller', 'terablast',
]);
/** Setup moves by the attacking stat they help. */
const SETUP_FOR = {
  atk: ['dragondance', 'swordsdance', 'bulkup', 'coil', 'victorydance', 'shiftgear'],
  spa: ['quiverdance', 'nastyplot', 'calmmind', 'tailglow'],
};

/** Items offered in the set editor, in display order. */
const ITEMS = [
  'leftovers', 'lifeorb', 'choiceband', 'choicespecs', 'choicescarf',
  'focussash', 'heavydutyboots', 'assaultvest', 'rockyhelmet', 'eviolite',
  'expertbelt', 'boosterenergy', 'blacksludge', 'lightclay', 'weaknesspolicy',
  'airballoon', 'sitrusberry', 'lumberry', 'whiteherb', 'loadeddice',
  'covertcloak', 'clearamulet', 'mentalherb', 'redcard', 'ejectbutton',
  'lightball', 'thickclub', 'flameorb', 'toxicorb', 'damprock', 'heatrock',
  'smoothrock', 'icyrock', 'terrainextender', 'quickclaw', 'kingsrock',
  'scopelens', 'widelens', 'zoomlens', 'shellbell', 'bigroot', 'chestoberry',
];

function statProfile(species, moves) {
  let physical = 0;
  let special = 0;
  for (const id of moves) {
    const move = dex.moves.get(id);
    if (move.category === 'Physical') physical++;
    if (move.category === 'Special') special++;
  }
  const base = species.baseStats;
  const attackStat = physical === special
    ? (base.atk >= base.spa ? 'atk' : 'spa')
    : (physical > special ? 'atk' : 'spa');
  return {physical, special, attackStat};
}

const NATURES = {
  // [raised][lowered]
  atk: {spa: 'Adamant', spe: 'Brave', def: 'Lonely', spd: 'Naughty'},
  spa: {atk: 'Modest', spe: 'Quiet', def: 'Mild', spd: 'Rash'},
  spe: {atk: 'Timid', spa: 'Jolly', def: 'Hasty', spd: 'Naive'},
  def: {atk: 'Bold', spa: 'Impish', spe: 'Relaxed', spd: 'Lax'},
  spd: {atk: 'Calm', spa: 'Careful', spe: 'Sassy', def: 'Gentle'},
};

/**
 * Competitive EVs and nature for a role, with explainable rules: attackers
 * max their attacking stat and speed (or HP when bulky), supports max HP and
 * their weaker defence.
 */
function spread(species, moves, role) {
  const {physical, special, attackStat} = statProfile(species, moves);
  const unused = attackStat === 'atk' ? 'spa' : 'atk';
  const base = species.baseStats;
  const attacks = physical + special;
  const bulky = /Bulky|Support/.test(role || '') && !/Fast/.test(role || '');
  const evs = {hp: 0, atk: 0, def: 0, spa: 0, spd: 0, spe: 0};
  let nature;
  if (attacks === 0 || (bulky && attacks <= 1)) {
    const defence = base.def <= base.spd ? 'def' : 'spd';
    evs.hp = 252;
    evs[defence] = 252;
    evs[defence === 'def' ? 'spd' : 'def'] = 4;
    nature = NATURES[defence][attackStat === 'atk' && physical > 0 ? 'spa' : 'atk'];
  } else if (bulky || base.spe < 60) {
    evs.hp = 252;
    evs[attackStat] = 252;
    evs.spd = 4;
    nature = NATURES[attackStat][unused];
  } else {
    evs[attackStat] = 252;
    evs.spe = 252;
    evs.hp = 4;
    nature = /Wallbreaker/.test(role || '') ? NATURES[attackStat][unused] : NATURES.spe[unused];
  }
  const ivs = {hp: 31, atk: 31, def: 31, spa: 31, spd: 31, spe: 31};
  // Special attackers lower Attack to take less confusion and Foul Play damage.
  if (physical === 0 && !moves.some(id => ['foulplay', 'bodypress'].includes(id))) ivs.atk = 0;
  return {evs, ivs, nature};
}

/** Score of a damaging move for the fallback builder. */
function moveScore(species, move, attackStat) {
  if (move.category === 'Status' || !move.basePower) return 0;
  if (move.isZ || move.isMax || move.flags.charge || move.flags.recharge) return 0;
  if (move.selfdestruct || move.ohko || BANNED_MOVES.has(move.id)) return 0;
  let score = move.basePower;
  if (move.multihit) score *= Array.isArray(move.multihit) ? 3 : move.multihit;
  score *= (move.accuracy === true ? 100 : move.accuracy) / 100;
  if (species.types.includes(move.type)) score *= 1.5;
  const matches = (move.category === 'Physical') === (attackStat === 'atk');
  if (!matches) score *= 0.5;
  if (move.isNonstandard) score *= 0.9;
  if (move.self && move.self.boosts) score *= 0.85;
  if (move.recoil || move.mindBlownRecoil) score *= 0.9;
  return score;
}

/** A reasonable set for Pokémon that Showdown's random sets don't cover. */
function buildSet(species) {
  const pool = [...dex.species.getMovePool(species.id, true)].map(id => dex.moves.get(id));
  const base = species.baseStats;
  const attackStat = base.atk >= base.spa ? 'atk' : 'spa';
  const picked = [];
  const coveredTypes = new Set();
  const candidates = pool
    .map(move => ({move, score: moveScore(species, move, attackStat)}))
    .filter(c => c.score > 0)
    .sort((a, b) => b.score - a.score || a.move.id.localeCompare(b.move.id));
  // One utility slot: a setup move for the stat it attacks with, otherwise
  // a recovery move.
  const known = new Set(pool.map(m => m.id));
  const utilityId = SETUP_FOR[attackStat].find(id => known.has(id)) ||
    [...RECOVERY].filter(id => id !== 'rest').find(id => known.has(id));
  const utility = utilityId ? dex.moves.get(utilityId) : null;
  const attackSlots = utility ? 3 : 4;
  while (picked.length < attackSlots) {
    // Prefer a new type each pick, so the set covers more opponents.
    const next = candidates
      .filter(c => !picked.includes(c.move.id))
      .map(c => ({...c, score: coveredTypes.has(c.move.type) ? c.score * 0.3 : c.score}))
      .sort((a, b) => b.score - a.score || a.move.id.localeCompare(b.move.id))[0];
    if (!next) break;
    picked.push(next.move.id);
    coveredTypes.add(next.move.type);
  }
  if (utility) picked.push(utility.id);
  const moves = picked.length ? picked : ['struggle'];
  const role = utility && SETUP.has(utility.id) ? 'Setup Sweeper' : 'Bulky Attacker';
  const item = species.nfe ? 'Eviolite' : 'Leftovers';
  return {
    species: species.name,
    item,
    ability: species.abilities[0],
    moves,
    role,
    ...spread(species, moves, role),
  };
}

/**
 * The suggested set: Showdown's Random Battle set when there is one (picked
 * with a seed from the species, so it never changes), otherwise our own.
 */
function suggestSet(speciesId) {
  const species = dex.species.get(speciesId);
  if (!species.exists) throw new Error(`Unknown species ${speciesId}`);
  // Battle-only forms (Mega, Primal…) enter as their base form; Megas hold
  // their Mega Stone (or know Dragon Ascent) so they evolve in battle.
  if (species.battleOnly) {
    const base = suggestSet(battleForm(species).id);
    if (species.requiredItem) return {...base, item: toID(species.requiredItem)};
    if (species.requiredMove) {
      const move = toID(species.requiredMove);
      const moves = base.moves.includes(move) ? base.moves : [...base.moves.slice(0, 3), move];
      return {...base, moves};
    }
    return base;
  }
  let set;
  try {
    const seed = `gen5,${[...species.id.padEnd(16, '0')].map(c => (c.charCodeAt(0) % 16).toString(16)).join('').slice(0, 16)}`;
    const generator = TeamGenerators.getTeamGenerator('gen9randombattle', seed);
    const random = generator.randomSet(species.id);
    const moves = random.moves.map(toID);
    set = {
      species: species.name,
      item: random.item,
      ability: random.ability,
      moves,
      role: random.role,
      ...spread(species, moves, random.role),
    };
  } catch {
    set = buildSet(species);
  }
  return {...set, item: toID(set.item), ability: toID(set.ability), level: LEVEL};
}

/** The form a Pokémon enters battle in: Megas and Primals start as base. */
function battleForm(species) {
  if (!species.battleOnly) return species;
  return dex.species.get(Array.isArray(species.battleOnly) ? species.battleOnly[0] : species.battleOnly);
}

function setOptions(speciesId) {
  const species = battleForm(dex.species.get(speciesId));
  const moves = [...dex.species.getMovePool(species.id, true)]
    .map(id => dex.moves.get(id))
    .filter(m => !m.isZ && !m.isMax && m.id !== 'struggle')
    .sort((a, b) => a.name.localeCompare(b.name))
    .map(m => ({
      id: m.id,
      name: m.name,
      type: m.type,
      category: m.category,
      basePower: m.basePower,
      accuracy: m.accuracy === true ? null : m.accuracy,
      pp: m.pp,
      priority: m.priority,
    }));
  const abilities = Object.entries(species.abilities).map(([slot, name]) => ({
    id: toID(name),
    name,
    hidden: slot === 'H',
  }));
  // The species' Mega Stones (and Primal orbs) first, then the usual items.
  const megaFormes = (species.otherFormes || [])
    .map(name => dex.species.get(name))
    .filter(forme => (forme.isMega || forme.isPrimal) && forme.requiredItem);
  const megaStones = megaFormes.map(forme => dex.items.get(forme.requiredItem));
  // What each stone turns the Pokémon into: Mega forms bring their own ability.
  const megas = megaFormes.map(forme => ({
    item: toID(forme.requiredItem),
    species: forme.name,
    ability: forme.abilities['0'],
  }));
  const items = [
    ...megaStones.map(i => ({id: i.id, name: i.name, mega: true})),
    ...ITEMS.map(id => dex.items.get(id)).map(i => ({id: i.id, name: i.name})),
  ];
  // Names of every real item, for sets that hold one outside the list above.
  const itemNames = Object.fromEntries(
    dex.items.all().filter(i => i.exists && i.isNonstandard !== 'CAP').map(i => [i.id, i.name]),
  );
  return {species: species.name, types: species.types, baseStats: species.baseStats, moves, abilities, items, itemNames, megas};
}

// ----------------------------------------------------------------- battle

const battles = new Map();
let nextBattleId = 1;

function toShowdownSet(set) {
  return {
    name: set.name || dex.species.get(set.species).baseSpecies,
    species: set.species,
    item: set.item || '',
    ability: set.ability,
    moves: set.moves,
    nature: set.nature || 'Hardy',
    evs: set.evs,
    ivs: set.ivs || {hp: 31, atk: 31, def: 31, spa: 31, spd: 31, spe: 31},
    level: set.level || LEVEL,
    gender: '',
  };
}

function startBattle({seed, p1, p2}) {
  const battle = new Battle({formatid: FORMAT, seed});
  // Players are named by side so the winner reads `p1` or `p2` even when
  // both teams share a name; team names stay in the app.
  battle.setPlayer('p1', {name: 'p1', team: Teams.pack(p1.sets.map(toShowdownSet))});
  battle.setPlayer('p2', {name: 'p2', team: Teams.pack(p2.sets.map(toShowdownSet))});
  // Team preview keeps the order the user gave: the first member leads.
  for (const side of battle.sides) {
    if (side.activeRequest && side.activeRequest.teamPreview) battle.choose(side.id, 'default');
  }
  const id = nextBattleId++;
  battles.set(id, battle);
  return id;
}

/** Abilities that make a whole type harmless; getDamage doesn't check them. */
const ABSORB = {
  flashfire: 'Fire', wellbakedbody: 'Fire', voltabsorb: 'Electric',
  lightningrod: 'Electric', motordrive: 'Electric', waterabsorb: 'Water',
  stormdrain: 'Water', dryskin: 'Water', sapsipper: 'Grass',
  eartheater: 'Ground',
};

/** Abilities that block a status condition (Showdown checks them on set). */
const STATUS_BLOCK = {
  limber: ['par'], insomnia: ['slp'], vitalspirit: ['slp'], sweetveil: ['slp'],
  waterveil: ['brn'], waterbubble: ['brn'], thermalexchange: ['brn'],
  immunity: ['psn', 'tox'], pastelveil: ['psn', 'tox'], magmaarmor: ['frz'],
  comatose: ['par', 'slp', 'brn', 'psn', 'tox', 'frz'],
  purifyingsalt: ['par', 'slp', 'brn', 'psn', 'tox', 'frz'],
};

/** Healing as a fraction of max HP, for moves without `heal` data. */
const HEAL = {
  synthesis: 0.5, moonlight: 0.5, morningsun: 0.5, shoreup: 0.5,
  strengthsap: 0.4, rest: 1, wish: 0.5, lifedew: 0.25, junglehealing: 0.25,
};

const HAZARD_LAYERS = {stealthrock: 1, spikes: 3, toxicspikes: 2, stickyweb: 1};
const REMOVAL = new Set(['defog', 'rapidspin', 'mortalspin', 'tidyup', 'courtchange']);

/**
 * Expected damage of [moveId] from [source] to [target] as a fraction of the
 * target's max HP, using Showdown's formula with a middle damage roll and no
 * critical hit. Randomness is stubbed for the call, so estimating never
 * changes the battle. Results are memoized per snapshot in [cache].
 */
function estimate(battle, source, target, moveId, cache) {
  const key = `${source.side.id}${source.position}|${source.set.name}|${target.set.name}|${target.side.id}|${moveId}`;
  if (cache && cache.has(key)) return cache.get(key);
  const value = rawEstimate(battle, source, target, moveId);
  if (cache) cache.set(key, value);
  return value;
}

function rawEstimate(battle, source, target, moveId) {
  const move = battle.dex.getActiveMove(moveId);
  if (move.category === 'Status' || target.fainted || source.fainted) return 0;
  if (ABSORB[target.ability] === move.type && !move.ignoreAbility && source.ability !== 'moldbreaker') return 0;
  if (move.ohko) return 0;
  const random = battle.random;
  const randomChance = battle.randomChance;
  battle.random = (m, n) => (m === undefined ? 0.5 : n === undefined ? Math.floor((m - 1) / 2) : Math.floor((m + n - 1) / 2));
  battle.randomChance = () => false;
  try {
    const damage = battle.actions.getDamage(source, target, move, true);
    if (!damage) return 0;
    let hits = 1;
    if (move.multihit) {
      hits = Array.isArray(move.multihit)
        ? (source.ability === 'skilllink' || source.item === 'loadeddice' ? move.multihit[1] : 3)
        : move.multihit;
    }
    return Math.round((damage * hits / target.maxhp) * 1000) / 1000;
  } catch {
    return 0;
  } finally {
    battle.random = random;
    battle.randomChance = randomChance;
  }
}

/** Whether a non-damaging [move] from [source] would fail against [target]. */
function blocked(battle, source, target, move, foeSide) {
  const ownSide = source.side;
  if (move.target === 'self' || move.target === 'allySide' || move.target === 'allies') {
    if (move.boosts && move.target === 'self') {
      const ups = Object.entries(move.boosts).filter(([, v]) => v > 0);
      if (ups.length && ups.every(([stat]) => source.boosts[stat] >= 6)) return true;
    }
    if (move.volatileStatus === 'substitute') {
      return !!source.volatiles.substitute || source.hp <= source.maxhp / 4;
    }
    if (move.sideCondition && move.target === 'allySide') return !!ownSide.sideConditions[move.sideCondition];
    return false;
  }
  if (move.sideCondition && move.target === 'foeSide') {
    const state = foeSide.sideConditions[move.sideCondition];
    return !!state && (state.layers || 1) >= (HAZARD_LAYERS[move.sideCondition] || 1);
  }
  if (move.weather) return battle.field.weather === toID(move.weather);
  if (move.pseudoWeather || move.target === 'all') return false;
  if (!target || target.fainted) return true;
  const breaker = ['moldbreaker', 'teravolt', 'turboblaze', 'myceliummight'].includes(source.ability);
  if (target.volatiles.substitute && !move.flags.bypasssub) return true;
  if (!breaker && ['magicbounce', 'goodasgold'].includes(target.ability)) return true;
  if (move.flags.powder && (target.hasType('Grass') || target.ability === 'overcoat' || target.item === 'safetygoggles')) return true;
  if (source.ability === 'prankster' && target.hasType('Dark')) return true;
  if (!target.runImmunity(move.type)) return true;
  if (move.status) {
    if (target.status) return true;
    if (target.side.sideConditions.safeguard) return true;
    if (!target.runStatusImmunity(move.status === 'tox' ? 'psn' : move.status)) {
      if (!(source.ability === 'corrosion' && ['psn', 'tox'].includes(move.status))) return true;
    }
    if (!breaker && (STATUS_BLOCK[target.ability] || []).includes(move.status)) return true;
    if (target.isGrounded() && battle.field.terrain === 'mistyterrain') return true;
    if (move.status === 'slp' && target.isGrounded() && battle.field.terrain === 'electricterrain') return true;
  }
  if (move.volatileStatus && target.volatiles[move.volatileStatus]) return true;
  // Roar and Whirlwind need someone on the bench to drag in.
  if (move.forceSwitch && !foeSide.pokemon.some(pokemon => !pokemon.isActive && !pokemon.fainted)) return true;
  if (move.volatileStatus === 'leechseed' && target.hasType('Grass')) return true;
  if (move.boosts && !move.status) {
    const downs = Object.entries(move.boosts).filter(([, v]) => v < 0);
    if (downs.length && downs.every(([stat]) => target.boosts[stat] <= -6)) return true;
    if (!breaker && ['clearbody', 'whitesmoke', 'fullmetalbody'].includes(target.ability)) return true;
    if (target.item === 'clearamulet') return true;
  }
  return false;
}

/** Priority that abilities add (Prankster, Gale Wings, Triage). */
function priorityBonus(battle, source, move) {
  if (source.ability === 'prankster' && move.category === 'Status') return 1;
  if (source.ability === 'galewings' && move.type === 'Flying' && source.hp === source.maxhp) return 1;
  if (source.ability === 'triage' && (move.heal || move.drain)) return 3;
  if (move.id === 'grassyglide' && battle.field.terrain === 'grassyterrain') return 1;
  return 0;
}

/** What a move does, as far as the AI cares; damage is per opposing slot. */
function moveInfo(battle, source, foeSide, moveId, cache) {
  const move = battle.dex.moves.get(moveId);
  const target = foeSide.active[0];
  const info = {
    id: move.id,
    type: move.type,
    category: move.category,
    accuracy: move.accuracy === true ? 100 : move.accuracy,
    priority: move.priority + priorityBonus(battle, source, move),
    kind: 'other',
    damage: foeSide.pokemon.map(pokemon => estimate(battle, source, pokemon, move.id, cache)),
  };
  if (move.category !== 'Status') {
    info.kind = move.selfSwitch ? 'pivot' : move.forceSwitch ? 'phaze' : 'attack';
    if (move.self && move.self.boosts) info.selfBoosts = move.self.boosts;
    if (move.drain) info.drain = move.drain[0] / move.drain[1];
    if (move.recoil) info.recoil = move.recoil[0] / move.recoil[1];
    if (move.mindBlownRecoil) info.recoil = 0.5;
    if (move.selfdestruct) info.selfKo = true;
    if (move.self && move.self.volatileStatus === 'mustrecharge') info.recharge = true;
    if (move.flags.charge && source.item !== 'powerherb' && !source.volatiles.twoturnmove &&
        !(['solarbeam', 'solarblade'].includes(move.id) && ['sunnyday', 'desolateland'].includes(battle.field.weather))) {
      info.charge = true;
    }
    if (['suckerpunch', 'thunderclap'].includes(move.id)) info.needsFoeAttack = true;
    if (['fakeout', 'firstimpression'].includes(move.id) && source.activeMoveActions > 0) info.blocked = true;
    // The first secondary effect that does something, with its chance as
    // the user's ability and the target's protections leave it.
    const secondary = (move.secondaries || []).find(sec =>
      sec.status || sec.boosts || (sec.self && sec.self.boosts) || ['flinch', 'confusion'].includes(sec.volatileStatus));
    if (secondary && source.ability !== 'sheerforce') {
      const shielded = target && (target.ability === 'shielddust' || target.item === 'covertcloak');
      let chance = (secondary.chance || 100) / 100;
      if (source.ability === 'serenegrace') chance = Math.min(1, chance * 2);
      if (!shielded && secondary.status) info.secondaryStatus = secondary.status;
      if (!shielded && secondary.boosts) info.secondaryBoosts = secondary.boosts;
      if (!shielded && ['flinch', 'confusion'].includes(secondary.volatileStatus)) info.secondaryVolatile = secondary.volatileStatus;
      if (secondary.self && secondary.self.boosts) info.secondarySelfBoosts = secondary.self.boosts;
      info.secondaryChance = chance;
    }
    if (move.id === 'knockoff') info.removesItem = true;
    // Outrage, Petal Dance…: locked in for a few turns, then confused.
    if (move.self && move.self.volatileStatus === 'lockedmove') info.rampage = true;
    // High Jump Kick: the user is hurt if it misses.
    if (move.hasCrashDamage) info.crash = true;
    // Fly, Dig, Phantom Force…: out of reach while charging.
    if (['fly', 'bounce', 'dig', 'dive', 'phantomforce', 'shadowforce'].includes(move.id)) info.hides = true;
    // Contact sets off Rough Skin, Rocky Helmet, Static…
    if (move.flags.contact && source.ability !== 'longreach' && source.item !== 'protectivepads' &&
        !(move.flags.punch && source.item === 'punchingglove')) {
      info.contact = true;
    }
    if (move.multihit) {
      info.hits = Array.isArray(move.multihit)
        ? (source.ability === 'skilllink' || source.item === 'loadeddice' ? move.multihit[1] : 3)
        : move.multihit;
    }
    // Chance of a critical hit (Gen 9 stages: 1/24, 1/8, 1/2, always).
    let stage = (move.critRatio || 1) - 1;
    if (source.ability === 'superluck') stage++;
    if (['scopelens', 'razorclaw'].includes(source.item)) stage++;
    if (source.volatiles.focusenergy) stage += 2;
    const shellArmor = target && ['shellarmor', 'battlearmor'].includes(target.ability);
    info.critChance = shellArmor ? 0 : move.willCrit ? 1 : [1 / 24, 1 / 8, 1 / 2, 1][Math.min(stage, 3)];
    // Whether the hit is super effective on each Pokémon (Weakness Policy).
    info.superEffective = foeSide.pokemon.map(pokemon =>
      !pokemon.fainted && pokemon.runImmunity(move.type) && battle.dex.getEffectiveness(move.type, pokemon) > 0);
    if (move.id === 'rapidspin' || move.id === 'mortalspin') info.clearsHazards = true;
    // Future Sight hits two turns later, and only one can be pending.
    if (move.flags.futuremove) {
      info.delayed = true;
      if (target && foeSide.slotConditions[target.position] && foeSide.slotConditions[target.position].futuremove) info.blocked = true;
    }
    return info;
  }
  info.blocked = blocked(battle, source, target, move, foeSide);
  if (move.id === 'sleeptalk') {
    // Works only while asleep (and not waking up this turn), calling one of
    // the user's other moves at random: on average, their mean damage.
    const others = source.moveSlots
      .map(slot => battle.dex.moves.get(slot.id))
      .filter(other => other.id !== 'sleeptalk' && !other.flags.charge && other.id !== 'rest');
    info.kind = 'attack';
    info.category = source.getStat('atk', true, true) >= source.getStat('spa', true, true) ? 'Physical' : 'Special';
    info.damage = foeSide.pokemon.map(pokemon => others.length
      ? others.reduce((sum, other) => sum + estimate(battle, source, pokemon, other.id, cache), 0) / others.length
      : 0);
    info.blocked = source.status !== 'slp' || (source.statusState.time || 0) <= 1;
    return info;
  }
  if (['healbell', 'aromatherapy'].includes(move.id)) {
    info.blocked = !source.side.pokemon.some(pokemon => pokemon.status && !pokemon.fainted);
  }
  if (move.sideCondition && move.target === 'foeSide') {
    info.kind = 'hazard';
    info.condition = move.sideCondition;
  } else if (REMOVAL.has(move.id)) {
    info.kind = 'removal';
    if (move.id === 'tidyup') info.selfBoosts = move.self ? move.self.boosts : {atk: 1, spe: 1};
  } else if (move.heal || HEAL[move.id] || RECOVERY.has(move.id)) {
    info.kind = 'recovery';
    info.heal = move.heal ? move.heal[0] / move.heal[1] : HEAL[move.id] || 0.5;
    // Healing fails at full HP (Wish and Strength Sap don't heal first).
    if (source.hp === source.maxhp && !['wish', 'strengthsap'].includes(move.id)) info.blocked = true;
    // Wish heals at the end of the next turn, one at a time.
    if (move.id === 'wish') {
      info.delayed = true;
      const slot = source.side.slotConditions[source.position];
      if (slot && slot.wish) info.blocked = true;
    }
    if (move.id === 'rest') {
      info.status = 'slp';
      info.blocked = source.hp === source.maxhp || source.status === 'slp' || !source.runStatusImmunity('slp');
    }
  } else if (move.id === 'bellydrum') {
    info.kind = 'setup';
    info.boosts = {atk: 6};
    info.hpCost = 0.5;
    info.blocked = source.boosts.atk >= 6 || source.hp <= source.maxhp / 2;
  } else if (move.id === 'curse' && source.hasType('Ghost')) {
    info.kind = 'curse';
  } else if (move.id === 'painsplit') {
    info.kind = 'painsplit';
  } else if (move.id === 'yawn') {
    info.kind = 'yawn';
    info.blocked = info.blocked || !target || !!target.status || !target.runStatusImmunity('slp') ||
      (STATUS_BLOCK[target.ability] || []).includes('slp');
  } else if (move.id === 'trick' || move.id === 'switcheroo') {
    info.kind = 'trick';
    info.blocked = info.blocked || !target || (!source.item && !target.item) ||
      !itemRemovable(battle, source, true) || !itemRemovable(battle, target, true);
  } else if (move.weather) {
    info.kind = 'weather';
    info.condition = toID(move.weather);
    if (move.id === 'chillyreception') info.kind = 'pivot';
  } else if (move.id === 'curse' && !source.hasType('Ghost')) {
    info.kind = 'setup';
    info.boosts = {atk: 1, def: 1, spe: -1};
    info.blocked = source.boosts.atk >= 6 && source.boosts.def >= 6;
  } else if (move.boosts && move.target === 'self') {
    info.kind = 'setup';
    info.boosts = move.boosts;
  } else if (move.id === 'shellsmash' || move.id === 'filletaway' || move.id === 'clangoroussoul') {
    info.kind = 'setup';
    info.boosts = move.boosts || (move.self && move.self.boosts) || {atk: 2, spa: 2, spe: 2};
  } else if (move.status) {
    info.kind = 'status';
    info.status = move.status;
  } else if (move.volatileStatus === 'leechseed') {
    info.kind = 'leechseed';
  } else if (move.stallingMove) {
    info.kind = 'protect';
  } else if (move.forceSwitch) {
    info.kind = 'phaze';
  } else if (move.volatileStatus === 'substitute') {
    info.kind = 'substitute';
  } else if (move.selfSwitch) {
    info.kind = 'pivot';
  } else if (move.id === 'taunt') {
    info.kind = 'taunt';
  } else if (move.id === 'encore') {
    info.kind = 'encore';
    info.blocked = info.blocked || !target || !target.lastMove || target.lastMove.id === 'encore' || !!target.volatiles.encore;
  } else if (move.id === 'trickroom') {
    info.kind = 'trickroom';
  } else if (move.id === 'haze' || move.id === 'clearsmog') {
    info.kind = 'haze';
  } else if (move.sideCondition && move.target === 'allySide') {
    info.kind = 'screen';
    info.condition = move.sideCondition;
  } else if (move.boosts && move.target !== 'self') {
    info.kind = 'debuff';
    info.boosts = move.boosts;
  }
  return info;
}

function monInfo(battle, pokemon, index) {
  return {
    slot: index + 1,
    species: pokemon.species.name,
    active: !!pokemon.isActive,
    fainted: !!pokemon.fainted,
    types: pokemon.getTypes(),
    hp: pokemon.hp,
    maxhp: pokemon.maxhp,
    status: pokemon.status || null,
    toxicStage: pokemon.status === 'tox' ? pokemon.statusState.stage || 0 : 0,
    sleepTurns: pokemon.status === 'slp' ? pokemon.statusState.time || 0 : 0,
    boosts: {...pokemon.boosts},
    // Speed with boosts and paralysis; Trick Room is applied by the AI.
    speed: pokemon.getStat('spe', false, false),
    ability: pokemon.ability,
    item: pokemon.item,
    physical: pokemon.getStat('atk', true, true) >= pokemon.getStat('spa', true, true),
    volatiles: Object.keys(pokemon.volatiles),
    rockWeakness: battle.dex.getEffectiveness('Rock', pokemon.getTypes()),
    rockImmune: !pokemon.runImmunity('Rock'),
    grounded: !!pokemon.isGrounded(),
    lastMove: pokemon.lastMove ? pokemon.lastMove.id : null,
    // The move Choice items or Encore hold it to, and Encore's turns left.
    lockedMove: pokemon.volatiles.encore ? pokemon.volatiles.encore.move
      : pokemon.volatiles.lockedmove ? pokemon.volatiles.lockedmove.move
        : pokemon.volatiles.choicelock ? pokemon.volatiles.choicelock.move : null,
    lockTurns: pokemon.volatiles.encore ? pokemon.volatiles.encore.duration || 3
      : pokemon.volatiles.lockedmove ? pokemon.volatiles.lockedmove.duration || 1 : 0,
    tauntTurns: pokemon.volatiles.taunt ? pokemon.volatiles.taunt.duration || 3 : 0,
    // Whether Knock Off can take its item.
    itemRemovable: itemRemovable(battle, pokemon, false),
  };
}

/**
 * Whether [pokemon]'s item can be taken (Knock Off) or, with [orEmpty],
 * swapped (Trick: an empty hand can take one).
 */
function itemRemovable(battle, pokemon, orEmpty) {
  if (!pokemon.item) return orEmpty;
  const item = battle.dex.items.get(pokemon.item);
  return pokemon.ability !== 'stickyhold' && !item.megaStone && !item.zMove &&
    !(pokemon.species.requiredItems || []).includes(item.name);
}

function sideConditions(side) {
  const result = {};
  for (const [id, state] of Object.entries(side.sideConditions)) {
    // Hazards report their layers; screens and Tailwind their turns left.
    result[id] = state.layers || state.duration || 1;
  }
  // A pending Wish: turns until it heals, and how much (in HP).
  const wish = side.slotConditions[0] && side.slotConditions[0].wish;
  if (wish) {
    result.wish = wish.duration || 1;
    result.wishHp = Math.round(wish.hp || 0);
  }
  return result;
}

/** Move ids a Pokémon can use now: the request's legal ones when active. */
function usableMoves(pokemon) {
  const request = pokemon.side.activeRequest;
  if (pokemon.isActive && request && request.active && !request.wait) {
    return request.active[0].moves.filter(slot => !slot.disabled && slot.pp !== 0).map(slot => slot.id);
  }
  return pokemon.moveSlots.filter(slot => slot.pp > 0).map(slot => slot.id);
}

/** Best damage of each Pokémon of [side] on each of the other side's. */
function hitTable(battle, side, cache) {
  const hit = [];
  const cost = [];
  const type = [];
  const priority = [];
  const quick = [];
  const quickCost = [];
  for (const source of side.pokemon) {
    const rows = [[], [], [], [], [], []];
    for (const target of side.foe.pokemon) {
      let best = 0;
      let bestId = null;
      // The strongest move that goes first (Aqua Jet, Sucker Punch…).
      let fast = 0;
      let fastId = null;
      if (!source.fainted && !target.fainted) {
        for (const id of usableMoves(source)) {
          const damage = estimate(battle, source, target, id, cache);
          if (damage > best) {
            best = damage;
            bestId = id;
          }
          if (damage > fast && !['fakeout', 'firstimpression'].includes(id) &&
              battle.dex.moves.get(id).priority + priorityBonus(battle, source, battle.dex.moves.get(id)) > 0) {
            fast = damage;
            fastId = id;
          }
        }
      }
      rows[0].push(best);
      rows[1].push(bestId ? hitCost(battle, source, target, bestId, best) : 0);
      rows[2].push(bestId ? battle.dex.moves.get(bestId).type : '');
      rows[3].push(bestId ? battle.dex.moves.get(bestId).priority + priorityBonus(battle, source, battle.dex.moves.get(bestId)) : 0);
      rows[4].push(fast);
      rows[5].push(fastId ? hitCost(battle, source, target, fastId, fast) : 0);
    }
    hit.push(rows[0]);
    cost.push(rows[1]);
    type.push(rows[2]);
    priority.push(rows[3]);
    quick.push(rows[4]);
    quickCost.push(rows[5]);
  }
  return {hit, cost, type, priority, quick, quickCost};
}

/**
 * HP the attacker loses per use of [id] on [target], as a fraction of its
 * own max HP: recoil, Life Orb, and contact with Rough Skin, Iron Barbs or
 * a Rocky Helmet.
 */
function hitCost(battle, source, target, id, damage) {
  if (source.ability === 'magicguard') return 0;
  const move = battle.dex.moves.get(id);
  let cost = 0;
  if (move.recoil && source.ability !== 'rockhead') {
    cost += move.recoil[0] / move.recoil[1] * Math.min(damage, 1) * target.maxhp / source.maxhp;
  }
  if (source.item === 'lifeorb' && source.ability !== 'sheerforce') cost += 0.1;
  const contact = move.flags.contact && source.ability !== 'longreach' && source.item !== 'protectivepads' &&
    !(move.flags.punch && source.item === 'punchingglove');
  if (contact) {
    if (['roughskin', 'ironbarbs'].includes(target.ability)) cost += 1 / 8;
    if (target.item === 'rockyhelmet') cost += 1 / 6;
  }
  return Math.round(cost * 1000) / 1000;
}

/**
 * What one side's AI needs to decide: the request (what is allowed), both
 * teams, every legal move of both actives with its damage on each Pokémon of
 * the other side, and the best damage of every Pokémon on every other.
 * Slots follow the side's current order, which `switch N` uses.
 */
function sideSnapshot(battle, side, cache) {
  const request = side.activeRequest;
  const foe = side.foe;
  const me = side.active[0];
  const them = foe.active[0];
  const kind = !request || request.wait
    ? 'wait'
    : request.teamPreview ? 'preview' : request.forceSwitch ? 'switch' : 'move';
  const snapshot = {
    kind,
    myConditions: sideConditions(side),
    foeConditions: sideConditions(foe),
    weather: battle.field.weather || null,
    weatherTurns: battle.field.weather ? battle.field.weatherState.duration || 0 : 0,
    terrain: battle.field.terrain || null,
    trickRoom: !!battle.field.pseudoWeather.trickroom,
    team: side.pokemon.map((pokemon, i) => monInfo(battle, pokemon, i)),
    foeTeam: foe.pokemon.map((pokemon, i) => monInfo(battle, pokemon, i)),
    moves: [],
    foeMoves: [],
    trapped: false,
    foeTrapped: false,
    canMega: false,
  };
  if (kind === 'wait' || kind === 'preview') return snapshot;
  if (kind === 'move') {
    const active = request.active[0];
    snapshot.trapped = !!(active.trapped || active.maybeTrapped);
    snapshot.canMega = !!active.canMegaEvo;
    active.moves.forEach((slot, index) => {
      if (slot.disabled || slot.pp === 0) return;
      snapshot.moves.push({index: index + 1, ...moveInfo(battle, me, foe, slot.id, cache)});
    });
  }
  if (them && !them.fainted) {
    const foeRequest = foe.activeRequest;
    if (foeRequest && foeRequest.active && !foeRequest.wait) {
      snapshot.foeTrapped = !!(foeRequest.active[0].trapped || foeRequest.active[0].maybeTrapped);
    }
    for (const id of usableMoves(them)) snapshot.foeMoves.push(moveInfo(battle, them, side, id, cache));
  }
  const mine = hitTable(battle, side, cache);
  const theirs = hitTable(battle, foe, cache);
  snapshot.hit = mine.hit;
  snapshot.hitCost = mine.cost;
  snapshot.foeHit = theirs.hit;
  snapshot.foeHitCost = theirs.cost;
  snapshot.hitType = mine.type;
  snapshot.foeHitType = theirs.type;
  snapshot.hitPriority = mine.priority;
  snapshot.foeHitPriority = theirs.priority;
  snapshot.quickHit = mine.quick;
  snapshot.foeQuickHit = theirs.quick;
  snapshot.quickCost = mine.quickCost;
  snapshot.foeQuickCost = theirs.quickCost;
  return snapshot;
}

function snapshot(id) {
  const battle = battles.get(id);
  const cache = new Map();
  return {
    turn: battle.turn,
    ended: battle.ended,
    p1: sideSnapshot(battle, battle.p1, cache),
    p2: sideSnapshot(battle, battle.p2, cache),
  };
}

function choose(id, choices) {
  const battle = battles.get(id);
  const rejected = [];
  // Read every request first: one side's choice can complete the turn
  // (when the other side is waiting), and a choice must never land on the
  // next turn's request.
  const pending = battle.sides
    .map(side => [side, side.activeRequest])
    .filter(([, request]) => request && !request.wait);
  for (const [side, request] of pending) {
    if (battle.ended || side.activeRequest !== request) continue;
    const choice = request.teamPreview ? 'default' : choices[side.id];
    // An illegal choice (which the AI shouldn't make) falls back to the
    // first legal option instead of stalling the battle.
    if (!choice || !battle.choose(side.id, choice)) {
      if (choice && choice !== 'default') rejected.push(`${side.id}: ${choice} (${side.choice.error})`);
      side.clearChoice();
      battle.choose(side.id, 'default');
    }
  }
  return {ended: battle.ended, winner: battle.winner || null, turn: battle.turn, rejected};
}

/**
 * The battle log without timestamps (so the same battle logs identically)
 * and without the debug lines damage estimates leave.
 */
function battleLog(id) {
  return battles.get(id).log.filter(line => !line.startsWith('|t:|') && !line.startsWith('|debug|')).join('\n');
}

function endBattle(id) {
  const battle = battles.get(id);
  if (battle && !battle.ended) battle.tie();
  const result = {winner: battle ? battle.winner || null : null};
  battles.delete(id);
  return result;
}

/** Type and category of moves by the names the log uses, for the scene. */
function moveStyles(names) {
  const info = {};
  for (const name of names) {
    const move = dex.moves.get(name);
    if (move.exists) info[name] = {type: move.type.toLowerCase(), category: move.category.toLowerCase()};
  }
  return info;
}

// ------------------------------------------------------------ team text

const STATS = ['hp', 'atk', 'def', 'spa', 'spd', 'spe'];

/** A set as Showdown's text format wants it: display names, full stats. */
function toNamedSet(set) {
  const species = dex.species.get(set.species);
  return {
    name: '',
    species: species.exists ? species.name : set.species,
    item: set.item ? dex.items.get(set.item).name : '',
    ability: dex.abilities.get(set.ability).name,
    moves: set.moves.map(id => dex.moves.get(id).name),
    nature: set.nature,
    gender: '',
    evs: Object.fromEntries(STATS.map(s => [s, (set.evs || {})[s] || 0])),
    ivs: Object.fromEntries(STATS.map(s => [s, (set.ivs || {})[s] ?? 31])),
    level: set.level || LEVEL,
  };
}

/**
 * Teams as Showdown's text format. With headers (for several teams) each
 * team starts with `=== [format] Name ===`, like Showdown's backups.
 */
function exportTeams({teams, headers}) {
  return teams
    .map(team => {
      const body = Teams.export(team.sets.map(toNamedSet)).trim();
      return headers ? `=== [${FORMAT}] ${team.name} ===\n\n${body}` : body;
    })
    .join('\n\n\n');
}

/** PokeAPI's name for a species (`Mr. Mime` -> `mr-mime`). */
function pokeApiName(species) {
  return species.name
    .normalize('NFD')
    .replace(/[̀-ͯ]/g, '')
    .toLowerCase()
    .replace(/[.'’:]/g, '')
    .replace(/\s+/g, '-');
}

/** A set read from text, in the app's terms; null for an unknown species. */
function fromNamedSet(set) {
  const species = dex.species.get(set.species);
  if (!species.exists || species.num <= 0) return null;
  const moves = (set.moves || [])
    // `Hidden Power Ice` is its own move id; looking it up by name would
    // give plain Hidden Power.
    .map(name => (dex.data.Moves[toID(name)] ? toID(name) : dex.moves.get(name).exists ? dex.moves.get(name).id : null))
    .filter(Boolean)
    .slice(0, 4);
  const ability = dex.abilities.get(set.ability || '');
  const item = set.item ? dex.items.get(set.item) : null;
  const nature = dex.natures.get(set.nature || '');
  const evs = Object.fromEntries(STATS.filter(s => (set.evs || {})[s] > 0).map(s => [s, set.evs[s]]));
  const ivs = Object.fromEntries(
    STATS.filter(s => set.ivs && set.ivs[s] !== undefined && set.ivs[s] !== 31).map(s => [s, set.ivs[s]]),
  );
  return {
    number: species.num,
    pokeApiName: pokeApiName(species),
    // Without moves there is no set to keep: the app suggests one.
    set: moves.length === 0 ? null : {
      species: species.name,
      moves,
      ability: ability.exists ? ability.id : toID(species.abilities[0]),
      item: item && item.exists ? item.id : '',
      nature: nature.exists ? nature.name : 'Serious',
      evs,
      ivs,
      level: set.level || LEVEL,
    },
  };
}

/** Reads one or several teams in Showdown's text format. */
function importTeams(text) {
  const blocks = [];
  let current = {name: null, lines: []};
  for (const line of String(text).split(/\r?\n/)) {
    const header = /^===\s*(?:\[[^\]]*\]\s*)?(.*?)\s*===$/.exec(line.trim());
    if (header) {
      if (current.lines.some(l => l.trim())) blocks.push(current);
      current = {name: header[1] || null, lines: []};
    } else {
      current.lines.push(line);
    }
  }
  if (current.lines.some(l => l.trim())) blocks.push(current);
  return blocks
    .map(block => ({
      name: block.name,
      members: (Teams.import(block.lines.join('\n')) || []).map(fromNamedSet).filter(Boolean),
    }))
    .filter(team => team.members.length > 0);
}

// ---------------------------------------------------------------- exports

const api = {
  version: () => ({engine: '@pkmn/sim 0.11.3', format: FORMAT, api: 1}),
  resolve: names => names.map(name => {
    const species = resolveSpecies(name);
    return species ? species.id : null;
  }),
  suggest: speciesId => suggestSet(speciesId),
  options: speciesId => setOptions(speciesId),
  start: setup => startBattle(setup),
  snapshot: id => snapshot(id),
  choose: ({id, choices}) => choose(id, choices),
  log: id => battleLog(id),
  end: id => endBattle(id),
  moveinfo: names => moveStyles(names),
  exportteams: args => exportTeams(args),
  importteams: text => importTeams(text),
};

/** Single entry point: `PokedexBattle.call('suggest', '"charizard"')`. */
globalThis.PokedexBattle = {
  call(method, argsJson) {
    try {
      const fn = api[method];
      if (!fn) throw new Error(`Unknown method ${method}`);
      const args = argsJson === undefined || argsJson === '' ? undefined : JSON.parse(argsJson);
      return JSON.stringify({ok: true, value: fn(args)});
    } catch (error) {
      return JSON.stringify({ok: false, error: String(error && error.stack || error)});
    }
  },
};

// Lets Node tests import the same object.
export const PokedexBattle = globalThis.PokedexBattle;
export {PRNG};
