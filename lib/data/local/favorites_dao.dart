import 'package:sqflite/sqflite.dart';

/// Reads and writes the `favorite` table.
class FavoritesDao {
  FavoritesDao(this._db);

  final Database _db;

  Future<Set<int>> ids() async {
    final rows = await _db.query('favorite', columns: ['pokemon_id']);
    return {for (final row in rows) row['pokemon_id']! as int};
  }

  Future<void> add(int pokemonId, DateTime addedAt) => _db.insert('favorite', {
    'pokemon_id': pokemonId,
    'added_at': addedAt.millisecondsSinceEpoch,
  }, conflictAlgorithm: ConflictAlgorithm.replace);

  Future<void> remove(int pokemonId) =>
      _db.delete('favorite', where: 'pokemon_id = ?', whereArgs: [pokemonId]);
}
