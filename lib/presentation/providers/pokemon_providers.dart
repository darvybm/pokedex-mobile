import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/domain/pokemon.dart';
import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/domain/species.dart';
import 'package:pokedex/presentation/providers/data_providers.dart';

/// Completes once the local catalog is ready. Everything that lists Pokémon
/// waits on this first.
final catalogProvider = FutureProvider<void>(
  (ref) => ref.watch(pokemonRepositoryProvider).ensureCatalog(),
);

final dailyPokemonProvider = FutureProvider<PokemonSummary>((ref) async {
  await ref.watch(catalogProvider.future);
  return ref.watch(pokemonRepositoryProvider).dailyPokemon(DateTime.now());
});

final pokemonProvider = FutureProvider.autoDispose.family<Pokemon, int>(
  (ref, id) => ref.watch(pokemonRepositoryProvider).pokemon(id),
);

/// Keyed by species id and language code.
final speciesProvider = FutureProvider.autoDispose.family<PokemonSpecies, (int, String)>(
  (ref, args) => ref.watch(pokemonRepositoryProvider).species(args.$1, args.$2),
);

final evolutionStagesProvider = FutureProvider.autoDispose.family<List<List<PokemonSummary>>, int>((
  ref,
  chainId,
) async {
  await ref.watch(catalogProvider.future);
  return ref.watch(pokemonRepositoryProvider).evolutionStages(chainId);
});

/// Keyed by move name and language code.
final moveProvider = FutureProvider.autoDispose.family<MoveDetails, (String, String)>(
  (ref, args) => ref.watch(pokemonRepositoryProvider).move(args.$1, args.$2),
);
