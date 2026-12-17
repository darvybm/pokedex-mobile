import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/domain/encounters.dart';
import 'package:pokedex/domain/evolution.dart';
import 'package:pokedex/domain/pokemon.dart';
import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/domain/species.dart';
import 'package:pokedex/presentation/providers/data_providers.dart';

/// Completes once the local catalog is ready. Everything that lists Pokémon
/// waits on this first.
final catalogProvider = FutureProvider<void>(
  (ref) => ref.watch(pokemonRepositoryProvider).ensureCatalog(),
);

/// Number of entries in the National Pokédex catalog.
final catalogCountProvider = FutureProvider<int>((ref) async {
  await ref.watch(catalogProvider.future);
  return ref.watch(pokemonRepositoryProvider).catalogCount();
});

final dailyPokemonProvider = FutureProvider<PokemonSummary>((ref) async {
  await ref.watch(catalogProvider.future);
  return ref.watch(pokemonRepositoryProvider).dailyPokemon(DateTime.now());
});

/// The gallery's artwork of the day, picked apart from the home screen's.
final galleryFeaturedProvider = FutureProvider<PokemonSummary>((ref) async {
  await ref.watch(catalogProvider.future);
  return ref.watch(pokemonRepositoryProvider).dailyPokemon(DateTime.now(), salt: 1);
});

final pokemonProvider = FutureProvider.autoDispose.family<Pokemon, int>(
  (ref, id) => ref.watch(pokemonRepositoryProvider).pokemon(id),
);

/// A value-equal list of Pokédex numbers, usable as a provider key.
@immutable
class PokemonIds {
  const PokemonIds(this.ids);

  final List<int> ids;

  @override
  bool operator ==(Object other) => other is PokemonIds && listEquals(other.ids, ids);

  @override
  int get hashCode => Object.hashAll(ids);
}

/// Catalog entries for a list of ids, in the same order.
final pokemonSummariesProvider = FutureProvider.autoDispose
    .family<List<PokemonSummary>, PokemonIds>((ref, key) async {
      await ref.watch(catalogProvider.future);
      return ref.watch(pokemonRepositoryProvider).summaries(key.ids);
    });

/// Keyed by species id and language code.
final speciesProvider = FutureProvider.autoDispose.family<PokemonSpecies, (int, String)>(
  (ref, args) => ref.watch(pokemonRepositoryProvider).species(args.$1, args.$2),
);

final evolutionChainProvider = FutureProvider.autoDispose
    .family<({EvolutionChain chain, Map<int, PokemonSummary> species}), int>((ref, chainId) async {
      await ref.watch(catalogProvider.future);
      return ref.watch(pokemonRepositoryProvider).evolutionChain(chainId);
    });

/// Keyed by move name and language code.
final moveProvider = FutureProvider.autoDispose.family<MoveDetails, (String, String)>(
  (ref, args) => ref.watch(pokemonRepositoryProvider).move(args.$1, args.$2),
);

/// Keyed by ability name and language code.
final abilityProvider = FutureProvider.autoDispose.family<AbilityDetails, (String, String)>(
  (ref, args) => ref.watch(pokemonRepositoryProvider).ability(args.$1, args.$2),
);

final encountersProvider = FutureProvider.autoDispose.family<List<EncounterGroup>, int>(
  (ref, pokemonId) => ref.watch(pokemonRepositoryProvider).encounters(pokemonId),
);

/// Keyed by item slug and language code.
final itemNameProvider = FutureProvider.autoDispose.family<String?, (String, String)>(
  (ref, args) => ref.watch(pokemonRepositoryProvider).itemName(args.$1, args.$2),
);
