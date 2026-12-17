import 'package:pokedex/domain/collection.dart';
import 'package:pokedex/domain/shiny_hunt.dart';
import 'package:sqflite/sqflite.dart';

/// Reads and writes `collection_entry` and `shiny_hunt`.
class CollectionDao {
  CollectionDao(this._db);

  final Database _db;

  Future<Map<int, CollectionStatus>> statuses() async {
    final rows = await _db.query('collection_entry', columns: ['pokemon_id', 'status']);
    return {
      for (final row in rows)
        row['pokemon_id']! as int: CollectionStatus.fromIndex(row['status']! as int),
    };
  }

  /// Unseen is the default, so it removes the row instead of storing it.
  Future<void> setStatus(int pokemonId, CollectionStatus status, DateTime at) =>
      status == CollectionStatus.unseen
      ? _db.delete('collection_entry', where: 'pokemon_id = ?', whereArgs: [pokemonId])
      : _db.insert('collection_entry', {
          'pokemon_id': pokemonId,
          'status': status.index,
          'updated_at': at.millisecondsSinceEpoch,
        }, conflictAlgorithm: ConflictAlgorithm.replace);

  /// Newest first.
  Future<List<ShinyHunt>> hunts() async {
    final rows = await _db.query('shiny_hunt', orderBy: 'started_at DESC, id DESC');
    return [
      for (final row in rows)
        ShinyHunt(
          id: row['id']! as int,
          pokemonId: row['pokemon_id']! as int,
          encounters: row['encounters']! as int,
          startedAt: DateTime.fromMillisecondsSinceEpoch(row['started_at']! as int),
          foundAt: switch (row['found_at']) {
            final int millis => DateTime.fromMillisecondsSinceEpoch(millis),
            _ => null,
          },
        ),
    ];
  }

  Future<int> insertHunt(int pokemonId, DateTime startedAt) => _db.insert('shiny_hunt', {
    'pokemon_id': pokemonId,
    'encounters': 0,
    'started_at': startedAt.millisecondsSinceEpoch,
  });

  Future<void> updateHunt(ShinyHunt hunt) => _db.update(
    'shiny_hunt',
    {'encounters': hunt.encounters, 'found_at': hunt.foundAt?.millisecondsSinceEpoch},
    where: 'id = ?',
    whereArgs: [hunt.id],
  );

  Future<void> deleteHunt(int huntId) =>
      _db.delete('shiny_hunt', where: 'id = ?', whereArgs: [huntId]);
}
