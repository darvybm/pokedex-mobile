import 'dart:convert';

import 'package:pokedex/domain/battle/battle_snapshot.dart';

/// Calls the engine's JSON API: `PokedexBattle.call(method, argsJson)`,
/// returning the unwrapped value (or throwing on an engine error).
typedef EngineCall = Future<Object?> Function(String method, String argsJson);

/// Anything that can pick a side's choices: the app's AI, or a baseline
/// player in tests.
abstract interface class BattlePlayer {
  /// The engine's choice string (`move N`, `switch N`, `default`…).
  String choose(SideSnapshot s, {required int turn});
}

/// How a played battle ended.
class BattleOutcome {
  const BattleOutcome({required this.log, required this.winner, required this.turns});

  final String log;

  /// `p1`, `p2`, or `null` for a draw.
  final String? winner;
  final int turns;
}

/// Plays a whole battle: snapshot, each player's choice, repeat until
/// someone wins. [setupJson] is `{seed, p1, p2}` as the engine's `start`
/// takes it.
Future<BattleOutcome> playBattle(
  EngineCall call, {
  required String setupJson,
  required BattlePlayer p1,
  required BattlePlayer p2,
}) async {
  /// Far above any real battle; stops a stalemate (e.g. two walls that can
  /// only heal) from looping forever. The engine then calls it a draw.
  const maxDecisions = 1000;

  final id = (await call('start', setupJson))! as int;
  final players = {'p1': p1, 'p2': p2};
  var turn = 0;
  try {
    for (var i = 0; i < maxDecisions; i++) {
      final state = (await call('snapshot', '$id'))! as Map<String, dynamic>;
      turn = state['turn'] as int;
      if (state['ended'] == true) break;
      final choices = {
        for (final side in const ['p1', 'p2'])
          side: players[side]!.choose(
            SideSnapshot.fromJson(state[side] as Map<String, dynamic>),
            turn: turn,
          ),
      };
      final result =
          (await call('choose', jsonEncode({'id': id, 'choices': choices})))!
              as Map<String, dynamic>;
      turn = result['turn'] as int;
      if (result['ended'] == true) break;
    }
    final log = (await call('log', '$id'))! as String;
    final end = (await call('end', '$id'))! as Map<String, dynamic>;
    final winner = end['winner'] as String?;
    return BattleOutcome(
      log: log,
      winner: winner == 'p1' || winner == 'p2' ? winner : null,
      turns: turn,
    );
  } on Object {
    await call('end', '$id');
    rethrow;
  }
}
