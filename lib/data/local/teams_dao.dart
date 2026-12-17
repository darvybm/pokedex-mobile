import 'package:pokedex/domain/team.dart';
import 'package:sqflite/sqflite.dart';

/// Reads and writes the `team` and `team_member` tables, and the active team
/// id kept in `metadata`.
class TeamsDao {
  TeamsDao(this._db);

  static const _activeTeamKey = 'active_team_id';

  final Database _db;

  /// Every team, oldest first, with its members in slot order.
  Future<List<Team>> all() async {
    final teams = await _db.query('team', orderBy: 'created_at, id');
    final members = await _db.query('team_member', orderBy: 'team_id, slot');
    final idsByTeam = <int, List<int>>{};
    for (final row in members) {
      (idsByTeam[row['team_id']! as int] ??= []).add(row['pokemon_id']! as int);
    }
    return [
      for (final row in teams)
        Team(
          id: row['id']! as int,
          name: row['name']! as String,
          color: TeamColor.fromName(row['color']! as String),
          memberIds: idsByTeam[row['id']! as int] ?? const [],
          createdAt: DateTime.fromMillisecondsSinceEpoch(row['created_at']! as int),
        ),
    ];
  }

  /// Creates a team and returns its id.
  Future<int> insert({
    required String name,
    required TeamColor color,
    required DateTime createdAt,
    List<int> memberIds = const [],
  }) => _db.transaction((txn) async {
    final id = await txn.insert('team', {
      'name': name,
      'color': color.name,
      'created_at': createdAt.millisecondsSinceEpoch,
    });
    await _writeMembers(txn, id, memberIds);
    return id;
  });

  Future<void> update(int teamId, {required String name, required TeamColor color}) =>
      _db.update('team', {'name': name, 'color': color.name}, where: 'id = ?', whereArgs: [teamId]);

  /// Replaces the members of [teamId] with [memberIds], in that order.
  Future<void> setMembers(int teamId, List<int> memberIds) =>
      _db.transaction((txn) => _writeMembers(txn, teamId, memberIds));

  /// Members are removed by the foreign key cascade.
  Future<void> delete(int teamId) => _db.delete('team', where: 'id = ?', whereArgs: [teamId]);

  Future<int?> activeTeamId() async {
    final rows = await _db.query(
      'metadata',
      where: 'key = ?',
      whereArgs: [_activeTeamKey],
      limit: 1,
    );
    return rows.isEmpty ? null : int.tryParse(rows.first['value']! as String);
  }

  Future<void> setActiveTeamId(int teamId) => _db.insert('metadata', {
    'key': _activeTeamKey,
    'value': '$teamId',
  }, conflictAlgorithm: ConflictAlgorithm.replace);

  static Future<void> _writeMembers(Transaction txn, int teamId, List<int> memberIds) async {
    await txn.delete('team_member', where: 'team_id = ?', whereArgs: [teamId]);
    final batch = txn.batch();
    for (final (slot, pokemonId) in memberIds.take(Team.maxSize).indexed) {
      batch.insert('team_member', {'team_id': teamId, 'slot': slot, 'pokemon_id': pokemonId});
    }
    await batch.commit(noResult: true);
  }
}
