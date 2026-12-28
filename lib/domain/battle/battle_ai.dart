import 'dart:math' as math;

import 'package:pokedex/domain/battle/battle_runner.dart';
import 'package:pokedex/domain/battle/battle_snapshot.dart';

/// Decides one side's moves from the engine's snapshot.
///
/// Both sides play with full information (the simulator is not a game
/// against a person). Each turn the AI pairs every option it has (each move,
/// each switch) with every option the foe has, plays that turn out on a
/// model of the battle (switches first, then priority and speed, accuracy,
/// damage rolls, critical hits, paralysis and sleep, hazards, residual
/// damage), and scores the position it leads to. The resulting payoff
/// matrix is solved as a simultaneous game, so the choice holds up against
/// the foe's best replies instead of hoping for a bad one.
///
/// It has no randomness of its own: with the same snapshots it always makes
/// the same choices, so a battle replays exactly.
class BattleAi implements BattlePlayer {
  BattleAi({this.style = AiStyle.standard});

  final AiStyle style;
  int _lastSwitchTurn = -10;

  /// The engine's choice string: `move N`, `move N mega`, `switch N` or
  /// `default`.
  @override
  String choose(SideSnapshot s, {required int turn}) {
    switch (s.kind) {
      case DecisionKind.wait:
        return 'default';
      case DecisionKind.forceSwitch:
        final slot = bestSwitchIn(s, style: style);
        return slot == null ? 'default' : 'switch $slot';
      case DecisionKind.move:
        final decision = decide(s, style: style, recentlySwitched: turn - _lastSwitchTurn <= 1);
        if (decision == null) return 'default';
        if (decision.isSwitch) {
          _lastSwitchTurn = turn;
          return 'switch ${decision.slot}';
        }
        return 'move ${decision.move!.index}${s.canMega ? ' mega' : ''}';
    }
  }

  /// The best option for a regular turn, or `null` when there is nothing to
  /// pick (the engine then uses its default).
  static AiDecision? decide(
    SideSnapshot s, {
    AiStyle style = AiStyle.standard,
    bool recentlySwitched = false,
    StringBuffer? debug,
  }) {
    final me = s.me;
    final foe = s.foe;
    if (me == null || foe == null) return null;
    final model = _Model(s, style);

    final mine = <_Option>[
      for (final move in s.moves)
        if (!move.blocked) _Option.move(move),
      if (!s.trapped)
        for (final mon in s.bench) _Option.switchTo(mon.slot),
    ];
    if (mine.isEmpty) {
      // Every move would fail and we can't switch: any move will do.
      return s.moves.isEmpty ? null : AiDecision._(move: s.moves.first, score: 0);
    }
    final theirs = <_Option>[
      for (final move in s.foeMoves)
        if (!move.blocked) _Option.move(move),
      if (!s.foeTrapped)
        for (final mon in s.foeBench) _Option.switchTo(mon.slot),
    ];
    if (theirs.isEmpty) theirs.add(const _Option.pass());

    final start = model.initial();
    final raw = <List<double>>[];
    // Pairs of choices after which the position is exactly as it was (say
    // Spikes laid and Defog clearing them in the same turn).
    final still = <List<bool>>[];
    for (final a in mine) {
      final values = <double>[];
      final same = <bool>[];
      for (final b in theirs) {
        values.add(model.cell(start, a, b));
        same.add(model.lastCellStill);
      }
      raw.add(values);
      still.add(same);
    }

    double rowScore(List<double> row, List<double> mix) {
      var expected = 0.0;
      var worst = double.infinity;
      var worstStaying = double.infinity;
      for (var j = 0; j < theirs.length; j++) {
        final value = row[j];
        expected += value * mix[j];
        worst = math.min(worst, value);
        if (!theirs[j].isSwitch) worstStaying = math.min(worstStaying, value);
      }
      if (worstStaying.isInfinite) worstStaying = worst;
      return style.worst * worst + style.equilibrium * expected + style.staying * worstStaying;
    }

    // A turn that leaves the position as it was is worth what the position
    // is worth: the same choice comes back next turn. That worth is what
    // the turns that do change something lead to, so it is found from them:
    // the smallest value the position can have when every unchanged cell
    // is worth that very value.
    var matrix = raw;
    var foeMix = _solve(matrix);
    if (still.any((row) => row.contains(true))) {
      var worth = raw.expand((row) => row).reduce(math.min);
      for (var round = 0; round < 60; round++) {
        matrix = [
          for (var i = 0; i < mine.length; i++)
            [for (var j = 0; j < theirs.length; j++) still[i][j] ? worth : raw[i][j]],
        ];
        foeMix = _solve(matrix);
        final next = [for (final row in matrix) rowScore(row, foeMix)].reduce(math.max);
        if ((next - worth).abs() < 1e-4) break;
        worth = next;
      }
    }
    if (debug != null) {
      String label(_Option o) => o.isSwitch
          ? 'switch ${o.slot}'
          : o.move == null
          ? 'pass'
          : o.move!.id;
      debug.writeln(
        'foe mix: ${[for (var j = 0; j < theirs.length; j++)
          if (foeMix[j] > 0) '${label(theirs[j])} ${foeMix[j].toStringAsFixed(2)}'].join(', ')}',
      );
      for (var i = 0; i < mine.length; i++) {
        debug.writeln(
          '  ${label(mine[i]).padRight(14)} ${[for (final v in matrix[i]) v.toStringAsFixed(2).padLeft(6)].join(' ')}',
        );
      }
      debug.writeln(
        '  ${''.padRight(14)} ${[for (final o in theirs) label(o).padLeft(6).substring(0, 6)].join(' ')}',
      );
    }

    AiDecision? best;
    var bestStill = 0;
    for (var i = 0; i < mine.length; i++) {
      var score = rowScore(matrix[i], foeMix);
      // An attack the foe in front is immune to only pays off if it
      // switches; never count on that blindly.
      final move = mine[i].move;
      if (move != null && move.damaging && move.damageOn(foe.slot) <= 0) {
        score -= style.wastePenalty;
      }
      // Switching back and forth gives the foe free turns.
      if (mine[i].isSwitch && recentlySwitched) score -= style.switchBackPenalty;
      // Between options worth the same, the one that changes the position
      // moves the battle on.
      final stillCells = still[i].where((s) => s).length;
      // (Worth the same: within the precision the position's worth is
      // found to.)
      const tie = 1e-3;
      if (best == null ||
          (stillCells > bestStill ? score > best.score + tie : score > best.score + 1e-9) ||
          (stillCells < bestStill && score > best.score - tie)) {
        best = AiDecision._(move: mine[i].move, slot: mine[i].slot, score: score);
        bestStill = stillCells;
      }
    }
    return best;
  }

  /// The best Pokémon to send in after a faint (or a U-turn), as its slot.
  static int? bestSwitchIn(SideSnapshot s, {AiStyle style = AiStyle.standard}) {
    final model = _Model(s, style);
    final start = model.initial();
    int? best;
    var bestValue = double.negativeInfinity;
    for (final mon in s.bench) {
      final board = start.copy();
      model.switchIn(board, true, mon.slot);
      final value = model.evaluate(board);
      if (value > bestValue + 1e-9) {
        best = mon.slot;
        bestValue = value;
      }
    }
    return best;
  }

  /// Approximate equilibrium of the zero-sum game [m] (rows: my options,
  /// values for me) by fictitious play; returns the foe's mixed strategy.
  static List<double> _solve(List<List<double>> m, {int rounds = 400}) {
    final rows = m.length;
    final cols = m.first.length;
    final rowTotals = List<double>.filled(rows, 0);
    final colTotals = List<double>.filled(cols, 0);
    final colCounts = List<int>.filled(cols, 0);
    for (var r = 0; r < rounds; r++) {
      var bestCol = 0;
      for (var j = 1; j < cols; j++) {
        if (colTotals[j] < colTotals[bestCol] - 1e-12) bestCol = j;
      }
      colCounts[bestCol]++;
      for (var i = 0; i < rows; i++) {
        rowTotals[i] += m[i][bestCol];
      }
      var bestRow = 0;
      for (var i = 1; i < rows; i++) {
        if (rowTotals[i] > rowTotals[bestRow] + 1e-12) bestRow = i;
      }
      for (var j = 0; j < cols; j++) {
        colTotals[j] += m[bestRow][j];
      }
    }
    return [for (final count in colCounts) count / rounds];
  }
}

/// How [BattleAi] weighs the foe's possible replies when it picks.
class AiStyle {
  const AiStyle({
    this.worst = 0,
    this.equilibrium = 0.5,
    this.staying = 0.5,
    this.wastePenalty = 0.5,
    this.switchBackPenalty = 0.15,
    this.aliveBonus = 0.3,
    this.projectionWeight = 0.5,
    this.hazardWeight = 0.5,
    this.projectionTurns = 12,
  });

  static const standard = AiStyle();

  /// Weight of the foe's most punishing reply, switches included.
  final double worst;

  /// Weight of the expected value against the game's equilibrium mix.
  final double equilibrium;

  /// Weight of the foe's most punishing reply if it stays in and attacks.
  final double staying;

  /// Cost of an attack the foe in front is immune to.
  final double wastePenalty;

  /// Cost of switching again right after a switch.
  final double switchBackPenalty;

  /// Value of a Pokémon still standing, on top of its HP fraction.
  final double aliveBonus;

  /// Weight of the projected rest of the battle.
  final double projectionWeight;

