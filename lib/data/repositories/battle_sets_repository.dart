import 'dart:convert';

import 'package:pokedex/domain/battle/battle_set.dart';
import 'package:sqflite/sqflite.dart';

/// Battle sets the user edited, per team member. Members without a saved
/// set battle with the engine's suggestion.
class BattleSetsRepository {
  BattleSetsRepository(this._db);

  final Database _db;

  Future<BattleSet?> get(int teamId, int pokemonId) async {
    final rows = await _db.query(
      'battle_set',
      columns: ['data'],
      where: 'team_id = ? AND pokemon_id = ?',
      whereArgs: [teamId, pokemonId],
    );
    if (rows.isEmpty) return null;
    return BattleSet.fromJson(jsonDecode(rows.first['data']! as String) as Map<String, dynamic>);
  }

  Future<void> save(int teamId, int pokemonId, BattleSet set) => _db.insert('battle_set', {
    'team_id': teamId,
    'pokemon_id': pokemonId,
    'data': jsonEncode(set.toJson()),
    'updated_at': DateTime.now().millisecondsSinceEpoch,
  }, conflictAlgorithm: ConflictAlgorithm.replace);

  /// Goes back to the suggested set.
  Future<void> reset(int teamId, int pokemonId) => _db.delete(
    'battle_set',
    where: 'team_id = ? AND pokemon_id = ?',
    whereArgs: [teamId, pokemonId],
  );
}
