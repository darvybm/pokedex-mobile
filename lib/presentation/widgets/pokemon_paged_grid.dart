import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/domain/pokemon_query.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/pokemon_list_provider.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/presentation/screens/pokemon_detail_screen.dart';
import 'package:pokedex/presentation/widgets/pokemon_tile.dart';
import 'package:pokedex/presentation/widgets/state_views.dart';

/// Infinite-scrolling grid for a [PokemonQuery], with loading, empty and
/// error states. Loads the next page when the user nears the end.
class PokemonPagedGrid extends ConsumerWidget {
  const PokemonPagedGrid({super.key, required this.query, required this.emptyMessage});

  final PokemonQuery query;
  final String emptyMessage;

  static const _loadMoreThreshold = 600.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = pokemonListProvider(query);
    final catalogLoading = ref.watch(catalogProvider).isLoading;

    return ref
        .watch(provider)
        .when(
          loading: () => LoadingView(message: catalogLoading ? context.l10n.catalogSyncing : null),
          error: (error, _) => ErrorView(
            error: error,
            onRetry: () {
              ref
                ..invalidate(catalogProvider)
                ..invalidate(provider);
            },
          ),
          data: (state) {
            if (state.items.isEmpty) {
              return MessageView(icon: Icons.search_off, message: emptyMessage);
            }
            return NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification.metrics.extentAfter < _loadMoreThreshold) {
                  ref.read(provider.notifier).loadMore();
                }
                return false;
              },
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.all(12),
                    sliver: SliverGrid.builder(
                      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 220,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        childAspectRatio: 0.8,
                      ),
                      itemCount: state.items.length,
                      itemBuilder: (context, index) {
                        final pokemon = state.items[index];
                        return PokemonTile(
                          pokemon: pokemon,
                          onTap: () => PokemonDetailScreen.open(context, pokemon),
                        );
                      },
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: _PageFooter(state: state, query: query),
                  ),
                ],
              ),
            );
          },
        );
  }
}

class _PageFooter extends ConsumerWidget {
  const _PageFooter({required this.state, required this.query});

  final PokemonListState state;
  final PokemonQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (state.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (state.loadMoreError case final error?) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(context.l10n.failureMessage(error), textAlign: TextAlign.center),
            TextButton(
              onPressed: () => ref.read(pokemonListProvider(query).notifier).loadMore(),
              child: Text(context.l10n.retry),
            ),
          ],
        ),
      );
    }
    return const SizedBox(height: 24);
  }
}
