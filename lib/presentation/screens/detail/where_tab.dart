import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/domain/encounters.dart';
import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/presentation/formatters.dart';
import 'package:pokedex/presentation/game_names.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/presentation/screens/pokemon_detail_screen.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/pokemon_artwork.dart';
import 'package:pokedex/presentation/widgets/pop.dart';
import 'package:pokedex/presentation/widgets/state_views.dart';

/// Where to find the Pokémon in each game, best option first.
class WhereTab extends ConsumerWidget {
  const WhereTab({super.key, required this.summary});

  final PokemonSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final provider = encountersProvider(summary.id);
    final language = context.languageCode;
    final mainType = summary.types.firstOrNull;

    return ref
        .watch(provider)
        .when(
          loading: () => const LoadingView(),
          error: (error, _) => ErrorView(error: error, onRetry: () => ref.invalidate(provider)),
          data: (groups) {
            if (groups.isEmpty) {
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                children: [_NoEncounters(summary: summary)],
              );
            }
            final best = groups.bestWildArea;
            String versions(List<String> slugs) =>
                l10n.joinList([for (final slug in slugs) GameNames.version(slug, language)]);

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
              children: [
                _IntroNote(text: l10n.whereIntro),
                const SizedBox(height: 12),
                if (best != null) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: mainType?.softColor ?? PopColors.surface,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: mainType?.color ?? NeutralTones.color,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.star_rounded, color: PopColors.ink),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: '${l10n.whereBestLabel} ',
                                  style: const TextStyle(fontWeight: FontWeight.w800),
                                ),
                                TextSpan(
                                  text: l10n.whereBest(
                                    GameNames.area(best.area.areaSlug),
                                    GameNames.version(best.versions.first, language),
                                    best.area.chance,
                                  ),
                                ),
                              ],
                            ),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                for (final (generation, inGeneration) in _byGeneration(groups)) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 6, 4, 8),
                    child: Semantics(
                      header: true,
                      child: Text(
                        generation == null
                            ? l10n.whereOtherGames
                            : l10n.generationLabel(LocalizedLabels.romanNumeral(generation)),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: PopColors.muted,
                        ),
                      ),
                    ),
                  ),
                  for (final group in inGeneration) ...[
                    _GroupCard(
                      title: versions(group.versions),
                      areas: group.areas,
                      best: best?.area,
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
                _EvolvesFromNote(summary: summary),
                Text(
                  l10n.wherePlacesNote,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: PopColors.muted,
                  ),
                ),
              ],
            );
          },
        );
  }
}

/// Groups in generation order, oldest first. A group goes under the
/// generation of its first game.
List<(int?, List<EncounterGroup>)> _byGeneration(List<EncounterGroup> groups) {
  final byGeneration = <int?, List<EncounterGroup>>{};
  for (final group in groups) {
    (byGeneration[GameNames.generation(group.versions.first)] ??= []).add(group);
  }
  final keys = byGeneration.keys.toList()..sort((a, b) => (a ?? 99).compareTo(b ?? 99));
  return [for (final key in keys) (key, byGeneration[key]!)];
}

class _IntroNote extends StatelessWidget {
  const _IntroNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 1),
          child: Icon(Icons.info_outline_rounded, size: 18, color: PopColors.muted),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              height: 1.4,
              color: PopColors.subtle,
            ),
          ),
        ),
      ],
    );
  }
}

/// The species this one evolves from, when it has one.
PokemonSummary? _parentOf(WidgetRef ref, BuildContext context, PokemonSummary summary) {
  final pokemon = ref.watch(pokemonProvider(summary.id)).value;
  if (pokemon == null) return null;
  final species = ref.watch(speciesProvider((pokemon.speciesId, context.languageCode))).value;
  final chainId = species?.evolutionChainId;
  if (chainId == null) return null;
  final result = ref.watch(evolutionChainProvider(chainId)).value;
  final parent = result?.chain.parentOf(pokemon.speciesId);
  return parent == null ? null : result!.species[parent.speciesId];
}

/// Empty state that says how the Pokémon is obtained instead.
class _NoEncounters extends ConsumerWidget {
  const _NoEncounters({required this.summary});

  final PokemonSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final parent = _parentOf(ref, context, summary);
    final pokemon = ref.watch(pokemonProvider(summary.id)).value;
    final species = pokemon == null
        ? null
        : ref.watch(speciesProvider((pokemon.speciesId, context.languageCode))).value;
    final special = (species?.isLegendary ?? false) || (species?.isMythical ?? false);
    final message = parent != null
        ? l10n.whereNoneEvolves(Formatters.displayName(parent.name))
        : special
        ? l10n.whereNoneSpecial
        : l10n.whereNoneOther;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: PopColors.surface, borderRadius: BorderRadius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.whereNoneTitle,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              height: 1.4,
              color: PopColors.subtle,
            ),
          ),
          if (parent != null) ...[const SizedBox(height: 14), _ParentButton(parent: parent)],
        ],
      ),
    );
  }
}

class _EvolvesFromNote extends ConsumerWidget {
  const _EvolvesFromNote({required this.summary});

  final PokemonSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final parent = _parentOf(ref, context, summary);
    if (parent == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: PopColors.surface,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.whereAlsoEvolves(Formatters.displayName(parent.name)),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, height: 1.35),
            ),
            const SizedBox(height: 10),
            _ParentButton(parent: parent),
          ],
        ),
      ),
    );
  }
}

class _ParentButton extends StatelessWidget {
  const _ParentButton({required this.parent});

  final PokemonSummary parent;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: PopColors.white,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: () => PokemonDetailScreen.open(context, parent),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 6, 14, 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PokemonArtwork(
                url: parent.artworkUrl,
                size: 36,
                fallbackType: parent.types.firstOrNull,
              ),
              const SizedBox(width: 8),
              Text(
                Formatters.displayName(parent.name),
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right_rounded, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({required this.title, required this.areas, required this.best});

  final String title;
  final List<EncounterArea> areas;
  final EncounterArea? best;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: PopColors.surface, borderRadius: BorderRadius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
          ),
          for (final area in areas) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        GameNames.area(area.areaSlug),
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                      ),
                      Text(
                        area.minLevel == area.maxLevel
                            ? l10n.levelValue(area.minLevel)
                            : l10n.levelRange(area.minLevel, area.maxLevel),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: PopColors.subtle,
                        ),
                      ),
                    ],
                  ),
                ),
                ToneTag(
                  text: area.isGift ? l10n.whereGift : l10n.percent(area.chance),
                  tone: area.isGift || area == best ? Tone.good : Tone.none,
                  minWidth: 46,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
