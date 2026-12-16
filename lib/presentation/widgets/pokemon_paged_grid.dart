import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex/domain/pokemon_query.dart';
import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/pokemon_list_provider.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/presentation/screens/pokemon_detail_screen.dart';
import 'package:pokedex/presentation/widgets/pokeball_loader.dart';
import 'package:pokedex/presentation/widgets/pokemon_card.dart';
import 'package:pokedex/presentation/widgets/pop.dart';
import 'package:pokedex/presentation/widgets/state_views.dart';

/// Infinite-scrolling two-column grid for a [PokemonQuery], with loading,
/// empty and error states. Loads the next page when the user nears the end.
class PokemonPagedGrid extends ConsumerWidget {
  const PokemonPagedGrid({
    super.key,
    required this.query,
    required this.emptyMessage,
    this.emptyActionLabel,
    this.onEmptyAction,
    this.onSelected,
    this.cardBuilder,
    this.bottomPadding = 32,
  });

  final PokemonQuery query;
  final String emptyMessage;
  final String? emptyActionLabel;
  final VoidCallback? onEmptyAction;

  /// Called on tap instead of opening the detail screen.
  final ValueChanged<PokemonSummary>? onSelected;

  /// Replaces the default [PokemonCard].
  final Widget Function(BuildContext context, PokemonSummary pokemon)? cardBuilder;
  final double bottomPadding;

  static const _loadMoreThreshold = 600.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = pokemonListProvider(query);
    final catalogLoading = ref.watch(catalogProvider).isLoading;

    return ref
        .watch(provider)
        .when(
          skipLoadingOnReload: true,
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
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                children: [
                  NoticeCard(
                    message: emptyMessage,
                    actionLabel: emptyActionLabel,
                    onAction: onEmptyAction,
                  ),
                ],
              );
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
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                    sliver: SliverGrid.builder(
                      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 240,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        mainAxisExtent: PokemonCard.height,
                      ),
                      itemCount: state.items.length,
                      itemBuilder: (context, index) {
                        final pokemon = state.items[index];
                        if (cardBuilder != null) return cardBuilder!(context, pokemon);
                        return PokemonCard(
                          pokemon: pokemon,
                          onTap: () => onSelected != null
                              ? onSelected!(pokemon)
                              : PokemonDetailScreen.open(context, pokemon),
                        );
                      },
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: _PageFooter(state: state, query: query, bottomPadding: bottomPadding),
                  ),
                ],
              ),
            );
          },
        );
  }
}

class _PageFooter extends ConsumerWidget {
  const _PageFooter({required this.state, required this.query, required this.bottomPadding});

  final PokemonListState state;
  final PokemonQuery query;
  final double bottomPadding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (state.isLoadingMore) {
      return Padding(
        padding: EdgeInsets.fromLTRB(24, 24, 24, bottomPadding),
        child: const Center(child: PokeballLoader(size: 36)),
      );
    }
    if (state.loadMoreError case final error?) {
      return Padding(
        padding: EdgeInsets.fromLTRB(20, 16, 20, bottomPadding),
        child: NoticeCard(
          message: context.l10n.failureMessage(error),
          actionLabel: context.l10n.retry,
          onAction: () => ref.read(pokemonListProvider(query).notifier).loadMore(),
        ),
      );
    }
    return SizedBox(height: bottomPadding);
  }
}