  /// Weight of the hazard damage the benched Pokémon will take coming in.
  final double hazardWeight;

  /// Turns the projection of the rest of the battle covers.
  final int projectionTurns;
}

/// What [BattleAi.decide] picked: a move or a switch.
class AiDecision {
  const AiDecision._({this.move, this.slot, required this.score});

  final MoveOption? move;
  final int? slot;
  final double score;

  bool get isSwitch => slot != null;

  @override
  String toString() => isSwitch ? 'switch $slot' : 'move ${move!.id}';
}

// ------------------------------------------------------------------ model

class _Option {
  const _Option.move(MoveOption this.move) : slot = null;

  const _Option.switchTo(int this.slot) : move = null;

  const _Option.pass() : move = null, slot = null;

  final MoveOption? move;
  final int? slot;

  bool get isSwitch => slot != null;
}

/// One Pokémon's state while a turn is played out.
class _Unit {
  _Unit(this.mon)
    : hp = mon.alive ? mon.hpFraction : 0,
      status = mon.status,
      toxic = mon.toxicStage,
      sleep = mon.sleepTurns,
      boosts = Map.of(mon.boosts),
      item = mon.item,
      sub = mon.volatiles.contains('substitute'),
      seeded = mon.volatiles.contains('leechseed'),
      lastMove = mon.lastMove,
      lockedMove = mon.lockedMove,
      lockTurns = mon.lockTurns,
      taunt = mon.tauntTurns,
      confused = mon.volatiles.contains('confusion') ? 2 : 0,
      recharging = mon.volatiles.contains('mustrecharge'),
      yawn = mon.volatiles.contains('yawn') ? 1 : 0,
      cursed = mon.volatiles.contains('curse'),
      rampage = mon.volatiles.contains('lockedmove'),
      hidden = mon.volatiles.any(_hiding.contains);

  _Unit.copy(_Unit other)
    : mon = other.mon,
      hp = other.hp,
      status = other.status,
      toxic = other.toxic,
      sleep = other.sleep,
      boosts = Map.of(other.boosts),
      item = other.item,
      sub = other.sub,
      seeded = other.seeded,
      protecting = other.protecting,
      lastMove = other.lastMove,
      lockedMove = other.lockedMove,
      lockTurns = other.lockTurns,
      taunt = other.taunt,
      flinch = other.flinch,
      confused = other.confused,
      recharging = other.recharging,
      yawn = other.yawn,
      cursed = other.cursed,
      rampage = other.rampage,
      charged = other.charged,
      hidden = other.hidden;

  final MonState mon;
  double hp;
  String? status;
  int toxic;
  int sleep;
  Map<String, int> boosts;
  String item;
  bool sub;
  bool seeded;
  bool protecting = false;
  String? lastMove;

  /// The move a Choice item or Encore holds it to.
  String? lockedMove;

  /// Encore turns left (0 with a Choice lock, which lasts until it leaves).
  int lockTurns;

  /// Taunt turns left.
  int taunt;
  bool flinch = false;

  /// Confusion turns left.
  int confused;

  /// Must skip its next turn (Hyper Beam).
  bool recharging;

  /// Turns until Yawn puts it to sleep (0: not drowsy).
  int yawn;

  /// Under a Ghost-type Curse.
  bool cursed;

  /// Locked into Outrage or the like; confused when it ends.
  bool rampage;

  /// The two-turn move it charged last turn (Solar Beam, Fly…).
  String? charged;

  /// Out of reach while charging (Fly, Dig, Phantom Force).
  bool hidden;

  bool get alive => hp > 0;

  int get slot => mon.slot;

  /// Whether this Pokémon's state matches [other]'s in everything the
  /// model tracks (flinch and Protect only last within a turn).
  bool sameAs(_Unit other) {
    bool sameBoosts() {
      final keys = {...boosts.keys, ...other.boosts.keys};
      return keys.every((k) => (boosts[k] ?? 0) == (other.boosts[k] ?? 0));
    }

    return (hp - other.hp).abs() <= 1e-9 &&
        status == other.status &&
        toxic == other.toxic &&
        sleep == other.sleep &&
        item == other.item &&
        sub == other.sub &&
        seeded == other.seeded &&
        lastMove == other.lastMove &&
        lockedMove == other.lockedMove &&
        lockTurns == other.lockTurns &&
        taunt == other.taunt &&
        confused == other.confused &&
        recharging == other.recharging &&
        yawn == other.yawn &&
        cursed == other.cursed &&
        rampage == other.rampage &&
        charged == other.charged &&
        hidden == other.hidden &&
        sameBoosts();
  }

  int boost(String stat) => boosts[stat] ?? 0;

  void leaveField() {
    boosts = {};
    sub = false;
    seeded = false;
    protecting = false;
    lockedMove = null;
    lockTurns = 0;
    taunt = 0;
    flinch = false;
    confused = 0;
    recharging = false;
    yawn = 0;
    cursed = false;
    rampage = false;
    charged = null;
    hidden = false;
    if (status == 'tox') toxic = 1;
    if (alive && mon.ability == 'regenerator') hp = math.min(1, hp + 1 / 3);
    if (mon.ability == 'naturalcure') {
      status = null;
      sleep = 0;
    }
  }
}

class _Team {
  _Team(this.units, this.active, this.conditions);

  _Team.copy(_Team other)
    : units = [for (final unit in other.units) _Unit.copy(unit)],
      active = other.active,
      conditions = Map.of(other.conditions),
      start = other.start,
      incoming = other.incoming,
      wish = other.wish,
      wishHp = other.wishHp;

  final List<_Unit> units;

  /// Slot of the Pokémon in front (it may have fainted).
  int active;
  final Map<String, int> conditions;

  /// The side's conditions in the snapshot (to tell what changed since).
  Map<String, int> start = const {};

  /// Counts a turn down on screens and Tailwind; true when one ran out.
  bool tickConditions() {
    var ended = false;
    for (final id in _timed) {
      final left = conditions[id];
      if (left == null) continue;
      if (left <= 1) {
        conditions.remove(id);
        ended = true;
      } else {
        conditions[id] = left - 1;
      }
    }
    return ended;
  }

  /// Whether this side's state matches [other]'s in everything the model
  /// tracks. Screens and Tailwind count as present or not (their turns
  /// left tick down every turn, like the weather's).
  bool sameAs(_Team other) {
    if (active != other.active || incoming != other.incoming) return false;
    if (wish != other.wish || wishHp != other.wishHp) return false;
    final keys = {...conditions.keys, ...other.conditions.keys};
    for (final key in keys) {
      final a = conditions[key];
      final b = other.conditions[key];
      if (_timed.contains(key) ? (a == null) != (b == null) : (a ?? 0) != (b ?? 0)) return false;
    }
    for (var i = 0; i < units.length; i++) {
      if (!units[i].sameAs(other.units[i])) return false;
    }
    return true;
  }

  /// Damage of a Future Sight still to land on whoever is in front.
  double incoming = 0;

  /// Turns until a Wish heals whoever is in front, and by how much (HP).
  int wish = 0;
  double wishHp = 0;

  _Unit unit(int slot) => units[slot - 1];

  /// The Pokémon in front, if it's still standing.
  _Unit? get current {
    if (active < 1) return null;
    final unit = units[active - 1];
    return unit.alive ? unit : null;
  }

  Iterable<_Unit> get bench => units.where((u) => u.alive && u.slot != active);

  bool get defeated => units.every((u) => !u.alive);
}

class _Board {
  _Board(
    this.mine,
    this.theirs, {
    required this.trickRoom,
    required this.weather,
    required this.weatherTurns,
  });

  _Board copy() => _Board(
    _Team.copy(mine),
    _Team.copy(theirs),
    trickRoom: trickRoom,
    weather: weather,
    weatherTurns: weatherTurns,
  );

  final _Team mine;
  final _Team theirs;
  bool trickRoom;
  String? weather;

  /// Turns the weather has left (0: it doesn't run out).
  int weatherTurns;

  void setWeather(String? id, _Unit setter) {
    weather = id;
    final rock = switch (id) {
      'sunnyday' => 'heatrock',
      'raindance' => 'damprock',
      'sandstorm' => 'smoothrock',
      'snowscape' => 'icyrock',
      _ => null,
    };
    weatherTurns = setter.item == rock ? 8 : 5;
  }

  /// Counts a turn of weather down; true when it ran out.
  bool tickWeather() {
    if (weather == null || weatherTurns <= 0) return false;
    weatherTurns -= 1;
    if (weatherTurns > 0) return false;
    weather = null;
    return true;
  }

  _Team team(bool isMine) => isMine ? mine : theirs;
}

class _Act {
  const _Act(this.mine, this.move, this.userSlot);

  final bool mine;
  final MoveOption move;
  final int userSlot;
}

const _hazards = {'stealthrock', 'spikes', 'toxicspikes', 'stickyweb'};

/// Side conditions that run out after some turns.
const _timed = {'reflect', 'lightscreen', 'auroraveil', 'tailwind'};

/// Volatiles of a Pokémon out of reach while it charges.
const _hiding = {'fly', 'bounce', 'dig', 'dive', 'phantomforce', 'shadowforce'};

double _stage(int stage) => stage >= 0 ? (2 + stage) / 2 : 2 / (2 - stage);

