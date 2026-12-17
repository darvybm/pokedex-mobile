import 'package:flutter/foundation.dart';
import 'package:pokedex/domain/battle/shared_team.dart';
import 'package:sqflite/sqflite.dart';

/// A team scanned from another phone, kept for rematches.
@immutable
class Rival {
  const Rival({required this.id, required this.team, required this.addedAt});

  final int id;
  final SharedTeam team;
  final DateTime addedAt;
}

/// Rivals the user scanned. Scanning the same team again keeps one entry.
class RivalsRepository {
  RivalsRepository(this._db);

  final Database _db;

  /// Most recently scanned first. Codes that no longer decode are skipped.
  Future<List<Rival>> all() async {
    final rows = await _db.query('rival', orderBy: 'added_at DESC, id DESC');
    return [
      for (final row in rows)
        if (_decode(row['code']! as String) case final team?)
          Rival(
            id: row['id']! as int,
            team: team,
            addedAt: DateTime.fromMillisecondsSinceEpoch(row['added_at']! as int),
          ),
    ];
  }

  /// Saves [team] (or moves it to the top if it was already saved).
  Future<int> save(SharedTeam team) async {
    final code = team.encode();
    final now = DateTime.now().millisecondsSinceEpoch;
    final existing = await _db.query(
      'rival',
      columns: ['id'],
      where: 'code = ?',
      whereArgs: [code],
    );
    if (existing.isNotEmpty) {
      final id = existing.first['id']! as int;
      await _db.update('rival', {'added_at': now}, where: 'id = ?', whereArgs: [id]);
      return id;
    }
    return _db.insert('rival', {'name': team.name, 'code': code, 'added_at': now});
  }

  Future<void> delete(int id) => _db.delete('rival', where: 'id = ?', whereArgs: [id]);

  static SharedTeam? _decode(String code) {
    try {
      return SharedTeam.decode(code);
    } on FormatException {
      return null;
    }
  }
}
