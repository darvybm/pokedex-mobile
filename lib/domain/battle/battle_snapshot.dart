import 'package:flutter/foundation.dart';

/// What a side has to do this turn.
enum DecisionKind {
  /// Pick a move (or switch).
  move,

  /// Send in a Pokémon after one fainted.
  forceSwitch,

  /// Nothing to decide (the other side is choosing).
  wait;

  static DecisionKind fromName(String name) => switch (name) {
    'move' => move,
    'switch' => forceSwitch,
    _ => wait,
  };
}

/// What a move does, as far as the AI cares.
enum MoveKind {
  attack,
  pivot,
  setup,
  recovery,
  hazard,
  removal,
  status,
  leechSeed,
  protect,
  phaze,
  substitute,
  trickRoom,
  haze,
  screen,
  debuff,
  taunt,
  encore,
  painSplit,
  yawn,
  curse,
  trick,
  weather,
  other;

  static MoveKind fromName(String name) => switch (name) {
    'attack' => attack,
    'pivot' => pivot,
    'setup' => setup,
    'recovery' => recovery,
    'hazard' => hazard,
    'removal' => removal,
    'status' => status,
    'leechseed' => leechSeed,
    'protect' => protect,
    'phaze' => phaze,
    'substitute' => substitute,
    'trickroom' => trickRoom,
    'haze' => haze,
    'screen' => screen,
    'debuff' => debuff,
    'taunt' => taunt,
    'encore' => encore,
    'painsplit' => painSplit,
    'yawn' => yawn,
    'curse' => curse,
    'trick' => trick,
    'weather' => weather,
    _ => other,
  };
}

Map<String, int> _ints(Object? json) => {
  if (json is Map<String, dynamic>)
    for (final entry in json.entries) entry.key: (entry.value as num).toInt(),
};

List<String> _strings(Object? json) => [
  if (json is List<dynamic>)
    for (final value in json) value as String,
];

List<double> _doubles(Object? json) => [
  if (json is List<dynamic>)
    for (final value in json) (value as num).toDouble(),
];

int _int(Object? json, [int fallback = 0]) => (json as num?)?.toInt() ?? fallback;

double _double(Object? json) => (json as num?)?.toDouble() ?? 0;

/// A Pokémon of either team, as the engine reports it.
@immutable
class MonState {
  const MonState({
    required this.slot,
    required this.species,
    required this.types,
    required this.hp,
    required this.maxHp,
    required this.speed,
    this.active = false,
    this.fainted = false,
    this.status,
    this.toxicStage = 0,
    this.sleepTurns = 0,
    this.boosts = const {},
    this.ability = '',
    this.item = '',
    this.physical = true,
    this.volatiles = const [],
    this.rockWeakness = 0,
    this.rockImmune = false,
    this.grounded = true,
    this.lastMove,
    this.lockedMove,
    this.lockTurns = 0,
    this.tauntTurns = 0,
    this.itemRemovable = false,
  });

  factory MonState.fromJson(Map<String, dynamic> json) => MonState(
    slot: _int(json['slot'], 1),
    species: json['species'] as String,
    active: json['active'] as bool? ?? false,
    fainted: json['fainted'] as bool? ?? false,
    types: _strings(json['types']),
    hp: _int(json['hp']),
    maxHp: _int(json['maxhp']),
    status: json['status'] as String?,
    toxicStage: _int(json['toxicStage']),
    sleepTurns: _int(json['sleepTurns']),
    boosts: _ints(json['boosts']),
    speed: _int(json['speed']),
    ability: json['ability'] as String? ?? '',
    item: json['item'] as String? ?? '',
    physical: json['physical'] as bool? ?? true,
    volatiles: _strings(json['volatiles']),
    rockWeakness: _int(json['rockWeakness']),
    rockImmune: json['rockImmune'] as bool? ?? false,
    grounded: json['grounded'] as bool? ?? true,
    lastMove: json['lastMove'] as String?,
    lockedMove: json['lockedMove'] as String?,
    lockTurns: _int(json['lockTurns']),
    tauntTurns: _int(json['tauntTurns']),
    itemRemovable: json['itemRemovable'] as bool? ?? false,
  );