/// Turns played out and positions scored from the snapshot's side.
class _Model {
  _Model(this.s, this.style)
    : aliveBonus = style.aliveBonus,
      projectionWeight = style.projectionWeight,
      hazardWeight = style.hazardWeight,
      projectionTurns = style.projectionTurns;

  final SideSnapshot s;
  final AiStyle style;
  final double aliveBonus;
  final double projectionWeight;
  final double hazardWeight;
  final int projectionTurns;

  /// Turns a single duel (to pick a replacement) looks ahead.
  static const duelTurns = 8;

  _Board initial() {
    _Team team(List<MonState> mons, Map<String, int> conditions) {
      final active = mons.where((m) => m.active).map((m) => m.slot).firstOrNull ?? 0;
      final rest = Map.of(conditions);
      final wish = rest.remove('wish') ?? 0;
      final wishHp = rest.remove('wishHp') ?? 0;
      return _Team([for (final mon in mons) _Unit(mon)], active, rest)
        ..start = Map.unmodifiable(rest)
        ..wish = wish
        ..wishHp = wishHp.toDouble();
    }

    return _Board(
      team(s.team, s.myConditions),
      team(s.foeTeam, s.foeConditions),
      trickRoom: s.trickRoom,
      weather: s.weather,
      weatherTurns: s.weatherTurns,
    );
  }

  // ---------------------------------------------------------- damage

  /// Best damage of [from] on [to] at the snapshot's boosts.
  double _bestHit(bool mine, int from, int to) {
    final table = mine ? s.hit : s.foeHit;
    if (from < 1 || from > table.length) return 0;
    final row = table[from - 1];
    return to < 1 || to > row.length ? 0 : row[to - 1];
  }

  /// HP [from] loses using its best hit on [to] (recoil, Life Orb…).
  double _hitCost(bool mine, int from, int to) {
    final table = mine ? s.hitCost : s.foeHitCost;
    if (from < 1 || from > table.length) return 0;
    final row = table[from - 1];
    return to < 1 || to > row.length ? 0 : row[to - 1];
  }

  /// `table[from - 1][to - 1]`, or 0 outside it.
  static double _table(List<List<double>> table, int from, int to) {
    if (from < 1 || from > table.length) return 0;
    final row = table[from - 1];
    return to < 1 || to > row.length ? 0 : row[to - 1];
  }

  /// Type of [from]'s best hit on [to], if it has one.
  String? _hitType(bool mine, int from, int to) {
    final table = mine ? s.hitType : s.foeHitType;
    if (from < 1 || from > table.length) return null;
    final row = table[from - 1];
    return to < 1 || to > row.length || row[to - 1].isEmpty ? null : row[to - 1];
  }

  /// How boosts, burns and screens gained since the snapshot change damage.
  double _scale(
    _Unit attacker,
    _Unit defender,
    _Team defenders, {
    required bool physical,
    required String? weather,
    String? type,
  }) {
    final a = physical ? 'atk' : 'spa';
    final d = physical ? 'def' : 'spd';
    // Unaware ignores the other side's stat changes.
    var factor = 1.0;
    if (defender.mon.ability != 'unaware') {
      factor *= _stage(attacker.boost(a)) / _stage(attacker.mon.boost(a));
    }
    if (attacker.mon.ability != 'unaware') {
      factor *= _stage(defender.mon.boost(d)) / _stage(defender.boost(d));
    }
    if (physical &&
        attacker.status == 'brn' &&
        attacker.mon.status != 'brn' &&
        attacker.mon.ability != 'guts') {
      factor *= 0.5;
    }
    if (weather != s.weather) factor *= _weatherShift(attacker, defender, physical, type, weather);
    // Screens set or run out since the snapshot (its damage counts the
    // ones up then).
    double guard(Map<String, int> conditions) =>
        conditions.containsKey('auroraveil') ||
            conditions.containsKey(physical ? 'reflect' : 'lightscreen')
        ? 0.5
        : 1.0;
    factor *= guard(defenders.conditions) / guard(defenders.start);
    return factor;
  }

  /// How a change of weather since the snapshot changes damage: sun and
  /// rain on Fire and Water moves, snow on Ice-types' Defense, sand on
  /// Rock-types' Sp. Def.
  double _weatherShift(
    _Unit attacker,
    _Unit defender,
    bool physical,
    String? type,
    String? weather,
  ) {
    double power(String? w) => switch ((w, type)) {
      ('sunnyday', 'Fire') || ('raindance', 'Water') => 1.5,
      ('sunnyday', 'Water') || ('raindance', 'Fire') => 0.5,
      _ => 1.0,
    };
    double guard(String? w) =>
        (w == 'snowscape' && physical && defender.mon.hasType('Ice')) ||
            (w == 'sandstorm' && !physical && defender.mon.hasType('Rock'))
        ? 1.5
        : 1.0;
    return power(weather) / power(s.weather) * guard(s.weather) / guard(weather);
  }

  /// Chance that [damage] (a middle roll) knocks out a Pokémon at [hp],
  /// counting the damage spread (±8%) and critical hits (×1.5, [crit] of
  /// the time).
  static double koChance(double damage, double hp, {double crit = 1 / 24}) {
    double share(double d) => d <= 0 ? 0 : ((1.08 * d - hp) / (0.16 * d)).clamp(0.0, 1.0);
    return share(damage) * (1 - crit) + share(damage * 1.5) * crit;
  }

  /// Effective speed, with changes since the snapshot.
  double _speed(_Unit unit, _Team team) {
    var speed = unit.mon.speed * _stage(unit.boost('spe')) / _stage(unit.mon.boost('spe'));
    if (unit.status == 'par' && unit.mon.status != 'par' && unit.mon.ability != 'quickfeet') {
      speed *= 0.5;
    }
    // Tailwind set or run out since the snapshot.
    if (team.conditions.containsKey('tailwind')) speed *= 2;
    if (team.start.containsKey('tailwind')) speed /= 2;
    return speed;
  }

  /// 1 when [a] acts first, -1 when [b] does, 0 on a speed tie.
  int _order(_Board board, _Unit a, _Team at, _Unit b, _Team bt) {
    final sa = _speed(a, at);
    final sb = _speed(b, bt);
    if ((sa - sb).abs() < 0.5) return 0;
    final faster = sa > sb ? 1 : -1;
    return board.trickRoom ? -faster : faster;
  }

  // ---------------------------------------------------------- switching

  /// Damage the hazards on [team]'s side deal to [unit] coming in.
  static double entryCost(_Unit unit, Map<String, int> conditions) {
    final mon = unit.mon;
    if (unit.item == 'heavydutyboots' || mon.ability == 'magicguard') return 0;
    var cost = 0.0;
    if (conditions.containsKey('stealthrock')) cost += 0.125 * math.pow(2, mon.rockWeakness);
    if (mon.grounded) {
      cost += switch (conditions['spikes'] ?? 0) {
        1 => 0.125,
        2 => 1 / 6,
        >= 3 => 0.25,
        _ => 0.0,
      };
    }
    return cost;
  }

  void switchIn(_Board board, bool mine, int slot) {
    final team = board.team(mine);
    team.current?.leaveField();
    team.active = slot;
    final unit = team.unit(slot);
    unit.hp -= entryCost(unit, team.conditions);
    if (unit.mon.grounded && unit.item != 'heavydutyboots') {
      final layers = team.conditions['toxicspikes'] ?? 0;
      if (layers > 0 && unit.mon.hasType('Poison')) {
        team.conditions.remove('toxicspikes');
      } else if (layers > 0 && unit.status == null && !unit.mon.hasType('Steel')) {
        unit.status = layers >= 2 ? 'tox' : 'psn';
        unit.toxic = 1;
        _berryCure(unit);
      }
      if (team.conditions.containsKey('stickyweb')) _applyBoosts(unit, {'spe': -1}, byFoe: true);
    }
    if (unit.hp <= 0) {
      unit.hp = 0;
      return;
    }
    _hurt(unit);
    // Abilities that act on the way in.
    final foe = board.team(!mine).current;
    switch (unit.mon.ability) {
      case 'intimidate':
        if (foe == null) break;
        if (foe.mon.ability == 'guarddog') {
          _applyBoosts(foe, {'atk': 1}, byFoe: false);
        } else if (!const {
          'innerfocus',
          'oblivious',
          'owntempo',
          'scrappy',
        }.contains(foe.mon.ability)) {
          _applyBoosts(foe, {'atk': -1}, byFoe: true, source: unit);
        }
      case 'drizzle':
        board.setWeather('raindance', unit);
      case 'drought':
        board.setWeather('sunnyday', unit);
      case 'sandstream':
        board.setWeather('sandstorm', unit);
      case 'snowwarning':
        board.setWeather('snowscape', unit);
    }
  }

