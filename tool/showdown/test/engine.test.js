import {test} from 'node:test';
import assert from 'node:assert/strict';

import {PokedexBattle} from '../src/engine.js';

function call(method, args) {
  const result = JSON.parse(PokedexBattle.call(method, args === undefined ? '' : JSON.stringify(args)));
  if (!result.ok) throw new Error(result.error);
  return result.value;
}

const seed = `sodium,${'1'.repeat(64)}`;

function team(name, species) {
  return {name, sets: species.map(id => call('suggest', id))};
}

/** Plays a battle choosing each side's strongest estimated move. */
function play(setup) {
  const id = call('start', setup);
  for (let i = 0; i < 1000; i++) {
    const state = call('snapshot', id);
    if (state.ended) break;
    const choices = {};
    for (const side of ['p1', 'p2']) {
      const s = state[side];
      if (s.kind === 'switch') choices[side] = `switch ${s.team.find(m => !m.active && !m.fainted).slot}`;
      if (s.kind === 'move') {
        const best = [...s.moves].sort((a, b) => b.damage[0] - a.damage[0])[0];
        choices[side] = best ? `move ${best.index}` : 'default';
      }
    }
    if (call('choose', {id, choices}).ended) break;
  }
  const log = call('log', id);
  const result = call('end', id);
  return {log, winner: result.winner};
}

test('maps PokeAPI names to Showdown species', () => {
  assert.deepEqual(
    call('resolve', ['charizard', 'raichu-alola', 'deoxys-normal', 'mr-mime', 'minior-red-meteor', 'not-a-pokemon']),
    ['charizard', 'raichualola', 'deoxys', 'mrmime', 'minior', null],
  );
});

test('suggests complete level 100 sets, also for unevolved Pokémon', () => {
  for (const id of ['charizard', 'raichualola', 'bulbasaur', 'magikarp', 'ditto', 'pikachu']) {
    const set = call('suggest', id);
    assert.equal(set.level, 100, id);
    assert.ok(set.moves.length >= 1 && set.moves.length <= 4, id);
    assert.ok(set.ability, id);
    const total = Object.values(set.evs).reduce((a, b) => a + b, 0);
    assert.ok(total <= 510, `${id} EVs ${total}`);
    assert.ok(set.nature, id);
  }
  assert.equal(call('suggest', 'bulbasaur').item, 'eviolite');
  // Stable: the same Pokémon always gets the same suggestion.
  assert.deepEqual(call('suggest', 'charizard'), call('suggest', 'charizard'));
});

test('lists legal moves, abilities and items for the editor', () => {
  const options = call('options', 'charizard');
  const ids = options.moves.map(m => m.id);
  assert.ok(ids.includes('flamethrower'));
  assert.ok(!ids.includes('surf'));
  assert.deepEqual(options.abilities.map(a => a.id), ['blaze', 'solarpower']);
  assert.ok(options.items.some(i => i.id === 'leftovers'));
});

test('offers Mega Stones first and suggests Megas as their base form with the stone', () => {
  const options = call('options', 'charizard');
  assert.deepEqual(options.items.slice(0, 2).map(i => [i.id, i.mega]), [['charizarditex', true], ['charizarditey', true]]);
  assert.equal(call('options', 'charizardmegax').items[0].id, 'charizarditex');
  const mega = call('suggest', 'charizardmegax');
  assert.equal(mega.species, 'Charizard');
  assert.equal(mega.item, 'charizarditex');
  assert.ok(call('suggest', 'rayquazamega').moves.includes('dragonascent'));
});

test('estimates damage with type effectiveness', () => {
  const id = call('start', {
    seed,
    p1: {name: 'A', sets: [call('suggest', 'charizard')]},
    p2: {name: 'B', sets: [call('suggest', 'venusaur')]},
  });
  const state = call('snapshot', id);
  const flamethrower = state.p1.moves.find(m => m.id === 'flamethrower');
  assert.ok(flamethrower.damage[0] > 0.4, `flamethrower ${flamethrower.damage}`);
  // Venusaur's best attack is resisted by Charizard.
  const venusaurBest = Math.max(...state.p2.moves.map(m => m.damage[0]));
  assert.ok(venusaurBest < flamethrower.damage[0]);
  // The tables agree with the moves, from both sides' points of view.
  assert.equal(state.p1.hit[0][0], Math.max(...state.p1.moves.map(m => m.damage[0])));
  assert.deepEqual(state.p1.foeHit, state.p2.hit);
  call('end', id);
});

