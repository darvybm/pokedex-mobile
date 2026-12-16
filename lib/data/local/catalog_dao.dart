import 'package:pokedex/domain/collection.dart';
import 'package:pokedex/domain/pokemon_query.dart';
import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/domain/pokemon_type.dart';
import 'package:sqflite/sqflite.dart';

/// Reads and writes the `pokemon` catalog table.
class CatalogDao {
  CatalogDao(this._db);

  final Database _db;

  Future<int> count() async =>
      Sqflite.firstIntValue(await _db.rawQuery('SELECT COUNT(*) FROM pokemon')) ?? 0;

  /// Replaces the whole catalog in one transaction.
  Future<void> replaceAll(Iterable<PokemonSummary> entries) => _db.transaction((txn) async {
    await txn.delete('pokemon');
    final batch = txn.batch();
    for (final entry in entries) {
      batch.insert('pokemon', {
        'id': entry.id,
        'name': entry.name,
        'primary_type': entry.types.firstOrNull?.name,
        'secondary_type': entry.types.elementAtOrNull(1)?.name,
      });
    }
    await batch.commit(noResult: true);
  });

  /// One page of the catalog matching [query], ordered by Pokédex number
  /// (or by most recently added when listing favorites).
  Future<List<PokemonSummary>> page(
    PokemonQuery query, {
    required int limit,
    required int offset,
  }) async {
    final (:from, :where, :args) = _filter(query);
    final order = query.favoritesOnly ? 'f.added_at DESC, p.id' : 'p.id';
    final rows = await _db.rawQuery(
      'SELECT p.* FROM $from $where ORDER BY $order LIMIT ? OFFSET ?',
      [...args, limit, offset],
    );
    return rows.map(_fromRow).toList();
  }

  /// How many entries match [query].
  Future<int> countMatching(PokemonQuery query) async {
    final (:from, :where, :args) = _filter(query);
    return Sqflite.firstIntValue(await _db.rawQuery('SELECT COUNT(*) FROM $from $where', args)) ??
        0;
  }

  static ({String from, String where, List<Object> args}) _filter(PokemonQuery query) {
    final where = <String>[];
    final args = <Object>[];

    final search = normalizeSearch(query.search);
    if (search.isNotEmpty) {
      if (int.tryParse(search) case final number?) {
        where.add("(p.id = ? OR p.name LIKE ? ESCAPE '\\')");
        args.addAll([number, '%${_escapeLike(search)}%']);
      } else {
        where.add("p.name LIKE ? ESCAPE '\\'");
        args.add('%${_escapeLike(search)}%');
      }
    }

    if (query.type case final type?) {
      where.add('(p.primary_type = ? OR p.secondary_type = ?)');
      args.addAll([type.name, type.name]);
    }

    if (query.region case final region?) {
      where.add('p.id BETWEEN ? AND ?');
      args.addAll([region.firstId, region.lastId]);
    }

    final status = 'COALESCE(c.status, ${CollectionStatus.unseen.index})';
    switch (query.collection) {
      case CollectionFilter.all:
        break;
      case CollectionFilter.caught:
        where.add('$status = ${CollectionStatus.caught.index}');
      case CollectionFilter.seen:
        where.add('$status = ${CollectionStatus.seen.index}');
      case CollectionFilter.missing:
        where.add('$status <> ${CollectionStatus.caught.index}');
    }

    final joins = [
      if (query.favoritesOnly) 'JOIN favorite f ON f.pokemon_id = p.id',
      if (query.collection != CollectionFilter.all)
        'LEFT JOIN collection_entry c ON c.pokemon_id = p.id',
    ];
    return (
      from: ['pokemon p', ...joins].join(' '),
      where: where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}',
      args: args,
    );
  }

  /// Every entry from [firstId] to [lastId], in Pokédex order.
  Future<List<PokemonSummary>> range(int firstId, int lastId) async => (await _db.query(
    'pokemon',
    where: 'id BETWEEN ? AND ?',
    whereArgs: [firstId, lastId],
    orderBy: 'id',
  )).map(_fromRow).toList();

  /// The whole catalog in Pokédex order (about a thousand small rows).
  Future<List<PokemonSummary>> all() async =>
      (await _db.query('pokemon', orderBy: 'id')).map(_fromRow).toList();

  Future<PokemonSummary?> byId(int id) async {
    final rows = await _db.query('pokemon', where: 'id = ?', whereArgs: [id], limit: 1);
    return rows.isEmpty ? null : _fromRow(rows.first);
  }

  Future<Map<int, PokemonSummary>> byIds(Iterable<int> ids) async {
    final list = ids.toList();
    if (list.isEmpty) return {};
    final placeholders = List.filled(list.length, '?').join(',');
    final rows = await _db.rawQuery('SELECT * FROM pokemon WHERE id IN ($placeholders)', list);
    return {for (final row in rows) row['id']! as int: _fromRow(row)};
  }

  /// The entry at [index] (0-based) in Pokédex order.
  Future<PokemonSummary?> atIndex(int index) async {
    final rows = await _db.query('pokemon', orderBy: 'id', limit: 1, offset: index);
    return rows.isEmpty ? null : _fromRow(rows.first);
  }

  /// Lowercases, trims and strips a leading `#` and zeros from numbers,
  /// so `#025`, `025` and `25` all match Pikachu.
  static String normalizeSearch(String raw) {
    var value = raw.trim().toLowerCase();
    if (value.startsWith('#')) value = value.substring(1);
    final number = int.tryParse(value);
    return number != null ? '$number' : value.replaceAll(' ', '-');
  }

  static String _escapeLike(String value) =>
      value.replaceAll(r'\', r'\\').replaceAll('%', r'\%').replaceAll('_', r'\_');

  static PokemonSummary _fromRow(Map<String, Object?> row) => PokemonSummary(
    id: row['id']! as int,
    name: row['name']! as String,
    types: [
      for (final column in ['primary_type', 'secondary_type'])
        if (row[column] case final String name) ?PokemonType.fromName(name),
    ],
  );
}