  /// Changes [unit]'s stats by [boosts] as its ability and item allow;
  /// [byFoe] when the foe caused it (Intimidate, a stat-lowering hit), with
  /// [source] the foe that did, if any: Mirror Armor sends drops back to it.
  static void _applyBoosts(
    _Unit unit,
    Map<String, int> boosts, {
    required bool byFoe,
    _Unit? source,
  }) {
    final ability = unit.mon.ability;
    var lowered = false;
    for (final entry in boosts.entries) {
      var delta = entry.value;
      if (ability == 'contrary') delta = -delta;
      if (ability == 'simple') delta *= 2;
      if (delta < 0 && byFoe && ability == 'mirrorarmor') {
        // Bounced once: a drop sent back is not sent back again.
        if (source != null && source != unit && source.alive) {
          _applyBoosts(source, {entry.key: delta}, byFoe: true);
        }
        continue;
      }
      if (delta < 0 &&
          byFoe &&
          (const {'clearbody', 'whitesmoke', 'fullmetalbody'}.contains(ability) ||
              unit.item == 'clearamulet')) {
        continue;
      }
      final before = unit.boost(entry.key);
      final after = (before + delta).clamp(-6, 6);
      unit.boosts[entry.key] = after;
      if (after < before && byFoe) lowered = true;
    }
    if (lowered && ability == 'defiant') unit.boosts['atk'] = (unit.boost('atk') + 2).clamp(-6, 6);
    if (lowered && ability == 'competitive') {
      unit.boosts['spa'] = (unit.boost('spa') + 2).clamp(-6, 6);
    }
    if (unit.item == 'whiteherb' && unit.boosts.values.any((v) => v < 0)) {
      unit.boosts.updateAll((_, v) => math.max(0, v));
      unit.item = '';
    }
  }

  /// A berry that cures [unit]'s new status (Lum, Chesto).
  static void _berryCure(_Unit unit) {
    final status = unit.status;
    if (status == null) return;
    if (unit.item == 'lumberry' || (unit.item == 'chestoberry' && status == 'slp')) {
      unit.status = null;
      unit.sleep = 0;
      unit.item = '';
    }
  }

  /// What [unit] does after losing HP: a Sitrus Berry at half HP.
  static void _hurt(_Unit unit) {
    if (unit.hp > 0 && unit.hp <= 0.5 && unit.item == 'sitrusberry') {
      unit.hp = math.min(1, unit.hp + 0.25);
      unit.item = '';
    }
  }

  /// The Pokémon [team] would send in now, judged by the duel against
  /// [against]: the best for its own side.
  _Unit? _replacement(_Board board, bool mine, _Unit? against) {
    final team = board.team(mine);
    final options = team.bench.toList();
    if (options.isEmpty) return null;
    if (against == null) return options.first;
    _Unit? best;
    var bestValue = double.negativeInfinity;
    for (final unit in options) {
      // The duel counts the hazard damage taken coming in.
      final entry = entryCost(unit, team.conditions);
      final duel = mine
          ? _duel(board, unit, against, myEntry: entry)
          : -_duel(board, against, unit, foeEntry: entry);
      if (duel > bestValue + 1e-9) {
        best = unit;
        bestValue = duel;
      }
    }
    return best;
  }

  // ---------------------------------------------------------- one turn

  /// My value after I play [a] and the foe plays [b] from [start].
  /// Whether the last [cell] ended, on every branch, exactly where it began.
  bool lastCellStill = false;
  _Board? _turnStart;
  bool _turnChanged = false;

  double cell(_Board start, _Option a, _Option b) {
    _turnStart = start;
    _turnChanged = false;
    final value = _cell(start, a, b);
    lastCellStill = !_turnChanged;
    _turnStart = null;
    return value;
  }

  double _cell(_Board start, _Option a, _Option b) {
    final board = start.copy();
    if (a.isSwitch) switchIn(board, true, a.slot!);
    if (b.isSwitch) switchIn(board, false, b.slot!);
    final acts = <_Act>[
      if (a.move != null) _Act(true, a.move!, board.mine.active),
      if (b.move != null) _Act(false, b.move!, board.theirs.active),
    ];
    if (acts.length < 2) return _resolve(board, acts, 0);
    final mineAct = acts[0];
    final foeAct = acts[1];
    var order = (mineAct.move.priority - foeAct.move.priority).sign;
    if (order == 0) {
      order = _order(
        board,
        board.mine.unit(mineAct.userSlot),
        board.mine,
        board.theirs.unit(foeAct.userSlot),
        board.theirs,
      );
    }
    if (order > 0) return _resolve(board, acts, 0);
    if (order < 0) return _resolve(board, [foeAct, mineAct], 0);
    return (_resolve(board.copy(), acts, 0) + _resolve(board, [foeAct, mineAct], 0)) / 2;
  }

  double _resolve(_Board board, List<_Act> acts, int i) {
    if (i == acts.length) {
      _endOfTurn(board);
      final begin = _turnStart;
      if (begin != null && !_turnChanged && !_sameBoard(board, begin)) _turnChanged = true;
      return evaluate(board);
    }
    final act = acts[i];
    final team = board.team(act.mine);
    final user = team.current;
    if (user == null || user.slot != act.userSlot) return _resolve(board, acts, i + 1);
    if (user.flinch || (user.taunt > 0 && !act.move.damaging)) return _resolve(board, acts, i + 1);
    // Encore turns the chosen move into the encored one.
    final locked = user.lockTurns > 0 ? user.lockedMove : null;
    if (locked != null && act.move.id != locked) {
      final forced = _movesOf(act.mine, act.userSlot).where((m) => m.id == locked).firstOrNull;
      if (forced == null) return _resolve(board, acts, i + 1);
      return _resolve(board, [...acts]..[i] = _Act(act.mine, forced, act.userSlot), i);
    }

    if (user.status == 'slp' && act.move.id != 'sleeptalk') {
      user.sleep -= 1;
      if (user.sleep > 0) return _resolve(board, acts, i + 1);
      user.status = null;
    }
    if (user.status == 'frz') {
      final thawed = board.copy();
      thawed.team(act.mine).unit(act.userSlot).status = null;
      return 0.8 * _resolve(board, acts, i + 1) + 0.2 * _act(thawed, acts, i);
    }
    if (user.status == 'par') {
      final stuck = board.copy();
      return 0.25 * _resolve(stuck, acts, i + 1) + 0.75 * _act(board, acts, i);
    }
    return _act(board, acts, i);
  }

  /// The moves known for the Pokémon in front: the snapshot's own ones.
  List<MoveOption> _movesOf(bool mine, int slot) {
    if (mine) return slot == s.me?.slot ? s.moves : const [];
    return slot == s.foe?.slot ? s.foeMoves : const [];
  }

  /// A confused Pokémon hurts itself one time in three instead of moving.
  double _act(_Board board, List<_Act> acts, int i) {
    final act = acts[i];
    final user = board.team(act.mine).unit(act.userSlot);
    if (user.confused <= 0) return _perform(board, acts, i);
    user.confused -= 1;
    if (user.confused == 0) return _perform(board, acts, i);
    final hurt = board.copy();
    final self = hurt.team(act.mine).unit(act.userSlot);
    self.hp = math.max(0, self.hp - 0.1);
    _hurt(self);
    return _resolve(hurt, acts, i + 1) / 3 + 2 * _perform(board, acts, i) / 3;
  }

  /// Whether a status condition can't stick to [unit].
  static bool _statusImmune(String status, _Unit unit) {
    final mon = unit.mon;
    if (unit.status != null || unit.sub) return true;
    return switch (status) {
      'tox' || 'psn' => mon.hasType('Poison') || mon.hasType('Steel'),
      'brn' => mon.hasType('Fire'),
      'par' => mon.hasType('Electric'),
      'frz' => mon.hasType('Ice'),
      _ => false,
    };
  }

