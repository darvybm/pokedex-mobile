import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/presentation/providers/data_providers.dart';

/// The set of favorite Pokémon ids. Toggling updates the UI immediately and
/// rolls back if the write fails.
class FavoriteIdsNotifier extends AsyncNotifier<Set<int>> {
  @override
  Future<Set<int>> build() => ref.watch(favoritesRepositoryProvider).ids();

  /// Returns `true` if [pokemonId] is a favorite after the toggle.
  Future<bool> toggle(int pokemonId) async {
    final previous = await future;
    final isFavorite = previous.contains(pokemonId);
    final next = isFavorite ? ({...previous}..remove(pokemonId)) : {...previous, pokemonId};
    state = AsyncData(next);

    final repository = ref.read(favoritesRepositoryProvider);
    try {
      if (isFavorite) {
        await repository.remove(pokemonId);
      } else {
        await repository.add(pokemonId);
      }
    } catch (_) {
      if (ref.mounted) state = AsyncData(previous);
      rethrow;
    }
    return !isFavorite;
  }
}

final favoriteIdsProvider = AsyncNotifierProvider<FavoriteIdsNotifier, Set<int>>(
  FavoriteIdsNotifier.new,
);
