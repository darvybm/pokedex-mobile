import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'package:pokedex/data/local/app_database.dart';
import 'package:pokedex/data/local/teams_dao.dart';
import 'package:pokedex/data/repositories/teams_repository.dart';
import 'package:pokedex/domain/team.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  late AppDatabase database;
  late TeamsRepository repository;
  var now = DateTime(2026, 12, 16, 10);

  setUp(() async {
    database = await AppDatabase.open(factory: databaseFactoryFfi, path: inMemoryDatabasePath);
    repository = TeamsRepository(TeamsDao(database.db), clock: () => now);
  });

  tearDown(() => database.close());

  test('creates a team, makes it active and keeps member order', () async {
    final id = await repository.create(
      name: 'Kanto',
      color: TeamColor.blue,
      memberIds: [25, 6, 25, 1],
    );

    final teams = await repository.teams();
    expect(teams, hasLength(1));
    expect(teams.single.name, 'Kanto');
    expect(teams.single.color, TeamColor.blue);
    expect(teams.single.memberIds, [25, 6, 1], reason: 'duplicates are dropped');
    expect(await repository.activeTeamId(), id);
  });

  test('never stores more than six members', () async {
    final id = await repository.create(name: 'Big', color: TeamColor.green);
    await repository.setMembers(id, [1, 2, 3, 4, 5, 6, 7, 8]);
    expect((await repository.teams()).single.memberIds, [1, 2, 3, 4, 5, 6]);
  });

  test('updates, duplicates without activating, and deletes with members', () async {
    final first = await repository.create(name: 'A', color: TeamColor.green, memberIds: [1]);
    now = now.add(const Duration(minutes: 1));
    final copy = await repository.create(
      name: 'A (copy)',
      color: TeamColor.green,
      memberIds: [1],
      activate: false,
    );
    expect(await repository.activeTeamId(), first);

    await repository.update(first, name: 'Renamed', color: TeamColor.pink);
    await repository.delete(copy);

    final teams = await repository.teams();
    expect(teams.map((t) => t.name), ['Renamed']);
    expect(teams.single.color, TeamColor.pink);
    final orphans = await database.db.query('team_member', where: 'team_id = ?', whereArgs: [copy]);
    expect(orphans, isEmpty);
  });

  test('upgrading a version 1 database adds the newer tables and keeps data', () async {
    final dir = await Directory.systemTemp.createTemp('pokedex_db_test');
    addTearDown(() => dir.delete(recursive: true));
    final path = p.join(dir.path, 'legacy.db');

    // A database created before teams existed, with a favorite in it.
    final legacy = await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) async {
          await db.execute(
            'CREATE TABLE favorite (pokemon_id INTEGER PRIMARY KEY, added_at INTEGER NOT NULL)',
          );
          await db.execute('CREATE TABLE metadata (key TEXT PRIMARY KEY, value TEXT NOT NULL)');
          await db.insert('favorite', {'pokemon_id': 25, 'added_at': 0});
          await db.insert('metadata', {'key': 'catalog_synced_at', 'value': '2026-01-01'});
        },
      ),
    );
    await legacy.close();

    final upgraded = await AppDatabase.open(factory: databaseFactoryFfi, path: path);
    addTearDown(upgraded.close);

    final upgradedRepository = TeamsRepository(TeamsDao(upgraded.db));
    await upgradedRepository.create(name: 'After upgrade', color: TeamColor.yellow, memberIds: [7]);
    expect((await upgradedRepository.teams()).single.memberIds, [7]);
    expect(await upgraded.db.query('favorite'), hasLength(1));
    expect(await upgraded.db.query('collection_entry'), isEmpty);
    expect(await upgraded.db.query('shiny_hunt'), isEmpty);
    expect(await upgraded.db.query('battle_set'), isEmpty);
    expect(await upgraded.db.query('rival'), isEmpty);
    expect(await upgraded.db.query('battle_history'), isEmpty);
    // The catalog syncs again to pick up alternate forms.
    expect(await upgraded.db.query('metadata', where: "key = 'catalog_synced_at'"), isEmpty);
    expect(await upgraded.db.getVersion(), 7);
  });
}
