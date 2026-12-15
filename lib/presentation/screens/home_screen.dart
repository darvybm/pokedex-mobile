import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/presentation/formatters.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/presentation/screens/pokedex_screen.dart';
import 'package:pokedex/presentation/screens/pokemon_detail_screen.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/pokemon_artwork.dart';
import 'package:pokedex/presentation/widgets/state_views.dart';
import 'package:pokedex/presentation/widgets/type_chip.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l10n.homeDailyTitle, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          SizedBox(
            height: 240,
            child: ref
                .watch(dailyPokemonProvider)
                .when(
                  loading: () => LoadingView(message: l10n.catalogSyncing),
                  error: (error, _) =>
                      ErrorView(error: error, onRetry: () => ref.invalidate(catalogProvider)),
                  data: (pokemon) => _DailyPokemonCard(pokemon: pokemon),
                ),
          ),
          const SizedBox(height: 16),
          _NavigationCard(
            icon: Icons.catching_pokemon,
            title: l10n.homePokedexTitle,
            subtitle: l10n.homePokedexSubtitle,
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => const PokedexScreen())),
          ),
          const SizedBox(height: 8),
          _NavigationCard(
            icon: Icons.favorite_outline,
            title: l10n.homeFavoritesTitle,
            subtitle: l10n.homeFavoritesSubtitle,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const PokedexScreen(favoritesOnly: true)),
            ),
          ),
        ],
      ),
    );
  }
}

class _DailyPokemonCard extends StatelessWidget {
  const _DailyPokemonCard({required this.pokemon});

  final PokemonSummary pokemon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = pokemon.types.firstOrNull?.color ?? theme.colorScheme.primary;
    final name = Formatters.displayName(pokemon.name);
    return Card(
      color: accent.withValues(alpha: 0.15),
      child: InkWell(
        onTap: () => PokemonDetailScreen.open(context, pokemon),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(Formatters.pokedexNumber(pokemon.id), style: theme.textTheme.labelLarge),
                    Text(name, style: theme.textTheme.headlineSmall),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 4,
                      children: [for (final type in pokemon.types) TypeChip(type: type)],
                    ),
                  ],
                ),
              ),
              PokemonArtwork(url: pokemon.artworkUrl, size: 160, semanticLabel: name),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavigationCard extends StatelessWidget {
  const _NavigationCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