test('flags status moves that would fail', () => {
  const set = (species, moves, ability, item = '') => ({
    species, moves, ability, item, nature: 'Hardy', level: 100,
    evs: {hp: 0, atk: 0, def: 0, spa: 0, spd: 0, spe: 0},
  });
  const id = call('start', {
    seed,
    p1: {name: 'A', sets: [set('jolteon', ['thunderwave', 'toxic', 'willowisp', 'spore'], 'voltabsorb')]},
    p2: {name: 'B', sets: [set('garchomp', ['earthquake', 'swordsdance', 'protect', 'stealthrock'], 'roughskin')]},
  });
  const blockedIds = state => state.p1.moves.filter(m => m.blocked).map(m => m.id).sort();
  // Garchomp is a Ground type: Thunder Wave can't affect it.
  assert.deepEqual(blockedIds(call('snapshot', id)), ['thunderwave']);
  call('end', id);
});

test('a full battle ends with a winner and repeats exactly with the same seed', () => {
  const setup = {
    seed,
    p1: team('A', ['charizard', 'garchomp', 'gengar', 'ferrothorn', 'pikachu', 'dragonite']),
    p2: team('B', ['blastoise', 'venusaur', 'gyarados', 'tyranitar', 'alakazam', 'snorlax']),
  };
  const first = play(setup);
  const second = play(setup);
  assert.ok(['p1', 'p2'].includes(first.winner), `winner ${first.winner}`);
  assert.equal(first.log, second.log);
  assert.ok(!first.log.includes('|t:|'));
  const other = play({...setup, seed: `sodium,${'2'.repeat(64)}`});
  assert.notEqual(first.log, other.log);
});

test('reports errors instead of throwing across the boundary', () => {
  const result = JSON.parse(PokedexBattle.call('suggest', '"notapokemon"'));
  assert.equal(result.ok, false);
});

test('teams go out and come back through Showdown text', () => {
  const sets = ['charizard', 'mrmime', 'raichualola'].map(id => call('suggest', id));
  sets[0] = {...sets[0], moves: ['hiddenpowerice', 'flamethrower'], ivs: {atk: 0}, level: 50};
  const text = call('exportteams', {teams: [{name: 'Fuego', sets}, {name: 'Otro', sets: [sets[1]]}], headers: true});
  assert.match(text, /^=== \[gen9customgame\] Fuego ===/);
  assert.match(text, /Mr\. Mime/);
  assert.match(text, /Hidden Power \[Ice\]/);

  const teams = call('importteams', text);
  assert.deepEqual(teams.map(t => t.name), ['Fuego', 'Otro']);
  const [charizard, mime, raichu] = teams[0].members;
  assert.equal(charizard.number, 6);
  assert.deepEqual(charizard.set.moves, ['hiddenpowerice', 'flamethrower']);
  assert.deepEqual(charizard.set.ivs, {atk: 0});
  assert.equal(charizard.set.level, 50);
  assert.equal(charizard.set.ability, sets[0].ability);
  assert.equal(mime.pokeApiName, 'mr-mime');
  assert.equal(raichu.pokeApiName, 'raichu-alola');
  assert.equal(raichu.set.item, sets[2].item);
});

test('reads a pasted Showdown team without headers', () => {
  const teams = call('importteams', [
    'Garchomp @ Choice Scarf',
    'Ability: Rough Skin',
    'EVs: 252 Atk / 4 SpD / 252 Spe',
    'Jolly Nature',
    '- Earthquake',
    '- Outrage',
    '',
    'Notamon @ Leftovers',
    '- Tackle',
    '',
    'Pikachu',
  ].join('\n'));
  assert.equal(teams.length, 1);
  assert.equal(teams[0].name, null);
  const [garchomp, pikachu] = teams[0].members;
  assert.deepEqual(garchomp.set.evs, {atk: 252, spd: 4, spe: 252});
  assert.equal(garchomp.set.nature, 'Jolly');
  assert.equal(garchomp.set.item, 'choicescarf');
  assert.equal(pikachu.number, 25);
  assert.equal(pikachu.set, null);
});