  /// 1-based position in the team's current order, for `switch N`.
  final int slot;
  final String species;
  final bool active;
  final bool fainted;
  final List<String> types;
  final int hp;
  final int maxHp;

  /// `brn`, `par`, `slp`, `frz`, `psn` or `tox`; `null` when healthy.
  final String? status;

  /// Turns of bad poison so far (its damage grows each turn).
  final int toxicStage;

  /// Turns left asleep.
  final int sleepTurns;
  final Map<String, int> boosts;

  /// Speed with boosts, paralysis and items (Trick Room not applied).
  final int speed;
  final String ability;
  final String item;

  /// Whether its Attack is at least its Special Attack.
  final bool physical;
  final List<String> volatiles;

  /// Rock effectiveness exponent (-2…2), for Stealth Rock damage.
  final int rockWeakness;
  final bool rockImmune;
  final bool grounded;
  final String? lastMove;

  /// The move a Choice item or Encore holds it to.
  final String? lockedMove;

  /// Encore turns left (0 for a Choice lock, which lasts until it leaves).
  final int lockTurns;

  /// Taunt turns left.
  final int tauntTurns;

  /// Whether Knock Off can take its item.
  final bool itemRemovable;

  bool get alive => !fainted && hp > 0;

  double get hpFraction => maxHp == 0 ? 0 : hp / maxHp;

  bool hasType(String type) => types.contains(type);

  int boost(String stat) => boosts[stat] ?? 0;
}

/// A move one of the active Pokémon may use.
@immutable
class MoveOption {
  const MoveOption({
    required this.index,
    required this.id,
    required this.type,
    required this.kind,
    this.category = 'Status',
    this.accuracy = 100,
    this.priority = 0,
    this.damage = const [],
    this.blocked = false,
    this.status,
    this.condition,
    this.boosts = const {},
    this.selfBoosts = const {},
    this.drain = 0,
    this.recoil = 0,
    this.heal = 0,
    this.hpCost = 0,
    this.selfKo = false,
    this.recharge = false,
    this.charge = false,
    this.needsFoeAttack = false,
    this.clearsHazards = false,
    this.secondaryStatus,
    this.secondaryChance = 0,
    this.secondaryBoosts = const {},
    this.secondarySelfBoosts = const {},
    this.secondaryVolatile,
    this.removesItem = false,
    this.superEffective = const [],
    this.delayed = false,
    this.contact = false,
    this.hits = 1,
    this.critChance = 1 / 24,
    this.rampage = false,
    this.crash = false,
    this.hides = false,
  });

  factory MoveOption.fromJson(Map<String, dynamic> json) => MoveOption(
    index: _int(json['index']),
    id: json['id'] as String,
    type: json['type'] as String,
    kind: MoveKind.fromName(json['kind'] as String),
    category: json['category'] as String? ?? 'Status',
    accuracy: _int(json['accuracy'], 100),
    priority: _int(json['priority']),
    damage: _doubles(json['damage']),
    blocked: json['blocked'] as bool? ?? false,
    status: json['status'] as String?,
    condition: json['condition'] as String?,
    boosts: _ints(json['boosts']),
    selfBoosts: _ints(json['selfBoosts']),
    drain: _double(json['drain']),
    recoil: _double(json['recoil']),
    heal: _double(json['heal']),
    hpCost: _double(json['hpCost']),
    selfKo: json['selfKo'] as bool? ?? false,
    recharge: json['recharge'] as bool? ?? false,
    charge: json['charge'] as bool? ?? false,
    needsFoeAttack: json['needsFoeAttack'] as bool? ?? false,
    clearsHazards: json['clearsHazards'] as bool? ?? false,
    secondaryStatus: json['secondaryStatus'] as String?,
    secondaryChance: _double(json['secondaryChance']),
    secondaryBoosts: _ints(json['secondaryBoosts']),
    secondarySelfBoosts: _ints(json['secondarySelfBoosts']),
    secondaryVolatile: json['secondaryVolatile'] as String?,
    removesItem: json['removesItem'] as bool? ?? false,
    superEffective: [
      for (final v in json['superEffective'] as List<dynamic>? ?? const []) v == true,
    ],
    delayed: json['delayed'] as bool? ?? false,
    contact: json['contact'] as bool? ?? false,
    hits: _int(json['hits'], 1),
    critChance: json['critChance'] == null ? 1 / 24 : _double(json['critChance']),
    rampage: json['rampage'] as bool? ?? false,
    crash: json['crash'] as bool? ?? false,
    hides: json['hides'] as bool? ?? false,
  );

