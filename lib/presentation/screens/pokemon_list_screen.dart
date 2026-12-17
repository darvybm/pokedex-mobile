import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/presentation/screens/pokemon_detail_screen.dart';
import 'package:pokedex/presentation/widgets/pokemon_card.dart';
import 'package:pokedex/presentation/widgets/pop.dart';
import 'package:pokedex/presentation/widgets/state_views.dart';

/// A fixed set of Pokémon, e.g. everyone who learns a move. Cards are built
/// as they scroll into view, and the catalog lookup is local, so large
/// lists stay cheap.
class PokemonListScreen extends ConsumerWidget {
  const PokemonListScreen({
    super.key,
    required this.title,
    this.subtitle,
    required this.ids,
    this.onPick,
  });

  final String title;
  final String? subtitle;
  final List<int> ids;

  /// What tapping a Pokémon does; opens its Pokédex entry by default.
  final void Function(BuildContext context, PokemonSummary pokemon)? onPick;

  static Future<void> open(
    BuildContext context, {
    required String title,
    String? subtitle,
    required List<int> ids,
    void Function(BuildContext context, PokemonSummary pokemon)? onPick,
  }) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => PokemonListScreen(title: title, subtitle: subtitle, ids: ids, onPick: onPick),
    ),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = pokemonSummariesProvider(PokemonIds(ids));
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
              child: ScreenHeader(title: title, subtitle: subtitle),
            ),
            Expanded(
              child: ref
                  .watch(provider)
                  .when(
                    loading: () => const LoadingView(),
                    error: (error, _) =>
                        ErrorView(error: error, onRetry: () => ref.invalidate(provider)),
                    data: (pokemon) => GridView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 240,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        mainAxisExtent: PokemonCard.height,
                      ),
                      itemCount: pokemon.length,
                      itemBuilder: (context, index) => PokemonCard(
                        pokemon: pokemon[index],
                        onTap: () => (onPick ?? PokemonDetailScreen.open)(context, pokemon[index]),
                      ),
                    ),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
