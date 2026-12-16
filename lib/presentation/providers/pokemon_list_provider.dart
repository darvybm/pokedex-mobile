import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/domain/collection.dart';
import 'package:pokedex/domain/pokemon_query.dart';
import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/presentation/providers/collection_providers.dart';
import 'package:pokedex/presentation/providers/data_providers.dart';
import 'package:pokedex/presentation/providers/favorites_provider.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';

@immutable
class PokemonListState {
  const PokemonListState({
    required this.items,
    required this.hasMore,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  final List<PokemonSummary> items;
  final bool hasMore;
  final bool isLoadingMore;

  /// Set when fetching the next page failed; the loaded items stay visible.
  final Object? loadMoreError;

  PokemonListState copyWith({
    List<PokemonSummary>? items,
    bool? hasMore,
    bool? isLoadingMore,
    Object? Function()? loadMoreError,
  }) => PokemonListState(
    items: items ?? this.items,
    hasMore: hasMore ?? this.hasMore,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    loadMoreError: loadMoreError != null ? loadMoreError() : this.loadMoreError,
  );
}

/// A paginated catalog listing for one [PokemonQuery].
class PokemonListNotifier extends AsyncNotifier<PokemonListState> {
  PokemonListNotifier(this.query);

  static const pageSize = 30;

  final PokemonQuery query;

  @override
  Future<PokemonListState> build() async {
    await ref.watch(catalogProvider.future);
    // The favorites list must reload when a favorite is added or removed.
    if (query.favoritesOnly) await ref.watch(favoriteIdsProvider.future);
    // Same for a collection filter when the user marks a Pokémon.
    if (query.collection != CollectionFilter.all) await ref.watch(collectionProvider.future);

    final items = await ref
        .watch(pokemonRepositoryProvider)
        .page(query, limit: pageSize, offset: 0);
    return PokemonListState(items: items, hasMore: items.length == pageSize);
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.isLoadingMore) return;

    state = AsyncData(current.copyWith(isLoadingMore: true, loadMoreError: () => null));
    try {
      final next = await ref
          .read(pokemonRepositoryProvider)
          .page(query, limit: pageSize, offset: current.items.length);
      if (!ref.mounted) return;
      state = AsyncData(
        current.copyWith(
          items: [...current.items, ...next],
          hasMore: next.length == pageSize,
          isLoadingMore: false,
        ),
      );
    } catch (error) {
      if (!ref.mounted) return;
      state = AsyncData(current.copyWith(isLoadingMore: false, loadMoreError: () => error));
    }
  }
}

final pokemonListProvider = AsyncNotifierProvider.autoDispose
    .family<PokemonListNotifier, PokemonListState, PokemonQuery>(PokemonListNotifier.new);

/// How many catalog entries match a query, for the filter screen button.
final pokemonCountProvider = FutureProvider.autoDispose.family<int, PokemonQuery>((
  ref,
  query,
) async {
  await ref.watch(catalogProvider.future);
  if (query.collection != CollectionFilter.all) await ref.watch(collectionProvider.future);
  return ref.watch(pokemonRepositoryProvider).countMatching(query);
});

/// The first matches for a search typed on the home screen.
final searchSuggestionsProvider = FutureProvider.autoDispose.family<List<PokemonSummary>, String>((
  ref,
  search,
) async {
  await ref.watch(catalogProvider.future);
  return ref
      .watch(pokemonRepositoryProvider)
      .page(PokemonQuery(search: search), limit: 5, offset: 0);
});
