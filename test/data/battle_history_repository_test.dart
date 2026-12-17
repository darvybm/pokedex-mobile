import 'package:flutter_test/flutter_test.dart';

import 'package:pokedex/data/local/app_database.dart';
import 'package:pokedex/data/repositories/battle_history_repository.dart';
import 'package:pokedex/domain/battle/battle_set.dart';
import 'package:pokedex/domain/battle/shared_team.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

SharedTeam _team(String name, String species) => SharedTeam(
  name: name,
  members: [
    SharedMember(
      pokemonId: 6,
      set: BattleSet(
        species: species,
        moves: const ['flamethrower'],
        ability: 'Blaze',
        item: '',
        nature: 'Timid',
        evs: const {'spa': 252},
      ),
    ),
  ],
);

void main() {
  sqfliteFfiInit();

  late AppDatabase database;
  late BattleHistoryRepository repository;

  setUp(() async {
    database = await AppDatabase.open(factory: databaseFactoryFfi, path: inMemoryDatabasePath);
    repository = BattleHistoryRepository(database.db);
  });

  tearDown(() => database.close());

  test('keeps both teams so the same battle can be rebuilt', () async {
    final mine = _team('Fuego', 'Charizard');
    final rival = _team('Agua', 'Blastoise');
    await repository.add(
      mine: mine,
      rival: rival,
      round: 2,
      outcome: BattleOutcome.win,
      turns: 14,
      remaining: 3,
      playedAt: DateTime(2026, 12, 16, 9),
    );
    await repository.add(
      mine: mine,
      rival: rival,
      round: 3,
      outcome: BattleOutcome.loss,
      turns: 9,
      remaining: 1,
      playedAt: DateTime(2026, 12, 16, 10),
    );

    final history = await repository.recent();
    expect(history.map((e) => e.round), [3, 2]);
    final first = history.last;
    expect(first.mine, mine);
    expect(first.rival, rival);
    expect(first.outcome, BattleOutcome.win);
    expect(first.match, BattleMatch(mine, rival, round: 2));
    expect(first.match.seed, BattleMatch(mine, rival, round: 2).seed);

    final tally = await repository.tally();
    expect((tally.wins, tally.losses, tally.draws, tally.total), (1, 1, 0, 2));

    await repository.clear();
    expect(await repository.recent(), isEmpty);
  });
}
