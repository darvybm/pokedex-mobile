import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Owns the SQLite connection and schema.
///
/// Tables:
/// - `pokemon`: the National Pokédex catalog (id, name, types), synced from PokeAPI;
///   since v5 it also holds alternate forms (ids from 10000), for search.
/// - `favorite`: ids the user saved, with the time they were added.
/// - `response_cache`: raw JSON responses keyed by API path, for offline reads.
/// - `metadata`: small key/value settings such as the last catalog sync.
/// - `team` and `team_member` (since v2): the user's teams and their slots.
/// - `collection_entry` (since v3): Pokémon the user marked as seen or caught.
/// - `shiny_hunt` (since v3): encounter counters for shiny hunts.
/// - `battle_set` (since v4): the battle set of each team member, as JSON.
/// - `rival` (since v6): teams scanned from other phones, as their QR code.
/// - `battle_history` (since v7): battles played, with both teams as codes
///   so each one can be watched again.
class AppDatabase {
  AppDatabase._(this.db);

  static const fileName = 'pokedex.db';
  static const _schemaVersion = 7;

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
        onUpgrade: _upgradeSchema,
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
    _createTeamTables(batch);
    _createProgressTables(batch);
    _createBattleTables(batch);
    _createRivalTable(batch);
    _createHistoryTable(batch);
    await batch.commit(noResult: true);
  }

  static Future<void> _upgradeSchema(Database db, int from, int to) async {
    final batch = db.batch();
    if (from < 2) _createTeamTables(batch);
    if (from < 3) _createProgressTables(batch);
    if (from < 4) _createBattleTables(batch);
    // v5 adds alternate forms to the catalog: sync it again on next launch.
    if (from < 5) batch.delete('metadata', where: 'key = ?', whereArgs: ['catalog_synced_at']);
    if (from < 6) _createRivalTable(batch);
    if (from < 7) _createHistoryTable(batch);
    await batch.commit(noResult: true);
  }

  static void _createTeamTables(Batch batch) => batch
    ..execute('''
      CREATE TABLE team (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        color TEXT NOT NULL,
        created_at INTEGER NOT NULL
      )''')
    ..execute('''
      CREATE TABLE team_member (
        team_id INTEGER NOT NULL REFERENCES team (id) ON DELETE CASCADE,
        slot INTEGER NOT NULL,
        pokemon_id INTEGER NOT NULL,
        PRIMARY KEY (team_id, slot),
        UNIQUE (team_id, pokemon_id)
      )''');

  static void _createProgressTables(Batch batch) => batch
    ..execute('''
      CREATE TABLE collection_entry (
        pokemon_id INTEGER PRIMARY KEY,
        status INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )''')
    ..execute('''
      CREATE TABLE shiny_hunt (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        pokemon_id INTEGER NOT NULL,
        encounters INTEGER NOT NULL DEFAULT 0,
        started_at INTEGER NOT NULL,
        found_at INTEGER
      )''');

  static void _createBattleTables(Batch batch) => batch.execute('''
    CREATE TABLE battle_set (
      team_id INTEGER NOT NULL REFERENCES team (id) ON DELETE CASCADE,
      pokemon_id INTEGER NOT NULL,
      data TEXT NOT NULL,
      updated_at INTEGER NOT NULL,
      PRIMARY KEY (team_id, pokemon_id)
    )''');

  static void _createRivalTable(Batch batch) => batch.execute('''
    CREATE TABLE rival (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      code TEXT NOT NULL UNIQUE,
      added_at INTEGER NOT NULL
    )''');

  static void _createHistoryTable(Batch batch) => batch.execute('''
    CREATE TABLE battle_history (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      played_at INTEGER NOT NULL,
      mine TEXT NOT NULL,
      rival TEXT NOT NULL,
      round INTEGER NOT NULL,
      outcome TEXT NOT NULL,
      turns INTEGER NOT NULL,
      remaining INTEGER NOT NULL
    )''');

  Future<void> close() => db.close();
}