  /// 1-based position for the engine's `move N` choice (mine only).
  final int index;
  final String id;
  final String type;
  final MoveKind kind;
  final String category;
  final int accuracy;
  final int priority;

  /// Damage on each Pokémon of the other team (by slot - 1), as a fraction
  /// of its max HP, with a middle damage roll.
  final List<double> damage;

  /// Whether it would fail right now (immunity, already statused…).
  final bool blocked;

  /// Status it inflicts (`slp`, `brn`…), for status moves and Rest.
  final String? status;

  /// Side condition it sets (`stealthrock`, `reflect`…).
  final String? condition;
  final Map<String, int> boosts;
  final Map<String, int> selfBoosts;
  final double drain;
  final double recoil;

  /// Healing as a fraction of max HP.
  final double heal;

  /// HP the user pays, as a fraction of max HP (Belly Drum).
  final double hpCost;
  final bool selfKo;
  final bool recharge;
  final bool charge;

  /// Fails unless the target attacks this turn (Sucker Punch).
  final bool needsFoeAttack;
  final bool clearsHazards;
  final String? secondaryStatus;

  /// Chance of the secondary effect (status, stat changes, flinch…).
  final double secondaryChance;

  /// Stat changes the secondary effect gives the target.
  final Map<String, int> secondaryBoosts;

  /// Stat changes the secondary effect gives the user (Rapid Spin).
  final Map<String, int> secondarySelfBoosts;

  /// `flinch` or `confusion` from the secondary effect.
  final String? secondaryVolatile;

  /// Takes the target's item (Knock Off).
  final bool removesItem;

  /// Whether the hit is super effective, per opposing slot.
  final List<bool> superEffective;

  /// Hits two turns later (Future Sight).
  final bool delayed;

  /// Makes contact (Rough Skin, Rocky Helmet, Static…).
  final bool contact;

  /// Hits per use (Bullet Seed, Triple Axel…).
  final int hits;

  /// Chance of a critical hit.
  final double critChance;

  /// Locks the user in for a few turns, then confuses it (Outrage).
  final bool rampage;

  /// Hurts the user by half its HP if it misses (High Jump Kick).
  final bool crash;

  /// Out of reach on the charging turn (Fly, Dig, Phantom Force).
  final bool hides;

  bool get hasSecondary =>
      secondaryStatus != null ||
      secondaryBoosts.isNotEmpty ||
      secondarySelfBoosts.isNotEmpty ||
      secondaryVolatile != null;

  bool superEffectiveOn(int slot) =>
      slot >= 1 && slot <= superEffective.length && superEffective[slot - 1];

  bool get physical => category == 'Physical';

  bool get damaging => category != 'Status';

  double damageOn(int slot) => slot >= 1 && slot <= damage.length ? damage[slot - 1] : 0;
}

/// Everything one side's AI sees before deciding.
@immutable
class SideSnapshot {
  const SideSnapshot({
    required this.kind,
    this.team = const [],
    this.foeTeam = const [],
    this.moves = const [],
    this.foeMoves = const [],
    this.hit = const [],
    this.foeHit = const [],
    this.hitCost = const [],
    this.foeHitCost = const [],
    this.hitType = const [],
    this.foeHitType = const [],
    this.hitPriority = const [],
    this.foeHitPriority = const [],
    this.quickHit = const [],
    this.foeQuickHit = const [],
    this.quickCost = const [],
    this.foeQuickCost = const [],
    this.myConditions = const {},
    this.foeConditions = const {},
    this.weather,
    this.weatherTurns = 0,
    this.terrain,
    this.trickRoom = false,
    this.trapped = false,
    this.foeTrapped = false,
    this.canMega = false,
  });

