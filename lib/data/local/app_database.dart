import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Owns the SQLite connection and schema.
///
/// Tables:
/// - `pokemon`: the National Pokédex catalog (id, name, types), synced from PokeAPI.
/// - `favorite`: ids the user saved, with the time they were added.
/// - `response_cache`: raw JSON responses keyed by API path, for offline reads.
/// - `metadata`: small key/value settings such as the last catalog sync.
class AppDatabase {
  AppDatabase._(this.db);

  static const fileName = 'pokedex.db';
  static const _schemaVersion = 1;

  final Database db;

  /// Opens (and creates if needed) the database. Pass [factory] and [path]
  /// in tests, e.g. `databaseFactoryFfi` and `inMemoryDatabasePath`.
  static Future<AppDatabase> open({DatabaseFactory? factory, String? path}) async {
    final dbFactory = factory ?? databaseFactory;
    final dbPath = path ?? p.join(await dbFactory.getDatabasesPath(), fileName);
    final db = await dbFactory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: _schemaVersion,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: _createSchema,
      ),
    );
    return AppDatabase._(db);
  }

  static Future<void> _createSchema(Database db, int version) async {
    final batch = db.batch()
      ..execute('''
        CREATE TABLE pokemon (
          id INTEGER PRIMARY KEY,
          name TEXT NOT NULL,
          primary_type TEXT,
          secondary_type TEXT
        )''')
      ..execute('CREATE INDEX idx_pokemon_name ON pokemon (name)')
      ..execute('CREATE INDEX idx_pokemon_types ON pokemon (primary_type, secondary_type)')
      ..execute('''
        CREATE TABLE favorite (
          pokemon_id INTEGER PRIMARY KEY,
          added_at INTEGER NOT NULL
        )''')
      ..execute('''
        CREATE TABLE response_cache (
          path TEXT PRIMARY KEY,
          body TEXT NOT NULL,
          fetched_at INTEGER NOT NULL
        )''')
      ..execute('''
        CREATE TABLE metadata (
          key TEXT PRIMARY KEY,
          value TEXT NOT NULL
        )''');
    await batch.commit(noResult: true);
  }

  Future<void> close() => db.close();
}
