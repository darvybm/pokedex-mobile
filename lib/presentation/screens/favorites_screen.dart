import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/domain/pokemon_query.dart';
import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/domain/pokemon_type.dart';
import 'package:pokedex/presentation/formatters.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/favorites_provider.dart';
import 'package:pokedex/presentation/screens/pokemon_detail_screen.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/pokemon_card.dart';
import 'package:pokedex/presentation/widgets/pokemon_paged_grid.dart';
import 'package:pokedex/presentation/widgets/pop.dart';

/// Saved Pokémon, newest first, with a type filter and undo after removing.
class FavoritesScreen extends ConsumerStatefulWidget {
  const FavoritesScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const FavoritesScreen()));

  @override
  ConsumerState<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends ConsumerState<FavoritesScreen> {
  PokemonType? _type;

  Future<void> _remove(PokemonSummary pokemon) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    await ref.read(favoriteIdsProvider.notifier).toggle(pokemon.id);
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.favoriteRemoved(Formatters.displayName(pokemon.name))),
        // With an action a SnackBar stays until dismissed unless told otherwise.
        persist: false,
        action: SnackBarAction(
          label: l10n.undo,
          textColor: PopColors.white,
          onPressed: () => ref.read(favoriteIdsProvider.notifier).toggle(pokemon.id),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final count = ref.watch(favoriteIdsProvider).value?.length ?? 0;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
              child: ScreenHeader(title: l10n.favoritesTitle, subtitle: l10n.favoritesSaved(count)),
            ),
            TypeFilterBar(selected: _type, onChanged: (type) => setState(() => _type = type)),
            const SizedBox(height: 14),
            Expanded(
              child: PokemonPagedGrid(
                query: PokemonQuery(type: _type, favoritesOnly: true),
                emptyMessage: _type == null ? l10n.emptyFavorites : l10n.emptyFavoritesOfType,
                emptyActionLabel: _type == null ? null : l10n.showAll,
                onEmptyAction: () => setState(() => _type = null),
                bottomPadding: 96,
                cardBuilder: (context, pokemon) => PokemonCard(
                  pokemon: pokemon,
                  iconTypes: true,
                  onTap: () => PokemonDetailScreen.open(context, pokemon),
                  action: RoundButton(
                    icon: Icons.favorite_rounded,
                    tooltip: l10n.favoriteRemoveNamed(Formatters.displayName(pokemon.name)),
                    background: PopColors.white,
                    foreground: PopColors.coralDark,
                    size: 34,
                    onPressed: () => _remove(pokemon),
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
