import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/domain/collection.dart';
import 'package:pokedex/domain/region.dart';
import 'package:pokedex/domain/sprites.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/collection_providers.dart';
import 'package:pokedex/presentation/providers/navigation_providers.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/presentation/screens/pokemon_list_screen.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/pokemon_artwork.dart';
import 'package:pokedex/presentation/widgets/pop.dart';

/// The nine regions as posters: headline legendary, starters, the user's
/// collection progress and shortcuts to the region's Pokémon and collection.
class RegionsScreen extends ConsumerWidget {
  const RegionsScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const RegionsScreen()));

  static const _colors = {
    Region.kanto: PopColors.coral,
    Region.johto: Color(0xFFF7D02C),
    Region.hoenn: Color(0xFF9BDB7A),
    Region.sinnoh: Color(0xFF9DBBFF),
    Region.unova: Color(0xFFDAD7E3),
    Region.kalos: Color(0xFFFFB3C7),
    Region.alola: Color(0xFFFFC29A),
    Region.galar: Color(0xFFE9E2FF),
    Region.paldea: Color(0xFFC3D24E),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final total = ref.watch(catalogCountProvider).value;
    final collection = ref.watch(collectionProvider).value;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          itemCount: Region.values.length + 1,
          separatorBuilder: (_, i) => SizedBox(height: i == 0 ? 16 : 12),
          itemBuilder: (context, i) {
            if (i == 0) {
              return ScreenHeader(
                title: l10n.regionsTitle,
                subtitle: total == null
                    ? null
                    : l10n.regionsSubtitle('${Region.values.length}', context.formatInteger(total)),
              );
            }
            final region = Region.values[i - 1];
            return _RegionPoster(
              region: region,
              color: _colors[region]!,
              tally: collection?.regionTally(region),
            );
          },
        ),
      ),
    );
  }
}

void _openRegion(BuildContext context, Region region) {
  final l10n = context.l10n;
  PokemonListScreen.open(
    context,
    title: l10n.regionName(region),
    subtitle: '${l10n.generationName(region)} · ${l10n.pokemonCount('${region.size}')}',
    ids: [for (var id = region.firstId; id <= region.lastId; id++) id],
  );
}

class _RegionPoster extends ConsumerWidget {
  const _RegionPoster({required this.region, required this.color, required this.tally});

  final Region region;
  final Color color;
  final CollectionTally? tally;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final name = l10n.regionName(region);
    final size = context.formatInteger(region.size);
    final caught = tally?.caught ?? 0;

    return Material(
      color: color,
      borderRadius: BorderRadius.circular(30),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openRegion(context, region),
        child: Stack(
          children: [
            // Generation numeral as a watermark behind the legendary.
            Positioned(
              right: 14,
              top: -22,
              child: ExcludeSemantics(
                child: Text(
                  LocalizedLabels.romanNumeral(region.generation),
                  style: TextStyle(
                    fontSize: 128,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -4,
                    height: 1,
                    color: PopColors.white.withValues(alpha: 0.4),
                  ),
                ),
              ),
            ),
            Positioned(
              right: -18,
              top: 18,
              child: PokemonArtwork(
                url: Sprites.officialArtwork(region.legendaries.first),
                size: 170,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${l10n.generationName(region)} · ${l10n.pokemonCount(size)}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: PopColors.body,
                    ),
                  ),
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      for (final id in region.starters)
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: PopColors.white.withValues(alpha: 0.6),
                              shape: BoxShape.circle,
                            ),
                            child: PokemonArtwork(url: Sprites.officialArtwork(id)),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: 170,
                    child: Semantics(
                      label: l10n.regionCaughtSemantics(caught, region.size),
                      excludeSemantics: true,
                      child: Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: region.size == 0 ? 0 : caught / region.size,
                                minHeight: 8,
                                color: PopColors.ink,
                                backgroundColor: PopColors.white.withValues(alpha: 0.55),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${context.formatInteger(caught)}/$size',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _PillButton(
                        label: l10n.regionSeeAll(size),
                        dark: true,
                        onPressed: () => _openRegion(context, region),
                      ),
                      _PillButton(
                        label: l10n.tabCollection,
                        icon: Icons.catching_pokemon,
                        onPressed: () {
                          ref.read(collectionRegionProvider.notifier).select(region);
                          Navigator.of(context).popUntil((route) => route.isFirst);
                          ref.read(shellTabProvider.notifier).select(ShellTab.collection);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({required this.label, required this.onPressed, this.icon, this.dark = false});

  final String label;
  final IconData? icon;
  final bool dark;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final foreground = dark ? PopColors.white : PopColors.ink;
    return Material(
      color: dark ? PopColors.ink : PopColors.white.withValues(alpha: 0.75),
      borderRadius: BorderRadius.circular(999),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18, color: foreground),
                  const SizedBox(width: 6),
                ],
                Text(
                  label,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: foreground),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