  double _perform(_Board board, List<_Act> acts, int i) {
    final act = acts[i];
    final move = act.move;
    final team = board.team(act.mine);
    final foes = board.team(!act.mine);
    final user = team.current!;
    // A foe that flew up or dug down can't be reached this turn.
    final front = foes.current;
    final target = front != null && front.hidden ? null : front;
    double next(_Board b) => _resolve(b, acts, i + 1);
    final accuracy = (move.accuracy <= 0 ? 100 : move.accuracy).clamp(0, 100) / 100;

    if (move.blocked) return next(board);
    if (move.charge && user.charged != move.id) {
      // The charging turn: the hit comes next turn.
      user.charged = move.id;
      user.lockedMove = move.id;
      user.lockTurns = 2;
      user.hidden = move.hides;
      return next(board);
    }
    user.charged = null;
    user.hidden = false;
    user.lastMove = move.id;
    if (user.item.startsWith('choice') && user.lockedMove == null) user.lockedMove = move.id;

    if (move.damaging) {
      if (target == null || target.protecting) return next(_crash(board, act));
      if (move.needsFoeAttack) {
        final foeAttacks = acts.skip(i + 1).any((a) => a.mine != act.mine && a.move.damaging);
        if (!foeAttacks) return next(board);
      }
      final damage =
          move.damageOn(target.slot) *
          _scale(
            user,
            target,
            foes,
            physical: move.physical,
            type: move.type,
            weather: board.weather,
          );
      if (damage <= 0) return next(_crash(board, act));
      if (move.delayed) {
        // Future Sight lands two turns later on whoever is in front then.
        foes.incoming = damage;
        return next(board);
      }

      var value = 0.0;
      if (accuracy < 1) value += (1 - accuracy) * next(_crash(board.copy(), act));
      if (target.sub) {
        // The substitute takes one hit; a multi-hit move lands the rest.
        final hit = board.copy();
        final victim = hit.team(!act.mine).unit(target.slot)..sub = false;
        var dealt = 0.0;
        if (move.hits > 1) {
          dealt = math.min(victim.hp, damage * (move.hits - 1) / move.hits);
          victim.hp -= dealt;
          _hurt(victim);
        }
        _afterHit(hit, act, target.slot, dealt, contact: move.hits > 1 && move.contact);
        return value + accuracy * _afterHitTurn(hit, acts, i, targetSlot: target.slot);
      }
      // Sturdy and a Focus Sash hold against a single hit from full HP.
      final sturdy =
          target.hp >= 0.999 &&
          (target.mon.ability == 'sturdy' || target.item == 'focussash') &&
          move.hits < 2 &&
          move.damage.isNotEmpty;
      final ko = sturdy ? 0.0 : koChance(damage, target.hp, crit: move.critChance);
      if (ko > 0) {
        final hit = board.copy();
        final dealt = target.hp;
        hit.team(!act.mine).unit(target.slot).hp = 0;
        final attacker = hit.team(act.mine).unit(act.userSlot);
        if (move.secondaryChance >= 1 && move.secondarySelfBoosts.isNotEmpty) {
          _applyBoosts(attacker, move.secondarySelfBoosts, byFoe: false);
        }
        _onKo(attacker);
        _afterHit(hit, act, target.slot, dealt, contact: move.contact);
        value += accuracy * ko * _afterHitTurn(hit, acts, i, targetSlot: target.slot);
      }
      if (ko < 1) {
        final partial = ko > 0 ? (0.92 * damage + target.hp) / 2 : damage;
        final dealt = math.min(partial, target.hp - 0.004);
        final statusSticks =
            move.secondaryStatus != null && !_statusImmune(move.secondaryStatus!, target);
        final applies =
            statusSticks ||
            move.secondaryBoosts.isNotEmpty ||
            move.secondarySelfBoosts.isNotEmpty ||
            move.secondaryVolatile != null;
        final chance = applies ? move.secondaryChance.clamp(0.0, 1.0) : 0.0;
        for (final triggered in [false, true]) {
          final weight = triggered ? chance : 1 - chance;
          if (weight <= 0) continue;
          final hit = board.copy();
          final victim = hit.team(!act.mine).unit(target.slot);
          victim.hp -= dealt;
          if (sturdy && victim.item == 'focussash') victim.item = '';
          _hurt(victim);
          if (move.superEffectiveOn(target.slot) && victim.item == 'weaknesspolicy') {
            victim.item = '';
            _applyBoosts(victim, {'atk': 2, 'spa': 2}, byFoe: false);
          }
          _onHit(victim, move);
          if (triggered) _secondary(hit, act, victim, status: statusSticks);
          _afterHit(hit, act, target.slot, dealt, contact: move.contact);
          value +=
              accuracy * (1 - ko) * weight * _afterHitTurn(hit, acts, i, targetSlot: target.slot);
        }
      }
      return value;
    }

    switch (move.kind) {
      case MoveKind.status:
        final status = move.status;
        if (target == null || target.protecting || status == null) return next(board);
        if (_statusImmune(status, target)) return next(board);
        final hit = board.copy();
        _inflict(hit.team(!act.mine).unit(target.slot), status);
        return accuracy * next(hit) + (1 - accuracy) * next(board);
      case MoveKind.leechSeed:
        if (target == null || target.protecting || target.sub || target.seeded) return next(board);
        if (target.mon.hasType('Grass')) return next(board);
        final hit = board.copy();
        hit.team(!act.mine).unit(target.slot).seeded = true;
        return accuracy * next(hit) + (1 - accuracy) * next(board);
      case MoveKind.setup:
        _applyBoosts(user, move.boosts, byFoe: false);
        user.hp -= move.hpCost;
        return next(board);
      case MoveKind.recovery:
        if (move.delayed) {
          // Wish heals whoever is in front at the end of next turn.
          if (team.wish == 0) {
            team.wish = 2;
            team.wishHp = move.heal * user.mon.maxHp;
          }
          return next(board);
        }
        if (move.status == 'slp') {
          user.hp = 1;
          user.status = 'slp';
          user.sleep = 3;
          _berryCure(user);
        } else {
          user.hp = math.min(1, user.hp + move.heal);
        }
        return next(board);
      case MoveKind.hazard:
        final condition = move.condition;
        if (condition != null) {
          final max = switch (condition) {
            'spikes' => 3,
            'toxicspikes' => 2,
            _ => 1,
          };
          foes.conditions[condition] = math.min(max, (foes.conditions[condition] ?? 0) + 1);
        }
        return next(board);
      case MoveKind.removal:
        team.conditions.removeWhere((key, _) => _hazards.contains(key));
        if (move.id == 'defog' || move.id == 'tidyup') {
          foes.conditions.removeWhere((key, _) => _hazards.contains(key));
        }
        _applyBoosts(user, move.selfBoosts, byFoe: false);
        return next(board);
      case MoveKind.protect:
        // Protecting twice in a row rarely works.
        if (user.mon.volatiles.contains('stall')) return next(board);
        user.protecting = true;
        return next(board);
      case MoveKind.phaze:
        if (target == null || foes.bench.isEmpty) return next(board);
        return _phazed(board, acts, i, !act.mine);
      case MoveKind.substitute:
        if (user.sub || user.hp <= 0.25) return next(board);
        user.hp -= 0.25;
        user.sub = true;
        return next(board);
      case MoveKind.trickRoom:
        board.trickRoom = !board.trickRoom;
        return next(board);
      case MoveKind.haze:
        user.boosts = {};
        target?.boosts = {};
        return next(board);
      case MoveKind.screen:
        final condition = move.condition;
        if (condition != null && !team.conditions.containsKey(condition)) {
          team.conditions[condition] = switch (condition) {
            'tailwind' => 4,
            'reflect' || 'lightscreen' || 'auroraveil' when user.item == 'lightclay' => 8,
            _ => 5,
          };
        }
        return next(board);
      case MoveKind.debuff:
        if (target == null || target.protecting || target.sub) return next(board);
        final hit = board.copy();
        _applyBoosts(
          hit.team(!act.mine).unit(target.slot),
          move.boosts,
          byFoe: true,
          source: hit.team(act.mine).unit(act.userSlot),
        );
        return accuracy * next(hit) + (1 - accuracy) * next(board);
      case MoveKind.pivot:
        // Parting Shot, Teleport…: the user goes back to the bench.
        if (team.bench.isNotEmpty) {
          final pick = _replacement(board, act.mine, target);
          if (pick != null) switchIn(board, act.mine, pick.slot);
        }
        return next(board);
      case MoveKind.taunt:
        if (target == null || target.protecting || target.taunt > 0) return next(board);
        if (target.mon.ability == 'oblivious') return next(board);
        target.taunt = 3;
        return next(board);
      case MoveKind.encore:
        final last = target?.lastMove;
        if (target == null || target.protecting || last == null || target.lockTurns > 0) {
          return next(board);
        }
        target.lockedMove = last;
        target.lockTurns = 3;
        return next(board);
      case MoveKind.painSplit:
        if (target == null || target.protecting || target.sub) return next(board);
        if (user.mon.maxHp <= 0 || target.mon.maxHp <= 0) return next(board);
        final shared = (user.hp * user.mon.maxHp + target.hp * target.mon.maxHp) / 2;
        user.hp = math.min(1, shared / user.mon.maxHp);
        target.hp = math.min(1, shared / target.mon.maxHp);
        _hurt(target);
        return next(board);
      case MoveKind.yawn:
        if (target == null || target.protecting || target.sub) return next(board);
        if (target.status != null || target.yawn > 0) return next(board);
        target.yawn = 2;
        return next(board);
      case MoveKind.curse:
        // Goes through Protect; costs the user half its HP.
        if (target == null || target.cursed) return next(board);
        user.hp = math.max(0, user.hp - 0.5);
        target.cursed = true;
        _hurt(user);
        return next(board);
      case MoveKind.trick:
        if (target == null || target.protecting || target.sub) return next(board);
        final held = user.item;
        user.item = target.item;
        target.item = held;
        // A Choice item takes hold with the next move.
        for (final unit in [user, target]) {
          if (unit.lockTurns == 0) unit.lockedMove = null;
        }
        return next(board);
      case MoveKind.weather:
        board.setWeather(move.condition, user);
        return next(board);
      case MoveKind.attack || MoveKind.other:
        return next(board);
    }
  }

  /// High Jump Kick missing: the user takes half its HP.
  static _Board _crash(_Board board, _Act act) {
    if (!act.move.crash) return board;
    final user = board.team(act.mine).unit(act.userSlot);
    if (user.mon.ability == 'magicguard') return board;
    user.hp = math.max(0, user.hp - 0.5);
    _hurt(user);
    return board;
  }

  void _inflict(_Unit unit, String status) {
    unit.status = status;
    if (status == 'slp') unit.sleep = 3;
    if (status == 'tox') unit.toxic = 1;
    _berryCure(unit);
  }

  /// Stat boosts for knocking a foe out (Moxie, Beast Boost…).
  static void _onKo(_Unit unit) {
    final stat = switch (unit.mon.ability) {
      'moxie' || 'chillingneigh' => 'atk',
      'grimneigh' => 'spa',
      'beastboost' => unit.mon.physical ? 'atk' : 'spa',
      _ => null,
    };
    if (stat != null) _applyBoosts(unit, {stat: 1}, byFoe: false);
  }

  /// Abilities that answer a hit that leaves [victim] standing.
  static void _onHit(_Unit victim, MoveOption move) {
    if (!victim.alive) return;
    switch (victim.mon.ability) {
      case 'justified' when move.type == 'Dark':
        _applyBoosts(victim, {'atk': 1}, byFoe: false);
      case 'stamina':
        _applyBoosts(victim, {'def': 1}, byFoe: false);
      case 'weakarmor' when move.physical:
        _applyBoosts(victim, {'def': -1, 'spe': 2}, byFoe: false);
    }
  }

