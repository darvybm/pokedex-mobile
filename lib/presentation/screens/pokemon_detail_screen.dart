import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/domain/pokemon.dart';
import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/domain/species.dart';
import 'package:pokedex/presentation/formatters.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/favorites_provider.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/move_details_sheet.dart';
import 'package:pokedex/presentation/widgets/pokemon_artwork.dart';
import 'package:pokedex/presentation/widgets/state_views.dart';
import 'package:pokedex/presentation/widgets/type_chip.dart';

/// Detail page. Renders the header from the [PokemonSummary] it was opened
/// with, so it appears instantly while the full data loads.
class PokemonDetailScreen extends ConsumerWidget {
  const PokemonDetailScreen({super.key, required this.summary});

  final PokemonSummary summary;

  static Future<void> open(BuildContext context, PokemonSummary summary) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => PokemonDetailScreen(summary: summary)));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(Formatters.displayName(summary.name)),
          actions: [_FavoriteButton(summary: summary)],
        ),
        body: Column(
          children: [
            _Header(summary: summary),
            TabBar(
              tabs: [
                Tab(text: l10n.tabAbout),
                Tab(text: l10n.tabMoves),
                Tab(text: l10n.tabEvolution),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _AboutTab(pokemonId: summary.id),
                  _MovesTab(pokemonId: summary.id),
                  _EvolutionTab(pokemonId: summary.id),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoriteButton extends ConsumerWidget {
  const _FavoriteButton({required this.summary});

  final PokemonSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final isFavorite = ref.watch(favoriteIdsProvider).value?.contains(summary.id) ?? false;
    return IconButton(
      tooltip: isFavorite ? l10n.favoriteRemove : l10n.favoriteAdd,
      isSelected: isFavorite,
      icon: const Icon(Icons.favorite_outline),
      selectedIcon: const Icon(Icons.favorite),
      onPressed: () async {
        final messenger = ScaffoldMessenger.of(context);
        final name = Formatters.displayName(summary.name);
        try {
          final added = await ref.read(favoriteIdsProvider.notifier).toggle(summary.id);
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(added ? l10n.favoriteAdded(name) : l10n.favoriteRemoved(name)),
              ),
            );
        } catch (error) {
          messenger.showSnackBar(SnackBar(content: Text(l10n.failureMessage(error))));
        }
      },
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.summary});

  final PokemonSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final accent = summary.types.firstOrNull?.color ?? theme.colorScheme.primary;
    return Container(
      width: double.infinity,
      color: accent.withValues(alpha: 0.15),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          PokemonArtwork(
            url: summary.artworkUrl,
            size: 140,
            semanticLabel: Formatters.displayName(summary.name),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(Formatters.pokedexNumber(summary.id), style: theme.textTheme.labelLarge),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [for (final type in summary.types) TypeChip(type: type)],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// About
// -----------------------------------------------------------------------------

class _AboutTab extends ConsumerWidget {
  const _AboutTab({required this.pokemonId});

  final int pokemonId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(pokemonProvider(pokemonId))
        .when(
          loading: () => const LoadingView(),
          error: (error, _) =>
              ErrorView(error: error, onRetry: () => ref.invalidate(pokemonProvider(pokemonId))),
          data: (pokemon) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _SpeciesSummary(pokemon: pokemon),
              _MeasurementsRow(pokemon: pokemon),
              const SizedBox(height: 24),
              _AbilitiesSection(abilities: pokemon.abilities),
              const SizedBox(height: 24),
              _StatsSection(pokemon: pokemon),
              const SizedBox(height: 24),
              _SpritesSection(pokemon: pokemon),
            ],
          ),
        );
  }
}

class _SpeciesSummary extends ConsumerWidget {
  const _SpeciesSummary({required this.pokemon});

  final Pokemon pokemon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final species = ref.watch(speciesProvider((pokemon.speciesId, context.languageCode))).value;
    if (species == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (species.genus case final genus?) Text(genus, style: theme.textTheme.titleMedium),
          if (species.isLegendary || species.isMythical)
            Text(
              species.isMythical ? l10n.mythical : l10n.legendary,
              style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary),
            ),
          if (species.description case final description?) ...[
            const SizedBox(height: 8),
            Text(description, style: theme.textTheme.bodyLarge),
          ],
        ],
      ),
    );
  }
}

class _MeasurementsRow extends StatelessWidget {
  const _MeasurementsRow({required this.pokemon});

  final Pokemon pokemon;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: _LabeledValue(
            label: l10n.height,
            value: '${pokemon.heightMetres.toStringAsFixed(1)} m',
          ),
        ),
        Expanded(
          child: _LabeledValue(
            label: l10n.weight,
            value: '${pokemon.weightKilograms.toStringAsFixed(1)} kg',
          ),
        ),
      ],
    );
  }
}

class _LabeledValue extends StatelessWidget {
  const _LabeledValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.outline)),
        Text(value, style: theme.textTheme.titleMedium),
      ],
    );
  }
}

class _AbilitiesSection extends StatelessWidget {
  const _AbilitiesSection({required this.abilities});

