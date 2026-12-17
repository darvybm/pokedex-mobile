import 'package:flutter_test/flutter_test.dart';

import 'package:pokedex/data/local/app_database.dart';
import 'package:pokedex/data/local/cache_dao.dart';
import 'package:pokedex/data/local/catalog_dao.dart';
import 'package:pokedex/data/local/collection_dao.dart';
import 'package:pokedex/data/remote/parsers.dart';
import 'package:pokedex/data/repositories/collection_repository.dart';
import 'package:pokedex/domain/collection.dart';
import 'package:pokedex/domain/game_item.dart';
import 'package:pokedex/domain/pokemon_query.dart';
import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/domain/pokemon_type.dart';
import 'package:pokedex/domain/quiz.dart';
import 'package:pokedex/domain/region.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  late AppDatabase database;
  late CollectionRepository repository;
  late CatalogDao catalog;
  final now = DateTime(2026, 12, 16, 10);

  setUp(() async {
    database = await AppDatabase.open(factory: databaseFactoryFfi, path: inMemoryDatabasePath);
    final db = database.db;
    repository = CollectionRepository(CollectionDao(db), CacheDao(db), clock: () => now);
    catalog = CatalogDao(db);
    await catalog.replaceAll([
      for (var id = 1; id <= 300; id++)
        PokemonSummary(
          id: id,
          name: 'p$id',
          types: [id.isEven ? PokemonType.fire : PokemonType.water],
        ),
    ]);
  });

  tearDown(() => database.close());

  test('stores seen and caught marks, and unseen removes the mark', () async {
    await repository.setStatus(1, CollectionStatus.caught);
    await repository.setStatus(2, CollectionStatus.seen);
    await repository.setStatus(3, CollectionStatus.caught);
    await repository.setStatus(3, CollectionStatus.unseen);

    final collection = await repository.collection();
    expect(collection.statuses, {1: CollectionStatus.caught, 2: CollectionStatus.seen});

    final kanto = collection.regionTally(Region.kanto);
    expect((kanto.total, kanto.seen, kanto.caught, kanto.missing), (151, 2, 1, 150));
    expect(collection.regionTally(Region.johto).seen, 0);
  });

  test('the catalog filters by region and collection status', () async {
    await repository.setStatus(1, CollectionStatus.caught);
    await repository.setStatus(2, CollectionStatus.seen);
    await repository.setStatus(160, CollectionStatus.caught);

    Future<List<int>> ids(PokemonQuery query) async =>
        (await catalog.page(query, limit: 500, offset: 0)).map((p) => p.id).toList();

    const kanto = PokemonQuery(region: Region.kanto);
    expect(await catalog.countMatching(kanto), 151);
    expect(
      await ids(kanto.copyWith(collection: CollectionFilter.caught)),
      [1],
      reason: '160 is caught but from Johto',
    );
    expect(await ids(kanto.copyWith(collection: CollectionFilter.seen)), [2]);
    expect(await catalog.countMatching(kanto.copyWith(collection: CollectionFilter.missing)), 150);
    expect(
      await catalog.countMatching(
        const PokemonQuery(
          type: PokemonType.fire,
          region: Region.johto,
          collection: CollectionFilter.caught,
        ),
      ),
      1,
    );
    expect(
      await catalog.countMatching(const PokemonQuery(region: Region.johto, search: 'p16')),
      10,
      reason: 'p160 to p169; p16 is from Kanto',
    );
  });

  test('alternate forms are found by search but stay out of lists and counts', () async {
    await catalog.replaceAll([
      const PokemonSummary(id: 6, name: 'charizard', types: [PokemonType.fire]),
      const PokemonSummary(id: 7, name: 'squirtle', types: [PokemonType.water]),
      const PokemonSummary(
        id: 10034,
        name: 'charizard-mega-x',
        types: [PokemonType.fire, PokemonType.dragon],
      ),
    ]);
    Future<List<int>> ids(PokemonQuery query) async =>
        (await catalog.page(query, limit: 50, offset: 0)).map((p) => p.id).toList();

    expect(await ids(const PokemonQuery()), [6, 7]);
    expect(await ids(const PokemonQuery(search: 'charizard')), [6, 10034]);
    expect(await ids(const PokemonQuery(search: 'mega')), [10034]);
    expect(await ids(const PokemonQuery(search: 'char', type: PokemonType.dragon)), [10034]);
    expect(await catalog.count(), 2);
    expect((await catalog.all()).map((p) => p.id), [6, 7]);
    expect((await catalog.byIds([10034]))[10034]?.name, 'charizard-mega-x');
  });

  test('a completed hunt is dated and marks the Pokémon as caught', () async {
    final hunt = await repository.startHunt(214);
    await repository.saveHunt(hunt.copyWith(encounters: 348));
    final found = await repository.completeHunt(hunt.copyWith(encounters: 349));

    final stored = (await repository.hunts()).single;
    expect(stored.encounters, 349);
    expect(stored.foundAt, now);
    expect(found.isFound, isTrue);
    expect((await repository.collection()).statusOf(214), CollectionStatus.caught);

    await repository.deleteHunt(hunt.id);
    expect(await repository.hunts(), isEmpty);
  });

  test('quiz progress is saved in metadata', () async {
    final progress = const QuizProgress().guess(20000, 25, answerId: 25);
    await repository.saveQuizProgress(progress);
    expect(await repository.quizProgress(), progress);
  });

  test('items are grouped, localized and keep each evolution once', () {
    final items = PokeApiParsers.items({
      'data': {
        'item': [
          {
            'id': 83,
            'name': 'thunder-stone',
            'item_category_id': 10,
            'names': [
              {
                'name': 'Piedra Trueno',
                'language': {'name': 'es'},
              },
              {
                'name': 'Thunder Stone',
                'language': {'name': 'en'},
              },
            ],
            'flavor_es': [
              {'flavor_text': 'Piedra que hace\nevolucionar.'},
            ],
            'flavor_en': <Object>[],
            'effect': <Object>[],
            'evolutions': [
              for (final _ in [1, 2])
                {
                  'evolved_species_id': 26,
                  'pokemonspecy': {'evolves_from_species_id': 25},
                },
            ],
            'held_evolutions': <Object>[],
            'itemsprites': [
              {
                'sprites': {'default': 'https://example.test/thunder-stone.png'},
              },
            ],
          },
          {
            'id': 1,
            'name': 'master-ball',
            'item_category_id': 34,
            'names': <Object>[],
            'flavor_es': <Object>[],
            'flavor_en': <Object>[],
            'effect': <Object>[],
            'evolutions': <Object>[],
            'held_evolutions': <Object>[],
            'itemsprites': <Object>[],
          },
        ],
      },
    }, 'es');

    final stone = items.single;
    expect(stone.group, ItemGroup.evolution);
    expect(stone.name, 'Piedra Trueno');
    expect(stone.description, 'Piedra que hace evolucionar.');
    expect(stone.evolutions, [(fromId: 25, toId: 26)]);
  });
}
