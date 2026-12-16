import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/domain/collection.dart';
import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/domain/region.dart';
import 'package:pokedex/presentation/formatters.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/collection_providers.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/presentation/screens/collection/collection_status_sheet.dart';
import 'package:pokedex/presentation/screens/collection/shinies_screen.dart';
import 'package:pokedex/presentation/screens/teams/team_widgets.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/pokemon_artwork.dart';
import 'package:pokedex/presentation/widgets/pop.dart';
import 'package:pokedex/presentation/widgets/state_views.dart';

/// The Collection tab: overall progress, progress per region and a grid of
/// the selected region where each Pokémon is marked by hand.
class CollectionScreen extends ConsumerStatefulWidget {
  const CollectionScreen({super.key});

  @override
  ConsumerState<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends ConsumerState<CollectionScreen> {
  final _gridKey = GlobalKey();
  Region _region = Region.kanto;
  CollectionFilter _filter = CollectionFilter.all;

  void _selectRegion(Region region) {
    setState(() => _region = region);
    final target = _gridKey.currentContext;
    if (target != null) {
      Scrollable.ensureVisible(
        target,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final collection = ref.watch(collectionProvider);
    final total = ref.watch(catalogCountProvider).value;

    return SafeArea(
      bottom: false,
      child: collection.when(
        loading: () => const LoadingView(),
        error: (error, _) =>
            ErrorView(error: error, onRetry: () => ref.invalidate(collectionProvider)),
        data: (collection) {
          final regionTally = collection.regionTally(_region);
          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                sliver: SliverList.list(
                  children: [
                    ScreenHeader(
                      title: l10n.collectionTitle,
                      subtitle: l10n.collectionSubtitle,
                      showBack: false,
                    ),
                    const SizedBox(height: 16),
                    _ProgressCard(tally: collection.tally(total ?? 0)),
                    const SizedBox(height: 16),
                    SectionCard(
                      title: l10n.collectionByRegion,
                      children: [
                        for (final region in Region.values)
                          _RegionRow(
                            region: region,
                            tally: collection.regionTally(region),
                            selected: region == _region,
                            onTap: () => _selectRegion(region),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      key: _gridKey,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: Text(
                              l10n.regionName(_region),
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                            ),
                          ),
                        ),
                        Text(
                          l10n.collectionMissing(context.formatInteger(regionTally.missing)),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: PopColors.muted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 44,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      for (final (filter, label) in [
                        (CollectionFilter.all, l10n.filterAll),
                        (CollectionFilter.caught, l10n.filterCaught),
                        (CollectionFilter.seen, l10n.filterSeen),
                        (CollectionFilter.missing, l10n.filterMissing),
                      ]) ...[
                        PopChip(
                          label: label,
                          selected: filter == _filter,
                          onTap: () => setState(() => _filter = filter),
                        ),
                        const SizedBox(width: 6),
                      ],
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    l10n.collectionHint,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: PopColors.muted,
                    ),
                  ),
                ),
              ),
              _RegionGrid(region: _region, filter: _filter, collection: collection),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          );
        },
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.tally});

  final CollectionTally tally;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: PopColors.coral, borderRadius: BorderRadius.circular(32)),
      child: Stack(
        children: [
          const Positioned(right: -40, top: -50, child: DecorCircle(size: 200, opacity: 0.22)),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.formatInteger(tally.caught),
                  style: const TextStyle(
                    fontSize: 44,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.3,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.collectionCaughtOf(
                    context.formatInteger(tally.total),
                    context.formatPercent(tally.caughtRatio, decimals: 0),
                  ),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF3B1D14),
                  ),
                ),
                const SizedBox(height: 14),
                _Bar(
                  value: tally.caughtRatio,
                  height: 12,
                  track: PopColors.white.withValues(alpha: 0.45),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    InfoPill(text: l10n.collectionSeenCount(context.formatInteger(tally.seen))),
                    Material(
                      color: PopColors.white,
                      borderRadius: BorderRadius.circular(999),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => ShiniesScreen.open(context),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                l10n.shiniesTitle,
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                              ),
                              const Icon(Icons.chevron_right_rounded, size: 18),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.value, this.height = 8, this.track = const Color(0xFFDEDBE8)});

  final double value;
  final double height;
  final Color track;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(999),
    child: SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: track),
          FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: value.clamp(0, 1),
            child: const DecoratedBox(
              decoration: BoxDecoration(
                color: PopColors.ink,
                borderRadius: BorderRadius.all(Radius.circular(999)),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _RegionRow extends StatelessWidget {
  const _RegionRow({
    required this.region,
    required this.tally,
    required this.selected,
    required this.onTap,
  });

  final Region region;
  final CollectionTally tally;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final name = context.l10n.regionName(region);
    final count = '${context.formatInteger(tally.caught)} / ${context.formatInteger(tally.total)}';
    return Semantics(
      button: true,
      selected: selected,
      label: '$name, $count',
      excludeSemantics: true,
      child: Material(
        color: selected ? PopColors.white : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            child: Row(
              children: [
                SizedBox(
                  width: 66,
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(child: _Bar(value: tally.caughtRatio)),
                const SizedBox(width: 10),
                SizedBox(
                  width: 72,
                  child: Text(
                    count,
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RegionGrid extends ConsumerWidget {
  const _RegionGrid({required this.region, required this.filter, required this.collection});

  final Region region;
  final CollectionFilter filter;
  final Collection collection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = regionPokemonProvider(region);
    return ref
        .watch(provider)
        .when(
          loading: () =>
              const SliverToBoxAdapter(child: SizedBox(height: 200, child: LoadingView())),
          error: (error, _) => SliverToBoxAdapter(
            child: ErrorView(error: error, onRetry: () => ref.invalidate(provider)),
          ),
          data: (all) {
            final shown = [
              for (final p in all)
                if (filter.matches(collection.statusOf(p.id))) p,
            ];
            if (shown.isEmpty) {
              return SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverToBoxAdapter(
                  child: NoticeCard(message: context.l10n.collectionEmptyFilter),
                ),
              );
            }
            return SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverGrid.builder(
                itemCount: shown.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  mainAxisExtent: 124,
                ),
                itemBuilder: (context, index) => _CollectionTile(
                  pokemon: shown[index],
                  status: collection.statusOf(shown[index].id),
                ),
              ),
            );
          },
        );
  }
}

class _CollectionTile extends StatelessWidget {
  const _CollectionTile({required this.pokemon, required this.status});

  final PokemonSummary pokemon;
  final CollectionStatus status;

  static const _greyscale = ColorFilter.matrix([
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0, 0, 0, 1, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final type = pokemon.types.firstOrNull;
    final number = Formatters.pokedexNumber(pokemon.id);
    final statusLabel = l10n.collectionStatus(status);

    final Widget picture = switch (status) {
      CollectionStatus.caught => PokemonArtwork(
        url: pokemon.artworkUrl,
        size: 66,
        fallbackType: type,
      ),
      CollectionStatus.seen => Opacity(
        opacity: 0.55,
        child: ColorFiltered(
          colorFilter: _greyscale,
          child: PokemonArtwork(url: pokemon.artworkUrl, size: 66, fallbackType: type),
        ),
      ),
      CollectionStatus.unseen => const SizedBox.square(
        dimension: 66,
        child: Center(
          child: Text(
            '?',
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: Color(0xFF8B8898)),
          ),
        ),
      ),
    };

    final content = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        picture,
        const SizedBox(height: 2),
        Text(number, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
        Text(
          statusLabel,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: PopColors.subtle,
          ),
        ),
      ],
    );

    // Unseen entries keep the name hidden, like an empty Pokédex slot.
    final label = status == CollectionStatus.unseen
        ? '$number, $statusLabel'
        : '${Formatters.displayName(pokemon.name)}, $number, $statusLabel';

    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Stack(
        children: [
          Positioned.fill(
            child: Material(
              color: switch (status) {
                CollectionStatus.caught => type?.softColor ?? NeutralTones.soft,
                CollectionStatus.seen => PopColors.surface,
                CollectionStatus.unseen => PopColors.white,
              },
              borderRadius: BorderRadius.circular(22),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => CollectionStatusSheet.show(context, pokemon),
                child: content,
              ),
            ),
          ),
          if (status == CollectionStatus.unseen)
            const Positioned.fill(
              child: IgnorePointer(child: DashedSlot.box(height: 124, radius: 22)),
            ),
        ],
      ),
    );
  }
}