  /// Status a hit may leave, with its chance: Static, Flame Body or Effect
  /// Spore on the attacker, Poison Touch or Toxic Chain on the target.
  List<(double, bool, String)> _hitStatuses(_Board board, _Act act, int targetSlot) {
    final user = board.team(act.mine).unit(act.userSlot);
    final target = board.team(!act.mine).unit(targetSlot);
    final out = <(double, bool, String)>[];
    if (act.move.contact && user.alive) {
      switch (target.mon.ability) {
        case 'static':
          out.add((0.3, true, 'par'));
        case 'flamebody':
          out.add((0.3, true, 'brn'));
        case 'poisonpoint':
          out.add((0.3, true, 'psn'));
        case 'effectspore'
            when !user.mon.hasType('Grass') &&
                user.mon.ability != 'overcoat' &&
                user.item != 'safetygoggles':
          out
            ..add((0.11, true, 'slp'))
            ..add((0.1, true, 'par'))
            ..add((0.09, true, 'psn'));
      }
    }
    if (target.alive) {
      if (user.mon.ability == 'poisontouch' && act.move.contact) out.add((0.3, false, 'psn'));
      if (user.mon.ability == 'toxicchain') out.add((0.3, false, 'tox'));
    }
    return [
      for (final o in out)
        if (!_statusImmune(o.$3, o.$2 ? user : target)) o,
    ];
  }

  /// A hit's secondary effect: status, stat changes, flinch, confusion.
  void _secondary(_Board board, _Act act, _Unit victim, {required bool status}) {
    final move = act.move;
    if (status) _inflict(victim, move.secondaryStatus!);
    if (move.secondaryBoosts.isNotEmpty) {
      _applyBoosts(
        victim,
        move.secondaryBoosts,
        byFoe: true,
        source: board.team(act.mine).unit(act.userSlot),
      );
    }
    if (move.secondarySelfBoosts.isNotEmpty) {
      _applyBoosts(board.team(act.mine).unit(act.userSlot), move.secondarySelfBoosts, byFoe: false);
    }
    if (move.secondaryVolatile == 'flinch' && victim.mon.ability != 'innerfocus') {
      victim.flinch = true;
    }
    if (move.secondaryVolatile == 'confusion' &&
        victim.confused == 0 &&
        victim.mon.ability != 'owntempo') {
      victim.confused = 3;
    }
  }

  /// The user's side of a hit: drain, recoil, Life Orb, stat changes.
  void _afterHit(_Board board, _Act act, int targetSlot, double dealt, {bool contact = false}) {
    final user = board.team(act.mine).unit(act.userSlot);
    final move = act.move;
    final victim = board.team(!act.mine).unit(targetSlot);
    final victimMax = victim.mon.maxHp;
    final ratio = user.mon.maxHp == 0 ? 1.0 : victimMax / user.mon.maxHp;
    final magicGuard = user.mon.ability == 'magicguard';
    if (move.drain > 0) user.hp = math.min(1, user.hp + move.drain * dealt * ratio);
    if (move.recoil > 0 && !magicGuard && user.mon.ability != 'rockhead') {
      user.hp -= move.recoil * dealt * ratio;
    }
    if (user.item == 'lifeorb' && !magicGuard && user.mon.ability != 'sheerforce') user.hp -= 0.1;
    // Touching the target: Rough Skin, Iron Barbs, Rocky Helmet, Gooey.
    if (contact) {
      if (!magicGuard) {
        if (const {'roughskin', 'ironbarbs'}.contains(victim.mon.ability)) user.hp -= 1 / 8;
        if (victim.item == 'rockyhelmet') user.hp -= 1 / 6;
      }
      if (const {'gooey', 'tanglinghair'}.contains(victim.mon.ability)) {
        _applyBoosts(user, {'spe': -1}, byFoe: true, source: victim);
      }
    }
    _applyBoosts(user, move.selfBoosts, byFoe: false);
    if (move.recharge) user.recharging = true;
    if (move.rampage && !user.rampage && user.alive) {
      user.rampage = true;
      user.lockedMove = move.id;
      user.lockTurns = 2;
    }
    if (move.removesItem) {
      if (victim.alive && victim.mon.itemRemovable) victim.item = '';
    }
    if (move.selfKo) user.hp = 0;
    if (move.clearsHazards) {
      board.team(act.mine).conditions.removeWhere((key, _) => _hazards.contains(key));
    }
    if (user.hp < 0) user.hp = 0;
    _hurt(user);
  }

  /// Continues the turn after a hit on [targetSlot], with the status the
  /// hit may leave (Static, Poison Touch…).
  double _afterHitTurn(_Board board, List<_Act> acts, int i, {required int targetSlot}) {
    final act = acts[i];
    final statuses = _hitStatuses(board, act, targetSlot);
    if (statuses.isEmpty) return _continueAfterHit(board, acts, i);
    var value = 0.0;
    var rest = 1.0;
    for (final (chance, onUser, status) in statuses) {
      final next = board.copy();
      _inflict(
        onUser ? next.team(act.mine).unit(act.userSlot) : next.team(!act.mine).unit(targetSlot),
        status,
      );
      value += chance * _continueAfterHit(next, acts, i);
      rest -= chance;
    }
    return value + rest * _continueAfterHit(board, acts, i);
  }

  /// Continues the turn after a hit, handling U-turn and Dragon Tail.
  double _continueAfterHit(_Board board, List<_Act> acts, int i) {
    final act = acts[i];
    final team = board.team(act.mine);
    final user = team.unit(act.userSlot);
    if (act.move.kind == MoveKind.pivot && user.alive && team.bench.isNotEmpty) {
      final foe = board.team(!act.mine).current;
      final pick = _replacement(board, act.mine, foe);
      if (pick != null) switchIn(board, act.mine, pick.slot);
    }
    if (act.move.kind == MoveKind.phaze) {
      final foes = board.team(!act.mine);
      if (foes.current != null && foes.bench.isNotEmpty) return _phazed(board, acts, i, !act.mine);
    }
    return _resolve(board, acts, i + 1);
  }

  /// The side [mine] is forced out to a random benched Pokémon.
  double _phazed(_Board board, List<_Act> acts, int i, bool mine) {
    final options = board.team(mine).bench.map((u) => u.slot).toList();
    var total = 0.0;
    for (final slot in options) {
      final next = board.copy();
      switchIn(next, mine, slot);
      total += _resolve(next, acts, i + 1);
    }
    return total / options.length;
  }

  /// Residual effects at the end of a turn for both Pokémon in front.
  void _endOfTurn(_Board board) {
    board.tickWeather();
    board.mine.tickConditions();
    board.theirs.tickConditions();
    for (final mine in [true, false]) {
      final team = board.team(mine);
      if (team.wish > 0) {
        team.wish -= 1;
        final front = team.current;
        if (team.wish == 0 && front != null && front.mon.maxHp > 0) {
          front.hp = math.min(1, front.hp + team.wishHp / front.mon.maxHp);
        }
      }
      final unit = team.current;
      if (unit == null) continue;
      _residual(board, unit, board.team(!mine).current);
      unit.protecting = false;
      unit.flinch = false;
      if (unit.alive && unit.mon.ability == 'speedboost') {
        _applyBoosts(unit, {'spe': 1}, byFoe: false);
      }
      if (unit.taunt > 0) unit.taunt -= 1;
      if (unit.lockTurns > 0) {
        unit.lockTurns -= 1;
        if (unit.lockTurns == 0) {
          unit.lockedMove = null;
          // Outrage ends in confusion.
          if (unit.rampage) {
            unit.rampage = false;
            if (unit.mon.ability != 'owntempo' && unit.confused == 0) unit.confused = 3;
          }
        }
      }
      if (unit.yawn > 0) {
        unit.yawn -= 1;
        if (unit.yawn == 0 && unit.alive && unit.status == null) _inflict(unit, 'slp');
      }
      if (unit.alive && unit.status == null) {
        if (unit.item == 'toxicorb' && !_statusImmune('tox', unit)) _inflict(unit, 'tox');
        if (unit.item == 'flameorb' && !_statusImmune('brn', unit)) _inflict(unit, 'brn');
      }
    }
  }

  void _residual(_Board board, _Unit unit, _Unit? other) {
    final mon = unit.mon;
    final guard = mon.ability == 'magicguard';
    if (board.weather == 'sandstorm' &&
        !guard &&
        !mon.hasType('Rock') &&
        !mon.hasType('Ground') &&
        !mon.hasType('Steel') &&
        !const {'overcoat', 'sandveil', 'sandrush', 'sandforce'}.contains(mon.ability) &&
        unit.item != 'safetygoggles') {
      unit.hp -= 1 / 16;
    }
    if (!guard) {
      switch (unit.status) {
        case 'brn':
          unit.hp -= 1 / 16;
        case 'psn':
          unit.hp += mon.ability == 'poisonheal' ? 1 / 8 : -1 / 8;
        case 'tox':
          unit.hp += mon.ability == 'poisonheal' ? 1 / 8 : -math.max(1, unit.toxic) / 16;
          unit.toxic += 1;
      }
      if (unit.cursed) unit.hp -= 1 / 4;
      if (unit.seeded && other != null && other.alive) {
        final drained = math.min(unit.hp, 1 / 8);
        unit.hp -= drained;
        final ratio = other.mon.maxHp == 0 ? 1.0 : mon.maxHp / other.mon.maxHp;
        other.hp = math.min(1, other.hp + drained * ratio);
      }
    }
    if (unit.item == 'leftovers' || (unit.item == 'blacksludge' && mon.hasType('Poison'))) {
      unit.hp += 1 / 16;
    } else if (unit.item == 'blacksludge' && !guard) {
      unit.hp -= 1 / 8;
    }
    unit.hp = unit.hp.clamp(0.0, 1.0);
    _hurt(unit);
  }

