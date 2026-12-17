import 'package:sqflite/sqflite.dart';

/// A cached API response and when it was fetched.
typedef CachedResponse = ({String body, DateTime fetchedAt});

/// Reads and writes `response_cache` and `metadata`.
class CacheDao {
  CacheDao(this._db);

  final Database _db;

  Future<CachedResponse?> read(String path) async {
    final rows = await _db.query('response_cache', where: 'path = ?', whereArgs: [path], limit: 1);
    if (rows.isEmpty) return null;
    final row = rows.first;
    return (
      body: row['body']! as String,
      fetchedAt: DateTime.fromMillisecondsSinceEpoch(row['fetched_at']! as int),
    );
  }

  Future<void> write(String path, String body, DateTime fetchedAt) => _db.insert('response_cache', {
    'path': path,
    'body': body,
    'fetched_at': fetchedAt.millisecondsSinceEpoch,
  }, conflictAlgorithm: ConflictAlgorithm.replace);

  Future<String?> metadata(String key) async {
    final rows = await _db.query('metadata', where: 'key = ?', whereArgs: [key], limit: 1);
    return rows.isEmpty ? null : rows.first['value']! as String;
  }

  Future<void> setMetadata(String key, String value) => _db.insert('metadata', {
    'key': key,
    'value': value,
  }, conflictAlgorithm: ConflictAlgorithm.replace);
}