  final List<PokemonAbility> abilities;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.abilities, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final ability in abilities)
              Chip(
                label: Text(
                  ability.isHidden
                      ? '${Formatters.displayName(ability.name)} · ${l10n.hiddenAbility}'
                      : Formatters.displayName(ability.name),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _StatsSection extends StatelessWidget {
  const _StatsSection({required this.pokemon});

  final Pokemon pokemon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final accent = pokemon.types.firstOrNull?.color ?? theme.colorScheme.primary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.baseStats, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        for (final stat in pokemon.stats)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                SizedBox(width: 88, child: Text(l10n.statName(stat.kind))),
                SizedBox(width: 36, child: Text('${stat.baseValue}', textAlign: TextAlign.end)),
                const SizedBox(width: 12),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: stat.baseValue / PokemonStat.maxBaseValue,
                      minHeight: 8,
                      color: accent,
                      backgroundColor: accent.withValues(alpha: 0.15),
                    ),
                  ),
                ),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            children: [
              SizedBox(width: 88, child: Text(l10n.statTotal, style: theme.textTheme.titleSmall)),
              SizedBox(
                width: 36,
                child: Text(
                  '${pokemon.baseStatTotal}',
                  textAlign: TextAlign.end,
                  style: theme.textTheme.titleSmall,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SpritesSection extends StatelessWidget {
  const _SpritesSection({required this.pokemon});

  final Pokemon pokemon;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.l10n.sprites, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        SizedBox(
          height: 112,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: pokemon.artworkUrls.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) => Card(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: PokemonArtwork(url: pokemon.artworkUrls[index], size: 96),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Moves
// -----------------------------------------------------------------------------

class _MovesTab extends ConsumerStatefulWidget {
  const _MovesTab({required this.pokemonId});

  final int pokemonId;

  @override
  ConsumerState<_MovesTab> createState() => _MovesTabState();
}

class _MovesTabState extends ConsumerState<_MovesTab> {
  static const _pageSize = 25;
  int _visible = _pageSize;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final provider = pokemonProvider(widget.pokemonId);
    return ref
        .watch(provider)
        .when(
          loading: () => const LoadingView(),
          error: (error, _) => ErrorView(error: error, onRetry: () => ref.invalidate(provider)),
          data: (pokemon) {
            if (pokemon.moves.isEmpty) {
              return MessageView(icon: Icons.bolt_outlined, message: l10n.noMoves);
            }
            final shown = pokemon.moves.take(_visible).toList();
            final hasMore = shown.length < pokemon.moves.length;
            return ListView.builder(
              itemCount: shown.length + (hasMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == shown.length) {
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Center(
                      child: TextButton(
                        onPressed: () => setState(() => _visible += _pageSize),
                        child: Text(l10n.showMore),
                      ),
                    ),
                  );
                }
                final move = shown[index];
                return ListTile(
                  title: Text(Formatters.displayName(move.name)),
                  trailing: Text(l10n.learnMethod(move)),
                  onTap: () => MoveDetailsSheet.show(context, move.name),
                );
              },
            );
          },
        );
  }
}

// -----------------------------------------------------------------------------
// Evolution
// -----------------------------------------------------------------------------

class _EvolutionTab extends ConsumerWidget {
  const _EvolutionTab({required this.pokemonId});

  final int pokemonId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pokemon = ref.watch(pokemonProvider(pokemonId));
    final species = pokemon.whenData(
      (p) => ref.watch(speciesProvider((p.speciesId, context.languageCode))),
    );

    void retry() {
      ref.invalidate(pokemonProvider(pokemonId));
      if (pokemon.value case final p?) {
        ref.invalidate(speciesProvider((p.speciesId, context.languageCode)));
      }
    }

    return switch (species) {
      AsyncData(value: AsyncData(value: final PokemonSpecies s)) => _EvolutionStages(
        chainId: s.evolutionChainId,
        currentId: pokemonId,
      ),
      AsyncError(:final error) ||
      AsyncData(value: AsyncError(:final error)) => ErrorView(error: error, onRetry: retry),
      _ => const LoadingView(),
    };
  }
}

class _EvolutionStages extends ConsumerWidget {
  const _EvolutionStages({required this.chainId, required this.currentId});

  final int? chainId;
  final int currentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final id = chainId;
    if (id == null) return MessageView(icon: Icons.auto_awesome, message: l10n.noEvolutions);

    return ref
        .watch(evolutionStagesProvider(id))
        .when(
          loading: () => const LoadingView(),
          error: (error, _) =>
              ErrorView(error: error, onRetry: () => ref.invalidate(evolutionStagesProvider(id))),
          data: (stages) {
            if (stages.length < 2) {
              return MessageView(icon: Icons.auto_awesome, message: l10n.noEvolutions);
            }
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final (index, stage) in stages.indexed) ...[
                  if (index > 0)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 4),
                      child: Icon(Icons.arrow_downward),
                    ),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final member in stage)
                        _EvolutionMember(summary: member, isCurrent: member.id == currentId),
                    ],
                  ),
                ],
              ],
            );
          },
        );
  }
}

class _EvolutionMember extends StatelessWidget {
  const _EvolutionMember({required this.summary, required this.isCurrent});

  final PokemonSummary summary;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = Formatters.displayName(summary.name);
    return SizedBox(
      width: 120,
      child: Card(
        shape: isCurrent
            ? RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: theme.colorScheme.primary, width: 2),
              )
            : null,
        child: InkWell(
          onTap: isCurrent ? null : () => PokemonDetailScreen.open(context, summary),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                PokemonArtwork(url: summary.artworkUrl, size: 80, semanticLabel: name),
                Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(Formatters.pokedexNumber(summary.id), style: theme.textTheme.labelSmall),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
