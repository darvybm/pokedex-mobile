import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/presentation/formatters.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/presentation/screens/abilities_screen.dart';
import 'package:pokedex/presentation/screens/pokemon_detail_screen.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/pokemon_artwork.dart';
import 'package:pokedex/presentation/widgets/pop.dart';
import 'package:pokedex/presentation/widgets/state_views.dart';

/// Description, base stats, a compact evolution row and a link to abilities.
class InfoTab extends ConsumerWidget {
  const InfoTab({super.key, required this.summary});

  final PokemonSummary summary;

  /// Bars fill completely at this base stat; few Pokémon go higher.
  static const _statScale = 160;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final provider = pokemonProvider(summary.id);

    return ref
        .watch(provider)
        .when(
          loading: () => const LoadingView(),
          error: (error, _) => ErrorView(error: error, onRetry: () => ref.invalidate(provider)),
          data: (pokemon) {
            final species = ref
                .watch(speciesProvider((pokemon.speciesId, context.languageCode)))
                .value;
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
              children: [
                if (species?.description case final description?) ...[
                  Text(
                    description,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      height: 1.5,
                      color: PopColors.body,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                GridView.count(
                  crossAxisCount: 3,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 1.25,
                  children: [
                    for (final stat in pokemon.stats)
                      ValueTile(
                        label: l10n.statName(stat.kind),
                        value: '${stat.baseValue}',
                        progress: stat.baseValue / _statScale,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    l10n.statTotalValue(pokemon.baseStatTotal),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: PopColors.muted,
                    ),
                  ),
                ),
                if (species?.evolutionChainId case final chainId?) ...[
                  const SizedBox(height: 12),
                  SectionTitle(title: l10n.tabEvolution, fontSize: 17),
                  const SizedBox(height: 10),
                  _EvolutionRow(chainId: chainId, currentSpeciesId: pokemon.speciesId),
                ],
                const SizedBox(height: 16),
                _LinkRow(
                  label: l10n.abilitiesAndNatures,
                  onTap: () => AbilitiesScreen.open(context, summary: summary, pokemon: pokemon),
                ),
              ],
            );
          },
        );
  }
}

class _EvolutionRow extends ConsumerWidget {
  const _EvolutionRow({required this.chainId, required this.currentSpeciesId});

  final int chainId;
  final int currentSpeciesId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(evolutionChainProvider(chainId)).value;
    if (result == null) return const SizedBox(height: 96);
    final nodes = result.chain.nodes;
    if (nodes.length < 2) {
      return Text(
        context.l10n.noEvolutions,
        style: const TextStyle(fontWeight: FontWeight.w600, color: PopColors.muted),
      );
    }

    return SizedBox(
      height: 96,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: nodes.length,
        separatorBuilder: (_, index) => nodes[index + 1].depth > nodes[index].depth
            ? const Padding(
                padding: EdgeInsets.only(bottom: 22),
                child: Icon(Icons.arrow_forward_rounded, color: PopColors.muted, size: 20),
              )
            : const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final summary = result.species[nodes[index].speciesId];
          if (summary == null) return const SizedBox.shrink();
          return _EvolutionAvatar(summary: summary, current: summary.id == currentSpeciesId);
        },
      ),
    );
  }
}

class _EvolutionAvatar extends StatelessWidget {
  const _EvolutionAvatar({required this.summary, required this.current});

  final PokemonSummary summary;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final type = summary.types.firstOrNull;
    final name = Formatters.displayName(summary.name);
    return Semantics(
      button: !current,
      selected: current,
      label: name,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: current ? null : () => PokemonDetailScreen.open(context, summary),
        child: SizedBox(
          width: 88,
          child: Column(
            children: [
              Container(
                width: 72,
                height: 72,
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: current ? type?.color : type?.softColor ?? NeutralTones.soft,
                  border: current ? Border.all(color: PopColors.ink, width: 3) : null,
                ),
                child: PokemonArtwork(url: summary.artworkUrl, fallbackType: type),
              ),
              const SizedBox(height: 2),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: current ? FontWeight.w800 : FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: PopColors.surface,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 56,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: PopColors.ink),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
