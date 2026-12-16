import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import 'package:pokedex/data/local/app_database.dart';
import 'package:pokedex/data/local/cache_dao.dart';
import 'package:pokedex/data/local/catalog_dao.dart';
import 'package:pokedex/data/local/collection_dao.dart';
import 'package:pokedex/data/local/favorites_dao.dart';
import 'package:pokedex/data/local/teams_dao.dart';
import 'package:pokedex/data/remote/poke_api_client.dart';
import 'package:pokedex/data/repositories/collection_repository.dart';
import 'package:pokedex/data/repositories/favorites_repository.dart';
import 'package:pokedex/data/repositories/pokemon_repository.dart';
import 'package:pokedex/data/repositories/teams_repository.dart';

/// Opened in `main()` before the app starts and injected with an override.
final appDatabaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('appDatabaseProvider must be overridden'),
);

final httpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

final pokeApiClientProvider = Provider<PokeApiClient>(
  (ref) => PokeApiClient(ref.watch(httpClientProvider)),
);

final pokemonRepositoryProvider = Provider<PokemonRepository>((ref) {
  final db = ref.watch(appDatabaseProvider).db;
  return PokemonRepository(
    api: ref.watch(pokeApiClientProvider),
    catalog: CatalogDao(db),
    cache: CacheDao(db),
  );
});

final favoritesRepositoryProvider = Provider<FavoritesRepository>(
  (ref) => FavoritesRepository(FavoritesDao(ref.watch(appDatabaseProvider).db)),
);

final teamsRepositoryProvider = Provider<TeamsRepository>(
  (ref) => TeamsRepository(TeamsDao(ref.watch(appDatabaseProvider).db)),
);

final collectionRepositoryProvider = Provider<CollectionRepository>((ref) {
  final db = ref.watch(appDatabaseProvider).db;
  return CollectionRepository(CollectionDao(db), CacheDao(db));
});
