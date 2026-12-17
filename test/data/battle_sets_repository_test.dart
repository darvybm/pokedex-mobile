import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/data/local/app_database.dart';
import 'package:pokedex/data/local/teams_dao.dart';
import 'package:pokedex/data/repositories/battle_sets_repository.dart';
import 'package:pokedex/data/repositories/teams_repository.dart';
import 'package:pokedex/domain/battle/battle_set.dart';
import 'package:pokedex/domain/team.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  late AppDatabase database;
  late BattleSetsRepository sets;
  late TeamsRepository teams;

  setUp(() async {
    database = await AppDatabase.open(factory: databaseFactoryFfi, path: inMemoryDatabasePath);
    sets = BattleSetsRepository(database.db);
    teams = TeamsRepository(TeamsDao(database.db));
  });

  tearDown(() => database.close());

  const set = BattleSet(
    species: 'Pikachu',
    moves: ['thunderbolt', 'surf'],
    ability: 'lightningrod',
    item: 'lightball',
    nature: 'Timid',
    evs: {'spa': 252, 'spe': 252, 'hp': 4},
  );

  test('saves, replaces and resets a member set', () async {
    final teamId = await teams.create(name: 'A', color: TeamColor.green);
    expect(await sets.get(teamId, 25), isNull);
    await sets.save(teamId, 25, set);
    expect(await sets.get(teamId, 25), set);
    await sets.save(teamId, 25, set.copyWith(item: 'choicespecs'));
    expect((await sets.get(teamId, 25))!.item, 'choicespecs');
    await sets.reset(teamId, 25);
    expect(await sets.get(teamId, 25), isNull);
  });

  test('deleting a team deletes its sets', () async {
    final teamId = await teams.create(name: 'A', color: TeamColor.green);
    await sets.save(teamId, 25, set);
    await teams.delete(teamId);
    expect(await sets.get(teamId, 25), isNull);
  });
}
