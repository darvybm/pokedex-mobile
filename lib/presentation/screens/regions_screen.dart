import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/domain/region.dart';
import 'package:pokedex/domain/sprites.dart';
import 'package:pokedex/presentation/formatters.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/presentation/screens/pokemon_list_screen.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/pokemon_artwork.dart';
import 'package:pokedex/presentation/widgets/pop.dart';

/// The nine regions with their starters and headline legendaries. Each one
/// opens the list of Pokémon it introduced.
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

  static final _featuredIds = [
    for (final region in Region.values) ...[...region.starters, ...region.legendaries],
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final total = ref.watch(catalogCountProvider).value;
    final summaries =
        ref.watch(pokemonSummariesProvider(PokemonIds(_featuredIds))).value ?? const [];
    final names = {for (final s in summaries) s.id: Formatters.displayName(s.name)};
    final others = Region.values.skip(1).toList();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            ScreenHeader(
              title: l10n.regionsTitle,
              subtitle: total == null
                  ? null
                  : l10n.regionsSubtitle('${Region.values.length}', context.formatInteger(total)),
            ),
            const SizedBox(height: 16),
            _FeaturedRegion(region: Region.kanto, names: names, color: _colors[Region.kanto]!),
            const SizedBox(height: 12),
            for (var i = 0; i < others.length; i += 2) ...[
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final region in others.skip(i).take(2)) ...[
                      if (region != others[i]) const SizedBox(width: 12),
                      Expanded(
                        child: _RegionCard(region: region, names: names, color: _colors[region]!),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
          ],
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

String _join(BuildContext context, List<int> ids, Map<int, String> names) =>
    context.l10n.joinList([for (final id in ids) ?names[id]]);

class _FeaturedRegion extends StatelessWidget {
  const _FeaturedRegion({required this.region, required this.names, required this.color});

  final Region region;
  final Map<int, String> names;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = l10n.regionName(region);
    return Semantics(
      button: true,
      label: l10n.regionOpen('${region.size}', name),
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(32),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openRegion(context, region),
          child: Stack(
            children: [
              const Positioned(right: -40, top: -40, child: DecorCircle(size: 220, opacity: 0.25)),
              Positioned(
                right: 12,
                top: 8,
                child: Row(
                  children: [
                    PokemonArtwork(url: Sprites.officialArtwork(region.starters[1]), size: 88),
                    Transform.translate(
                      offset: const Offset(-16, 0),
                      child: PokemonArtwork(
                        url: Sprites.officialArtwork(region.starters[0]),
                        size: 88,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.generationName(region),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF3B1D14),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.6,
                        height: 1,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.pokemonCount('${region.size}'),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF3B1D14),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: PopColors.white.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text.rich(
                        TextSpan(
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            height: 1.5,
                          ),
                          children: [
                            TextSpan(
                              text: '${l10n.regionStarters} ',
                              style: const TextStyle(fontWeight: FontWeight.w800),
                            ),
                            TextSpan(text: _join(context, region.starters, names)),
                            const TextSpan(text: '\n'),
                            TextSpan(
                              text: '${l10n.regionLegendaries} ',
                              style: const TextStyle(fontWeight: FontWeight.w800),
                            ),
                            TextSpan(text: _join(context, region.legendaries, names)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RegionCard extends StatelessWidget {
  const _RegionCard({required this.region, required this.names, required this.color});

  final Region region;
  final Map<int, String> names;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = l10n.regionName(region);
    return Semantics(
      button: true,
      label: l10n.regionOpen('${region.size}', name),
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(28),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openRegion(context, region),
          child: Stack(
            children: [
              const Positioned(right: -24, top: -24, child: DecorCircle(size: 96, opacity: 0.35)),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.generationName(region),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: PopColors.body,
                      ),
                    ),
                    Text(name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                    Text(
                      l10n.pokemonCount('${region.size}'),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: PopColors.body,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _join(context, region.starters, names),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        height: 1.45,
                        color: Color(0xFF2B2933),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _join(context, region.legendaries, names),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