  factory SideSnapshot.fromJson(Map<String, dynamic> json) {
    List<MonState> mons(Object? list) => [
      for (final mon in list as List<dynamic>? ?? const [])
        MonState.fromJson(mon as Map<String, dynamic>),
    ];
    List<MoveOption> moves(Object? list) => [
      for (final move in list as List<dynamic>? ?? const [])
        MoveOption.fromJson(move as Map<String, dynamic>),
    ];
    List<List<double>> table(Object? list) => [
      for (final row in list as List<dynamic>? ?? const []) _doubles(row),
    ];
    return SideSnapshot(
      kind: DecisionKind.fromName(json['kind'] as String),
      team: mons(json['team']),
      foeTeam: mons(json['foeTeam']),
      moves: moves(json['moves']),
      foeMoves: moves(json['foeMoves']),
      hit: table(json['hit']),
      foeHit: table(json['foeHit']),
      hitCost: table(json['hitCost']),
      foeHitCost: table(json['foeHitCost']),
      hitPriority: table(json['hitPriority']),
      foeHitPriority: table(json['foeHitPriority']),
      quickHit: table(json['quickHit']),
      foeQuickHit: table(json['foeQuickHit']),
      quickCost: table(json['quickCost']),
      foeQuickCost: table(json['foeQuickCost']),
      hitType: [for (final row in json['hitType'] as List<dynamic>? ?? const []) _strings(row)],
      foeHitType: [
        for (final row in json['foeHitType'] as List<dynamic>? ?? const []) _strings(row),
      ],
      myConditions: _ints(json['myConditions']),
      foeConditions: _ints(json['foeConditions']),
      weather: json['weather'] as String?,
      weatherTurns: _int(json['weatherTurns']),
      terrain: json['terrain'] as String?,
      trickRoom: json['trickRoom'] as bool? ?? false,
      trapped: json['trapped'] as bool? ?? false,
      foeTrapped: json['foeTrapped'] as bool? ?? false,
      canMega: json['canMega'] as bool? ?? false,
    );
  }

  final DecisionKind kind;

  /// This side's team, in its current order (slot 1 first).
  final List<MonState> team;
  final List<MonState> foeTeam;

  /// The active Pokémon's legal moves.
  final List<MoveOption> moves;

  /// The foe's active Pokémon's legal moves.
  final List<MoveOption> foeMoves;

  /// `hit[i][j]`: best damage of my slot i+1 on the foe's slot j+1, as a
  /// fraction of the target's max HP.
  final List<List<double>> hit;

  /// `foeHit[j][i]`: best damage of the foe's slot j+1 on my slot i+1.
  final List<List<double>> foeHit;

  /// `hitCost[i][j]`: HP my slot i+1 loses using its best hit on the foe's
  /// slot j+1 (recoil, Life Orb, Rough Skin…), as a fraction of its max HP.
  final List<List<double>> hitCost;

  /// `foeHitCost[j][i]`: the same for the foe's slot j+1 on my slot i+1.
  final List<List<double>> foeHitCost;

  /// `hitType[i][j]`: type of that best hit (`''` when there is none).
  final List<List<String>> hitType;

  /// `foeHitType[j][i]`: the same for the foe's slot j+1 on my slot i+1.
  final List<List<String>> foeHitType;

  /// `hitPriority[i][j]`: priority of that best hit.
  final List<List<double>> hitPriority;
  final List<List<double>> foeHitPriority;

  /// `quickHit[i][j]`: damage of my slot i+1's strongest move with
  /// priority (Aqua Jet, Sucker Punch…) on the foe's slot j+1; 0 if none.
  final List<List<double>> quickHit;
  final List<List<double>> foeQuickHit;

  /// HP that quick hit costs its user, like [hitCost].
  final List<List<double>> quickCost;
  final List<List<double>> foeQuickCost;
  final Map<String, int> myConditions;
  final Map<String, int> foeConditions;
  final String? weather;

  /// Turns the weather has left (0: it doesn't run out).
  final int weatherTurns;
  final String? terrain;
  final bool trickRoom;
  final bool trapped;
  final bool foeTrapped;
  final bool canMega;

  MonState? get me => _activeOf(team);

  MonState? get foe => _activeOf(foeTeam);

  static MonState? _activeOf(List<MonState> team) {
    for (final mon in team) {
      if (mon.active && mon.alive) return mon;
    }
    return null;
  }

  /// My Pokémon that could switch in.
  Iterable<MonState> get bench => team.where((mon) => !mon.active && mon.alive);

  Iterable<MonState> get foeBench => foeTeam.where((mon) => !mon.active && mon.alive);
}
