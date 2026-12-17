import 'package:flutter/foundation.dart';
import 'package:pokedex/domain/battle/shared_team.dart';
import 'package:sqflite/sqflite.dart';

/// How a battle ended for the user.
enum BattleOutcome { win, loss, draw }

/// One battle the user played. Both teams are kept as they were, so
/// [BattleMatch] rebuilds the very same battle to watch it again.
@immutable
class BattleHistoryEntry {
  const BattleHistoryEntry({
    required this.id,
    required this.playedAt,
    required this.mine,
    required this.rival,
    required this.round,
    required this.outcome,
    required this.turns,
    required this.remaining,
  });

  final int id;
  final DateTime playedAt;
  final SharedTeam mine;
  final SharedTeam rival;

  /// Which battle of the series between the two teams ([BattleMatch.round]).
  final int round;
  final BattleOutcome outcome;
  final int turns;

  /// Pokémon the winner had left; 0 for a draw.
  final int remaining;

  BattleMatch get match => BattleMatch(mine, rival, round: round);
}

/// Wins, losses and draws.
@immutable
class BattleTally {
  const BattleTally({this.wins = 0, this.losses = 0, this.draws = 0});

  final int wins;
  final int losses;
  final int draws;

  int get total => wins + losses + draws;
}

/// The battles the user played, newest first.
class BattleHistoryRepository {
  BattleHistoryRepository(this._db);

  final Database _db;

  /// The newest [limit] battles. Rows whose codes no longer decode are skipped.
  Future<List<BattleHistoryEntry>> recent({int limit = 30}) async {
    final rows = await _db.query(
      'battle_history',
      orderBy: 'played_at DESC, id DESC',
      limit: limit,
    );
    return [
      for (final row in rows)
        if ((_decode(row['mine']! as String), _decode(row['rival']! as String)) case (
          final mine?,
          final rival?,
        ))
          BattleHistoryEntry(
            id: row['id']! as int,
            playedAt: DateTime.fromMillisecondsSinceEpoch(row['played_at']! as int),
            mine: mine,
            rival: rival,
            round: row['round']! as int,
            outcome: BattleOutcome.values.byName(row['outcome']! as String),
            turns: row['turns']! as int,
            remaining: row['remaining']! as int,
          ),
    ];
  }

  Future<BattleTally> tally() async {
    final rows = await _db.rawQuery(
      'SELECT outcome, COUNT(*) AS n FROM battle_history GROUP BY outcome',
    );
    final counts = {for (final row in rows) row['outcome']! as String: row['n']! as int};
    return BattleTally(
      wins: counts['win'] ?? 0,
      losses: counts['loss'] ?? 0,
      draws: counts['draw'] ?? 0,
    );
  }

  Future<int> add({
    required SharedTeam mine,
    required SharedTeam rival,
    required int round,
    required BattleOutcome outcome,
    required int turns,
    required int remaining,
    DateTime? playedAt,
  }) => _db.insert('battle_history', {
    'played_at': (playedAt ?? DateTime.now()).millisecondsSinceEpoch,
    'mine': mine.encode(),
    'rival': rival.encode(),
    'round': round,
    'outcome': outcome.name,
    'turns': turns,
    'remaining': remaining,
  });

  Future<void> clear() => _db.delete('battle_history');

  static SharedTeam? _decode(String code) {
    try {
      return SharedTeam.decode(code);
    } on FormatException {
      return null;
    }
  }
}
