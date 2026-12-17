// Plays the app's AI against baseline players on the real Showdown engine
// (through Node) and audits its decisions. Skipped when the engine's Node
// dependencies aren't installed (`npm install` in tool/showdown).
//
// BATTLE_BENCH=<n> plays n team pairings per opponent (default 10), each
// twice with the teams swapped, so neither side wins by having the better
// team.
@Tags(['engine'])
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/domain/battle/battle_ai.dart';
import 'package:pokedex/domain/battle/battle_log.dart';
import 'package:pokedex/domain/battle/battle_runner.dart';
import 'package:pokedex/domain/battle/battle_script.dart';
import 'package:pokedex/domain/battle/battle_set.dart';

import 'node_engine.dart';

void main() {
  NodeEngine? engine;
  final sets = <String, Object?>{};

  setUpAll(() async => engine = await NodeEngine.start());
  tearDownAll(() async => engine?.stop());

  Future<Map<String, Object?>> team(String name, List<String> species) async => {
    'name': name,
    'sets': [for (final id in species) sets[id] ??= await engine!.call('suggest', jsonEncode(id))],
  };

  String seed(int n) => 'sodium,${n.toRadixString(16).padLeft(64, '0')}';

  test(
    'the AI beats baseline players without wasting moves',
    () async {
      if (engine == null) {
        markTestSkipped('Node engine not installed');
        return;
      }
      final pairings = int.parse(Platform.environment['BATTLE_BENCH'] ?? '10');
      final random = math.Random(2026);
      final report = StringBuffer();
      final wasted = <String, int>{};
      var backToBack = 0;
      var aiMoves = 0;
      final micros = <int>[];
      final rates = <String, double>{};
      final rejected = <Object?>[];

      for (final opponentName in ['random', 'greedy']) {
        var wins = 0;
        var games = 0;
        var turns = 0;
        for (var g = 0; g < pairings; g++) {
          final pool = [...benchmarkPool]..shuffle(random);
          final a = await team('A', pool.sublist(0, 6));
          final b = await team('B', pool.sublist(6, 12));
          for (final aiTeam in [a, b]) {
            final otherTeam = identical(aiTeam, a) ? b : a;
            final aiSeat = games.isEven ? 'p1' : 'p2';
            final ai = RecordingPlayer(BattleAi());
            final BattlePlayer opponent = opponentName == 'random'
                ? RandomPlayer(g * 31 + games)
                : GreedyPlayer();
            final outcome = await playBattle(
              (method, args) async {
                final value = await engine!.call(method, args);
                if (method == 'choose') {
                  rejected.addAll((value! as Map<String, dynamic>)['rejected'] as List<dynamic>);
                }
                return value;
              },
              setupJson: jsonEncode({
                'seed': seed(g * 1000 + games),
                'p1': aiSeat == 'p1' ? aiTeam : otherTeam,
                'p2': aiSeat == 'p1' ? otherTeam : aiTeam,
              }),
              p1: aiSeat == 'p1' ? ai : opponent,
              p2: aiSeat == 'p1' ? opponent : ai,
            );
            games++;
            turns += outcome.turns;
            if (outcome.winner == aiSeat) wins++;
            backToBack += ai.backToBackSwitches;
            aiMoves += ai.decisions.length;
            micros.addAll(ai.micros);
            final waste = wastedMoves(outcome.log, aiSeat, ai.foeAtDecision);
            if (waste.isNotEmpty && Platform.environment['SHOW_WASTE'] != null) {
              // ignore: avoid_print
              print(
                '$opponentName game $games ($aiSeat): $waste\n${outcome.log.split('\n').where((l) => l.contains('|-fail|') || l.contains('|-immune|') || l.startsWith('|move|$aiSeat') || l.startsWith('|turn|')).join('\n')}',
              );
            }
            waste.forEach((move, n) {
              wasted.update(move, (total) => total + n, ifAbsent: () => n);
            });
          }
        }
        final rate = wins / games;
        report.writeln(
          'vs $opponentName: $wins/$games won (${(rate * 100).toStringAsFixed(0)}%), '
          '${(turns / games).toStringAsFixed(1)} turns per battle',
        );
        rates[opponentName] = rate;
      }

      micros.sort();
      final wastedTotal = wasted.values.fold(0, (a, b) => a + b);
      report
        ..writeln(
          'decisions: $aiMoves, back-to-back switches: $backToBack, rejected: ${rejected.length}',
        )
        ..writeln('wasted moves: $wastedTotal $wasted')
        ..writeln(
          'decision time: median ${micros[micros.length ~/ 2]} µs, '
          'max ${micros.last} µs',
        );
      // ignore: avoid_print
      print(report);
      expect(rejected, isEmpty, reason: '$report');
      expect(rates['random'], greaterThanOrEqualTo(0.95), reason: '$report');
      expect(rates['greedy'], greaterThanOrEqualTo(0.65), reason: '$report');
      expect(wastedTotal / aiMoves, lessThan(0.02), reason: '$report');
      expect(backToBack / aiMoves, lessThan(0.03), reason: '$report');
    },
    timeout: const Timeout(Duration(minutes: 30)),
  );

  test('mega evolves on its first move', () async {
    if (engine == null) {
      markTestSkipped('Node engine not installed');
      return;
    }
    final charizard = {
      ...(await engine!.call('suggest', '"charizard"'))! as Map<String, dynamic>,
      'item': 'charizarditex',
      'name': BattleTeam.slotName(0),
    };
    final rival = await team('B', ['blastoise', 'venusaur']);
    final outcome = await playBattle(
      engine!.call,
      setupJson: jsonEncode({
        'seed': seed(7),
        'p1': {
          'name': 'A',
          'sets': [charizard],
        },
        'p2': rival,
      }),
      p1: BattleAi(),
      p2: BattleAi(),
    );
    final log = outcome.log.split('\n');
    final mega = log.indexWhere(
      (line) => line.startsWith('|detailschange|p1a: ') && line.contains('Charizard-Mega-X'),
    );
    expect(mega, isNot(-1));
    expect(log.take(mega).where((line) => line.startsWith('|turn|')), hasLength(1));

    // The scene sees the Mega Evolution and the form to draw.
    final events = BattleLog.parse(outcome.log);
    final form = events.whereType<FormChangeEvent>().single;
    expect(form.pokeApiName, 'charizard-mega-x');
    expect(events.whereType<MegaEvent>().single.actor, form.actor);
    expect(BattleScript(events).events.last, isA<WinEvent>());
  });
}