  // ---------------------------------------------------------- scoring

  /// Whether two positions are the same in everything the model tracks.
  /// The weather's turns left are left out: they tick down every turn, so
  /// two turns of the same moves would never count as the same position.
  static bool _sameBoard(_Board a, _Board b) =>
      a.trickRoom == b.trickRoom &&
      a.weather == b.weather &&
      a.mine.sameAs(b.mine) &&
      a.theirs.sameAs(b.theirs);

  /// Value of a position for my side.
  double evaluate(_Board board) {
    if (board.theirs.defeated) return board.mine.defeated ? 0 : 50 + _material(board.mine);
    if (board.mine.defeated) return -50 - _material(board.theirs);

    var value = _material(board.mine) - _material(board.theirs);

    // Hazards: the benched Pokémon will take them when they come in.
    for (final mine in [true, false]) {
      final team = board.team(mine);
      var cost = 0.0;
      for (final unit in team.bench) {
        cost += entryCost(unit, team.conditions);
      }
      value += (mine ? -1 : 1) * hazardWeight * cost;
    }

    value += _recoverable(board, true) - _recoverable(board, false);
    value += projectionWeight * _project(board);
    final me = board.mine.current;
    final foe = board.theirs.current;
    if (me != null && foe != null) value += 0.02 * (_offenseStages(me) - _offenseStages(foe));
    return value;
  }

  /// Plays the rest of the battle out roughly: the two Pokémon in front
  /// trade their best hits, whoever falls is replaced by its side's best
  /// pick, for up to [projectionTurns] turns. Returns the change in
  /// material for my side. Following the whole chain (not just the next
  /// duel) means a KO now is never worth less than the same KO later.
  double _project(_Board start) {
    final board = start.copy();
    final before = _material(board.mine) - _material(board.theirs);
    for (final team in [board.mine, board.theirs]) {
      final target = team.current;
      if (team.incoming > 0 && target != null) {
        target.hp = math.max(0, target.hp - team.incoming);
        _hurt(target);
      }
      team.incoming = 0;
      if (team.wish > 0 && target != null && target.alive && target.mon.maxHp > 0) {
        target.hp = math.min(1, target.hp + team.wishHp / target.mon.maxHp);
      }
      team.wish = 0;
    }
    return _play(board, projectionTurns, ties: 1) - before;
  }

  /// When a fallen Pokémon is replaced, the Pokémon still in front on the
  /// other side goes back for a teammate that does clearly better against
  /// the newcomer, and the teammate takes the newcomer's hit coming in, as a
  /// player would. Without this the Pokémon still in front fought the
  /// newcomer until it fell, so letting a weak Pokémon fall (and bringing
  /// the best answer in for free) looked better than keeping a healthy one
  /// in a bad match-up.
  void _retreatOne(_Board board, bool mine) {
    final active = board.team(mine).current;
    final against = board.team(!mine).current;
    if (active == null || against == null || !active.alive || !against.alive) return;
    final pick = _retreatTo(board, mine, active, against);
    if (pick == null) return;
    switchIn(board, mine, pick.slot);
    _takeHit(board, !mine, against, pick);
  }

  /// The teammate [active] would go back for against [against], if one does
  /// clearly better in the duel after taking its hit coming in.
  _Unit? _retreatTo(_Board board, bool mine, _Unit active, _Unit against) {
    double duel(_Unit unit, {double entry = 0}) => mine
        ? _duel(board, unit, against, myEntry: entry)
        : -_duel(board, against, unit, foeEntry: entry);
    final team = board.team(mine);
    var best = duel(active) + retreatMargin;
    _Unit? pick;
    for (final unit in team.bench) {
      final entry = entryCost(unit, team.conditions) + _hitOn(board, !mine, against, unit);
      final value = duel(unit, entry: entry);
      if (value > best) {
        best = value;
        pick = unit;
      }
    }
    return pick;
  }

  /// Gap in the duel a teammate must win by for the projection to switch
  /// to it: going back costs a turn the duel does not see.
  static const retreatMargin = 0.25;

  /// The best hit [attacker] lands on [defender].
  double _hitOn(_Board board, bool attackerMine, _Unit attacker, _Unit defender) =>
      _bestHit(attackerMine, attacker.slot, defender.slot) *
      _scale(
        attacker,
        defender,
        board.team(!attackerMine),
        physical: attacker.mon.physical,
        type: _hitType(attackerMine, attacker.slot, defender.slot),
        weather: board.weather,
      );

  void _takeHit(_Board board, bool attackerMine, _Unit attacker, _Unit defender) {
    if (!defender.alive) return;
    defender.hp = math.max(0, defender.hp - _hitOn(board, attackerMine, attacker, defender));
    _hurt(defender);
  }

  /// HP that the Pokémon in front of [mine] will get back: it heals more
  /// each turn than the foe in front can take off it, so what it is missing
  /// now is not lost for good. Without it, healing always looked better than
  /// a free turn for something lasting, such as Stealth Rock, and a Pokémon
  /// that can't be worn down healed turn after turn.
  double _recoverable(_Board board, bool mine) {
    final unit = board.team(mine).current;
    final foe = board.team(!mine).current;
    if (unit == null || foe == null || !unit.alive || !foe.alive || unit.hp >= 1) return 0;
    var heal = 0.0;
    for (final move in _movesOf(mine, unit.slot)) {
      if (move.kind == MoveKind.recovery && !move.blocked && move.id != 'rest') {
        heal = math.max(heal, move.heal);
      }
    }
    if (heal <= 0) return 0;
    final passive = switch ((unit.item, unit.mon.ability, unit.status)) {
      (_, 'poisonheal', 'tox' || 'psn') => 0.125,
      ('leftovers', _, _) => 0.0625,
      _ => 0.0,
    };
    if (_hitOn(board, !mine, foe, unit) >= heal + passive) return 0;
    return recoverWeight * (1 - unit.hp);
  }

  /// How much of the HP a Pokémon will heal back counts as already there.
  static const recoverWeight = 0.5;

  /// Material for my side once [board] is played out for [budget] turns.
  /// The first [ties] speed ties are played both ways and averaged;
  /// [forced] sets who moves first in the next duel.
  ///
  /// The result is the material after each duel, averaged: what happens
  /// first counts in every term and what happens last in one. A long chain
  /// of duels turns on small HP differences (who comes in next, who falls
  /// a turn sooner), so its far end says little; judged by the end alone,
  /// a few HP more could look much worse, and losing a Pokémon early could
  /// look like a gain.
  double _play(
    _Board board,
    int budget, {
    required int ties,
    int forced = 0,
    double sum = 0,
    int count = 0,
  }) {
    while (budget > 0) {
      var me = board.mine.current;
      var foe = board.theirs.current;
      if (me == null) {
        me = _replacement(board, true, foe ?? board.theirs.bench.firstOrNull);
        if (me == null) break;
        switchIn(board, true, me.slot);
        if (!me.alive) continue;
        // The foe facing the newcomer can go back ([_retreatOne]).
        if (foe != null) {
          _retreatOne(board, false);
          foe = board.theirs.current;
          if (foe == null || !foe.alive) continue;
        }
      } else if (foe == null) {
        foe = _replacement(board, false, me);
        if (foe == null) break;
        switchIn(board, false, foe.slot);
        if (!foe.alive) continue;
        _retreatOne(board, true);
        me = board.mine.current;
        if (me == null || !me.alive) continue;
      }
      if (foe == null) {
        foe = _replacement(board, false, me);
        if (foe == null) break;
        switchIn(board, false, foe.slot);
        if (!foe.alive) continue;
      }
      var order = forced;
      forced = 0;
      if (order == 0) order = _order(board, me, board.mine, foe, board.theirs);
      if (order == 0 && ties > 0) {
        return (_play(board.copy(), budget, ties: ties - 1, forced: 1, sum: sum, count: count) +
                _play(board, budget, ties: ties - 1, forced: -1, sum: sum, count: count)) /
            2;
      }
      final used = _fight(board, me, foe, budget, order, locks: budget == projectionTurns);
      budget -= used;
      sum += _material(board.mine) - _material(board.theirs);
      count++;
      if (me.alive && foe.alive) break;
    }
    final last = _material(board.mine) - _material(board.theirs);
    return count == 0 ? last : sum / count;
  }

