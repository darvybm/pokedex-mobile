import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/domain/encounters.dart';
import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/presentation/game_names.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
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
                children: [NoticeCard(message: l10n.whereNone)],
              );
            }
            final best = groups.bestWildArea;
            String versions(List<String> slugs) =>
                l10n.joinList([for (final slug in slugs) GameNames.version(slug, language)]);

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
              children: [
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
                for (final group in groups) ...[
                  _GroupCard(title: versions(group.versions), areas: group.areas, best: best?.area),
                  const SizedBox(height: 10),
                ],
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
