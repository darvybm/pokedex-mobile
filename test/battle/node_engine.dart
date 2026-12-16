import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:pokedex/domain/battle/battle_runner.dart';
import 'package:pokedex/domain/battle/battle_snapshot.dart';

/// The real battle engine (`tool/showdown`) driven through Node, so tests
/// can play whole battles on a computer. `null` when Node or the engine's
/// dependencies aren't installed.
class NodeEngine {
  NodeEngine._(this._process) {
    _process.stdout
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen((line) => _pending.removeAt(0).complete(line));
  }

  static Future<NodeEngine?> start() async {
    if (!File('tool/showdown/node_modules/@pkmn/sim/package.json').existsSync()) return null;
    try {
      final process = await Process.start('node', ['tool/showdown/bridge.mjs']);
      return NodeEngine._(process);
    } on ProcessException {
      return null;
    }
  }

  final Process _process;
  final _pending = <Completer<String>>[];

  Future<Object?> call(String method, String argsJson) async {
    final completer = Completer<String>();
    _pending.add(completer);
    _process.stdin.writeln(jsonEncode({'method': method, 'args': argsJson}));
    final reply = jsonDecode(await completer.future) as Map<String, dynamic>;
    if (reply['ok'] != true) throw StateError(reply['error'] as String);
    return reply['value'];
  }

  Future<void> stop() async {
    await _process.stdin.close();
    _process.kill();
  }
}

/// Picks uniformly among every legal option.
class RandomPlayer implements BattlePlayer {
  RandomPlayer(int seed) : _random = math.Random(seed);

  final math.Random _random;

  @override
  String choose(SideSnapshot s, {required int turn}) {
    final bench = s.bench.toList();
    switch (s.kind) {
      case DecisionKind.wait:
        return 'default';
      case DecisionKind.forceSwitch:
        return bench.isEmpty ? 'default' : 'switch ${bench[_random.nextInt(bench.length)].slot}';
      case DecisionKind.move:
        final options = [
          for (final move in s.moves) 'move ${move.index}',
          if (!s.trapped)
            for (final mon in bench) 'switch ${mon.slot}',
        ];
        return options.isEmpty ? 'default' : options[_random.nextInt(options.length)];
    }
  }
}

/// Always uses its strongest attack on the foe in front; after a faint,
/// sends in whoever hits that foe hardest. Never switches by choice.
class GreedyPlayer implements BattlePlayer {
  @override
  String choose(SideSnapshot s, {required int turn}) {
    final foe = s.foe;
    switch (s.kind) {
      case DecisionKind.wait:
        return 'default';
      case DecisionKind.forceSwitch:
        MonState? best;
        var bestHit = -1.0;
        for (final mon in s.bench) {
          final hit = foe == null ? 0.0 : s.hit[mon.slot - 1][foe.slot - 1];
          if (hit > bestHit) {
            best = mon;
            bestHit = hit;
          }
        }
        return best == null ? 'default' : 'switch ${best.slot}';
      case DecisionKind.move:
        if (s.moves.isEmpty || foe == null) return 'default';
        MoveOption best = s.moves.first;
        var bestValue = -1.0;
        for (final move in s.moves) {
          final value = move.damageOn(foe.slot) * move.accuracy / 100;
          if (value > bestValue) {
            best = move;
            bestValue = value;
          }
        }
        return 'move ${best.index}';
    }
  }
}

/// Wraps a player and records what it chose, for audits.
class RecordingPlayer implements BattlePlayer {
  RecordingPlayer(this.inner);

  final BattlePlayer inner;
  final decisions = <(int turn, DecisionKind kind, String choice)>[];
  final micros = <int>[];

  /// The foe in front when each turn's move was picked, by turn.
  final foeAtDecision = <int, String>{};

  @override
  String choose(SideSnapshot s, {required int turn}) {
    final watch = Stopwatch()..start();
    final choice = inner.choose(s, turn: turn);
    micros.add(watch.elapsedMicroseconds);
    if (s.kind != DecisionKind.wait) decisions.add((turn, s.kind, choice));
    final foe = s.foe;
    if (s.kind == DecisionKind.move && foe != null) foeAtDecision[turn] = foe.species;
    return choice;
  }

  /// Voluntary switches on two turns in a row.
  int get backToBackSwitches {
    var count = 0;
    int? last;
    for (final (turn, kind, choice) in decisions) {
      if (kind != DecisionKind.move || !choice.startsWith('switch')) continue;
      if (last != null && turn - last <= 1) count++;
      last = turn;
    }
    return count;
  }
}

/// Moves of [side] in [log] that failed or didn't affect the foe that was
/// in front when they were picked ([foeAtDecision], by turn), as
/// `move name -> count`. A move that hits a Pokémon the foe switched in
/// isn't counted: that's the foe outplaying, not a wasted choice.
Map<String, int> wastedMoves(String log, String side, Map<int, String> foeAtDecision) {
  final wasted = <String, int>{};
  var turn = 0;
  String? move;
  var counts = false;
  for (final line in const LineSplitter().convert(log)) {
    final parts = line.split('|');
    if (parts.length < 2) continue;
    switch (parts[1]) {
      case 'turn':
        turn = int.parse(parts[2]);
      case 'move':
        move = parts[3];
        final target = parts.length > 4 ? parts[4] : '';
        final foe = foeAtDecision[turn];
        // Moves called by another (Sleep Talk) were never picked.
        counts =
            !line.contains('[from]') &&
            parts[2].startsWith(side) &&
            foe != null &&
            (target.isEmpty || target.startsWith(side) || target.endsWith(': $foe'));
        if (counts && line.contains('[notarget]')) {
          wasted.update(move, (n) => n + 1, ifAbsent: () => 1);
        }
      case 'switch' || 'drag' || 'cant' || 'faint' || 'upkeep':
        counts = false;
      case '-fail' || '-immune':
        if (counts && move != null) {
          wasted.update(move, (n) => n + 1, ifAbsent: () => 1);
          counts = false;
        }
    }
  }
  return wasted;
}

/// Competitive Pokémon of every type, to build varied teams from.
const benchmarkPool = [
  'garchomp',
  'dragonite',
  'tyranitar',
  'metagross',
  'salamence',
  'gengar',
  'alakazam',
  'blissey',
  'skarmory',
  'ferrothorn',
  'toxapex',
  'rotomwash',
  'landorus',
  'heatran',
  'clefable',
  'scizor',
  'weavile',
  'gyarados',
  'volcarona',
  'excadrill',
  'corviknight',
  'dragapult',
  'kingambit',
  'greattusk',
  'ironvaliant',
  'gholdengo',
  'amoonguss',
  'slowbro',
  'hippowdon',
  'azumarill',
  'hawlucha',
  'lucario',
  'mimikyu',
  'tornadus',
  'zapdos',
  'moltres',
  'cinderace',
  'rillaboom',
  'primarina',
  'meowscarada',
  'skeledirge',
  'quaquaval',
  'snorlax',
  'chansey',
  'starmie',
  'jolteon',
];