  /// [me] and [foe] trade their best hits until one falls or [turns] pass;
  /// returns the turns used. [order] says who moves first (1: [me]); at 0
  /// (a speed tie) both hit every turn.
  int _fight(_Board board, _Unit me, _Unit foe, int turns, int order, {bool locks = true}) {
    var toFoeFree = 0.0;
    var toMeFree = 0.0;
    var meQuick = 0.0;
    var foeQuick = 0.0;
    void refresh() {
      toFoeFree = _freeHit(board, true, me, foe);
      toMeFree = _freeHit(board, false, foe, me);
      meQuick =
          _table(s.quickHit, me.slot, foe.slot) *
          _scale(me, foe, board.theirs, physical: me.mon.physical, weather: board.weather);
      foeQuick =
          _table(s.foeQuickHit, foe.slot, me.slot) *
          _scale(foe, me, board.mine, physical: foe.mon.physical, weather: board.weather);
    }

    refresh();
    final meCost = _hitCost(true, me.slot, foe.slot);
    final foeCost = _hitCost(false, foe.slot, me.slot);
    // A Choice item or Encore keeps a Pokémon on one move.
    // Only in the duel at hand: against the next foe it can switch out.
    final lockedToFoe = locks ? _lockedHit(board, true, me, foe) : null;
    final lockedToMe = locks ? _lockedHit(board, false, foe, me) : null;
    final meLock = me.lockTurns > 0 ? me.lockTurns : turns;
    final foeLock = foe.lockTurns > 0 ? foe.lockTurns : turns;
    // Moves with priority (Aqua Jet, Sucker Punch…) go first whatever the
    // speed: the best hit may have it, and a weaker quick hit is worth it to
    // finish the foe or to land a blow before falling.
    final mePriority = _table(s.hitPriority, me.slot, foe.slot);
    final foePriority = _table(s.foeHitPriority, foe.slot, me.slot);
    final meQuickCost = _table(s.quickCost, me.slot, foe.slot);
    final foeQuickCost = _table(s.foeQuickCost, foe.slot, me.slot);
    var turn = 0;
    while (turn < turns && me.alive && foe.alive) {
      turn++;
      final meLocked = lockedToFoe != null && turn <= meLock;
      final foeLocked = lockedToMe != null && turn <= foeLock;
      var toFoe = meLocked ? lockedToFoe : toFoeFree;
      var toMe = foeLocked ? lockedToMe : toMeFree;
      var meHitCost = meCost;
      var foeHitCost = foeCost;
      var meFirst = meLocked ? 0.0 : mePriority;
      var foeFirst = foeLocked ? 0.0 : foePriority;
      final slower = meFirst < foeFirst || (meFirst == foeFirst && order < 0);
      final faster = meFirst > foeFirst || (meFirst == foeFirst && order > 0);
      if (!meLocked && meQuick > 0 && meFirst < 1) {
        if (meQuick >= foe.hp || (slower && toMe >= me.hp)) {
          toFoe = meQuick;
          meHitCost = meQuickCost;
          meFirst = 1;
        }
      }
      if (!foeLocked && foeQuick > 0 && foeFirst < 1) {
        if (foeQuick >= me.hp || (faster && toFoe >= foe.hp)) {
          toMe = foeQuick;
          foeHitCost = foeQuickCost;
          foeFirst = 1;
        }
      }
      final turnOrder = meFirst != foeFirst ? (meFirst > foeFirst ? 1 : -1) : order;
      if (turnOrder > 0) {
        _strike(me, foe, toFoe, meHitCost);
        _strike(foe, me, toMe, foeHitCost);
      } else if (turnOrder < 0) {
        _strike(foe, me, toMe, foeHitCost);
        _strike(me, foe, toFoe, meHitCost);
      } else {
        // The foe hits back even if this blow knocks it out.
        final foeBefore = foe.hp;
        _strike(me, foe, toFoe, meHitCost);
        final foeAfter = foe.hp;
        foe.hp = foeBefore;
        _strike(foe, me, toMe, foeHitCost);
        foe.hp = foeAfter;
      }
      final weatherEnded = board.tickWeather();
      final mineEnded = board.mine.tickConditions();
      final theirsEnded = board.theirs.tickConditions();
      if (weatherEnded || mineEnded || theirsEnded) {
        refresh();
        // Tailwind running out can change who is faster.
        final now = _order(board, me, board.mine, foe, board.theirs);
        if (now != 0) order = now;
      }
      if (me.alive) _residual(board, me, foe);
      if (foe.alive) _residual(board, foe, me);
    }
    return math.max(turn, 1);
  }

  /// [attacker]'s best hit on [defender] on [board] as it stands.
  double _freeHit(_Board board, bool mine, _Unit attacker, _Unit defender) =>
      _bestHit(mine, attacker.slot, defender.slot) *
      _scale(
        attacker,
        defender,
        board.team(!mine),
        physical: attacker.mon.physical,
        type: _hitType(mine, attacker.slot, defender.slot),
        weather: board.weather,
      );

  /// Damage of the move [unit] is locked into on [target], if it's locked
  /// into one of the snapshot's known moves.
  double? _lockedHit(_Board board, bool mine, _Unit unit, _Unit target) {
    final id = unit.lockedMove;
    if (id == null) return null;
    final move = _movesOf(mine, unit.slot).where((m) => m.id == id).firstOrNull;
    if (move == null) return null;
    final defenders = board.team(!mine);
    return move.damageOn(target.slot) *
        _scale(
          unit,
          target,
          defenders,
          physical: move.physical,
          type: move.type,
          weather: board.weather,
        );
  }

  /// [attacker] hits [defender] for [damage], losing [cost] of its own HP
  /// (recoil, Life Orb, Rough Skin…).
  static void _strike(_Unit attacker, _Unit defender, double damage, double cost) {
    if (!attacker.alive || !defender.alive) return;
    if (attacker.recharging) {
      attacker.recharging = false;
      return;
    }
    if (attacker.status == 'slp') {
      attacker.sleep -= 1;
      if (attacker.sleep > 0) return;
      attacker.status = null;
    }
    var rate = 1.0;
    if (attacker.status == 'par') rate = 0.75;
    if (attacker.status == 'frz') rate = 0.2;
    if (defender.sub && damage > 0) {
      defender.sub = false;
      return;
    }
    defender.hp = math.max(0, defender.hp - damage * rate);
    _hurt(defender);
    if (cost > 0 && damage > 0) {
      attacker.hp = math.max(0, attacker.hp - cost * rate);
      _hurt(attacker);
    }
  }

  static int _offenseStages(_Unit unit) {
    final attack = unit.mon.physical ? unit.boost('atk') : unit.boost('spa');
    return math.max(0, attack) + math.max(0, unit.boost('spe'));
  }

  double _material(_Team team) {
    var total = 0.0;
    for (final unit in team.units) {
      if (!unit.alive) continue;
      total += aliveBonus + unit.hp - _statusCost(unit) + (unit.sub ? 0.05 : 0);
    }
    return total;
  }

  static double _statusCost(_Unit unit) {
    final ability = unit.mon.ability;
    return switch (unit.status) {
      'brn' => unit.mon.physical && ability != 'guts' ? 0.3 : 0.08,
      'par' => ability == 'quickfeet' || ability == 'guts' ? 0.0 : 0.15,
      'slp' => 0.05 * unit.sleep,
      'frz' => 0.35,
      'psn' => ability == 'poisonheal' || ability == 'magicguard' ? 0.0 : 0.12,
      'tox' => ability == 'poisonheal' || ability == 'magicguard' ? -0.05 : 0.25,
      _ => 0.0,
    };
  }

  /// Projects [me] and [foe] trading their best hits until one falls (or
  /// [duelTurns] pass) and returns the change in material for my side.
  double _duel(_Board board, _Unit me, _Unit foe, {double myEntry = 0, double foeEntry = 0}) {
    final order = _order(board, me, board.mine, foe, board.theirs);
    if (order == 0) {
      return (_duelOrdered(board, me, foe, myEntry, foeEntry, meFirst: true) +
              _duelOrdered(board, me, foe, myEntry, foeEntry, meFirst: false)) /
          2;
    }
    return _duelOrdered(board, me, foe, myEntry, foeEntry, meFirst: order > 0);
  }

  double _duelOrdered(
    _Board board,
    _Unit meStart,
    _Unit foeStart,
    double myEntry,
    double foeEntry, {
    required bool meFirst,
  }) {
    final me = _Unit.copy(meStart)..hp = math.max(0, meStart.hp - myEntry);
    final foe = _Unit.copy(foeStart)..hp = math.max(0, foeStart.hp - foeEntry);
    final toFoe =
        _bestHit(true, me.slot, foe.slot) *
        _scale(
          me,
          foe,
          board.theirs,
          physical: me.mon.physical,
          type: _hitType(true, me.slot, foe.slot),
          weather: board.weather,
        );
    final toMe =
        _bestHit(false, foe.slot, me.slot) *
        _scale(
          foe,
          me,
          board.mine,
          physical: foe.mon.physical,
          type: _hitType(false, foe.slot, me.slot),
          weather: board.weather,
        );
    final meCost = _hitCost(true, me.slot, foe.slot);
    final foeCost = _hitCost(false, foe.slot, me.slot);

    for (var turn = 0; turn < duelTurns && me.alive && foe.alive; turn++) {
      if (meFirst) {
        _strike(me, foe, toFoe, meCost);
        _strike(foe, me, toMe, foeCost);
      } else {
        _strike(foe, me, toMe, foeCost);
        _strike(me, foe, toFoe, meCost);
      }
      if (me.alive) _residual(board, me, foe);
      if (foe.alive) _residual(board, foe, me);
    }

    double worth(_Unit unit) => unit.alive ? aliveBonus + unit.hp - _statusCost(unit) : 0;
    final myLoss = worth(meStart) - worth(me);
    final foeLoss = worth(foeStart) - worth(foe);
    return foeLoss - myLoss;
  }
}
