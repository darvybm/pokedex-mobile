import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/domain/game_item.dart';
import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/domain/quiz.dart';
import 'package:pokedex/presentation/formatters.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/collection_providers.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/presentation/screens/pokemon_detail_screen.dart';
import 'package:pokedex/presentation/screens/teams/team_widgets.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/artwork_cache.dart';
import 'package:pokedex/presentation/widgets/pop.dart';
import 'package:pokedex/presentation/widgets/search_field.dart';
import 'package:pokedex/presentation/widgets/state_views.dart';

/// Evolution items, berries and held items, searchable, with what each one
/// does and which Pokémon it makes evolve.
class ItemsScreen extends ConsumerStatefulWidget {
  const ItemsScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ItemsScreen()));

  @override
  ConsumerState<ItemsScreen> createState() => _ItemsScreenState();
}

class _ItemsScreenState extends ConsumerState<ItemsScreen> {
  String _search = '';
  ItemGroup? _group;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final provider = itemsProvider(context.languageCode);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
              sliver: SliverList.list(
                children: [
                  ScreenHeader(title: l10n.itemsTitle, subtitle: l10n.itemsSubtitle),
                  const SizedBox(height: 16),
                  SearchField(
                    hint: l10n.itemsSearchHint,
                    onChanged: (value) => setState(() => _search = value),
                  ),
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
                    PopChip(
                      label: l10n.filterAll,
                      selected: _group == null,
                      onTap: () => setState(() => _group = null),
                    ),
                    for (final group in ItemGroup.values) ...[
                      const SizedBox(width: 6),
                      PopChip(
                        label: l10n.itemGroupName(group),
                        selected: _group == group,
                        onTap: () => setState(() => _group = _group == group ? null : group),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            ...ref
                .watch(provider)
                .when(
                  loading: () => [
                    const SliverToBoxAdapter(child: SizedBox(height: 240, child: LoadingView())),
                  ],
                  error: (error, _) => [
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: 320,
                        child: ErrorView(error: error, onRetry: () => ref.invalidate(provider)),
                      ),
                    ),
                  ],
                  data: _content,
                ),
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      ),
    );
  }

  List<Widget> _content(List<GameItem> items) {
    final l10n = context.l10n;
    final query = _fold(_search.trim());
    final shown = [
      for (final item in items)
        if ((_group == null || item.group == _group) &&
            (query.isEmpty || _fold(item.name).contains(query)))
          item,
    ];

    // Names for every Pokémon that an item makes evolve.
    final speciesIds = {
      for (final item in items)
        for (final evolution in item.evolutions) ...[evolution.fromId, evolution.toId],
    }.toList()..sort();
    final species = ref.watch(pokemonSummariesProvider(PokemonIds(speciesIds))).value ?? const [];
    final byId = {for (final s in species) s.id: s};

    final featured = query.isEmpty && _group != ItemGroup.berries && _group != ItemGroup.held
        ? _featured(items)
        : null;

    if (shown.isEmpty) {
      return [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          sliver: SliverToBoxAdapter(child: NoticeCard(message: l10n.itemsEmpty)),
        ),
      ];
    }

    return [
      if (featured != null)
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          sliver: SliverToBoxAdapter(
            child: _FeaturedItem(item: featured, byId: byId),
          ),
        ),
      for (final group in ItemGroup.values)
        if (shown.where((i) => i.group == group).toList() case final groupItems
            when groupItems.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            sliver: DecoratedSliver(
              decoration: BoxDecoration(
                color: PopColors.surface,
                borderRadius: BorderRadius.circular(28),
              ),
              sliver: SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
                sliver: SliverList.separated(
                  itemCount: groupItems.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) => index == 0
                      ? SectionTitle(
                          title: group == ItemGroup.evolution
                              ? l10n.itemSectionEvolution
                              : l10n.itemGroupName(group),
                        )
                      : _ItemRow(item: groupItems[index - 1], byId: byId),
                ),
              ),
            ),
          ),
    ];
  }

  /// An evolution item of the day that makes at least two species evolve.
  GameItem? _featured(List<GameItem> items) {
    final candidates = [
      for (final item in items)
        if (item.group == ItemGroup.evolution &&
            item.evolutions.map((e) => e.fromId).toSet().length >= 2)
          item,
    ];
    if (candidates.isEmpty) return null;
    return candidates[epochDay(DateTime.now()) % candidates.length];
  }
}

/// Lowercase without accents, so "pocion" finds "Poción".
String _fold(String text) {
  const from = 'áàäâéèëêíìïîóòöôúùüû';
  const to = 'aaaaeeeeiiiioooouuuu';
  final buffer = StringBuffer();
  for (final char in text.toLowerCase().split('')) {
    final index = from.indexOf(char);
    buffer.write(index < 0 ? char : to[index]);
  }
  return buffer.toString();
}

const _circleColors = [
  Color(0xFFFFC29A),
  Color(0xFFBFD4FF),
  Color(0xFFB9E59C),
  Color(0xFFFFB3C7),
  Color(0xFFE9E2FF),
  Color(0xFFFFE680),
];

/// The pixel-art sprite of an item, kept crisp when scaled up.
class _ItemSprite extends StatelessWidget {
  const _ItemSprite({required this.item, required this.size});

  final GameItem item;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fallback = Icon(Icons.backpack_rounded, size: size * 0.45, color: PopColors.ink);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: _circleColors[item.id % _circleColors.length],
        shape: BoxShape.circle,
      ),
      child: item.spriteUrl == null
          ? fallback
          : CachedNetworkImage(
              cacheManager: ArtworkCache.instance,
              imageUrl: item.spriteUrl!,
              width: size * 0.72,
              height: size * 0.72,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.none,
              placeholder: (_, _) => fallback,
              errorWidget: (_, _, _) => fallback,
            ),
    );
  }
}

/// Distinct species an item evolves, as "Vulpix, Growlithe, Eevee and more".
String _evolvesSummary(BuildContext context, GameItem item, Map<int, PokemonSummary> byId) {
  final l10n = context.l10n;
  final names = [
    for (final id in {for (final e in item.evolutions) e.fromId})
      if (byId[id] case final species?) Formatters.displayName(species.name),
  ];
  if (names.length <= 3) return l10n.joinList(names);
  return l10n.itemEvolvesList(names.take(3).join(', '));
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.item, required this.byId});

  final GameItem item;
  final Map<int, PokemonSummary> byId;

  @override
  Widget build(BuildContext context) {
    final detail = item.evolutions.isNotEmpty
        ? _evolvesSummary(context, item, byId)
        : (item.description ?? '');
    return Material(
      color: PopColors.white,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _ItemSheet.show(context, item, byId),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 10, 12, 10),
          child: Row(
            children: [
              _ItemSprite(item: item, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                    if (detail.isNotEmpty)
                      Text(
                        detail,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          height: 1.35,
                          color: PopColors.subtle,
                        ),
                      ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: PopColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeaturedItem extends StatelessWidget {
  const _FeaturedItem({required this.item, required this.byId});

  final GameItem item;
  final Map<int, PokemonSummary> byId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pairs = <String>[
      for (final evolution in item.evolutions)
        if ((byId[evolution.fromId], byId[evolution.toId]) case (final from?, final to?))
          '${Formatters.displayName(from.name)} → ${Formatters.displayName(to.name)}',
    ];
    return Material(
      color: const Color(0xFFF7D02C),
      borderRadius: BorderRadius.circular(32),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _ItemSheet.show(context, item, byId),
        child: Stack(
          children: [
            const Positioned(right: -30, top: -40, child: DecorCircle(size: 170)),
            Positioned(right: 20, top: 18, child: _ItemSprite(item: item, size: 76)),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.itemFeatured,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: PopColors.body,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 96),
                    child: Text(
                      item.name,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),
                  if (item.description case final description?) ...[
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.only(right: 72),
                      child: Text(
                        description,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                  if (pairs.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final pair in pairs.take(3))
                          InfoPill(text: pair, background: PopColors.white.withValues(alpha: 0.8)),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ItemSheet extends StatelessWidget {
  const _ItemSheet({required this.item, required this.byId});

  final GameItem item;
  final Map<int, PokemonSummary> byId;

  static Future<void> show(BuildContext context, GameItem item, Map<int, PokemonSummary> byId) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (_) => _ItemSheet(item: item, byId: byId),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _ItemSprite(item: item, size: 64),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.name,
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                        ),
                        Text(
                          l10n.itemGroupName(item.group),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: PopColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                item.description ?? l10n.itemNoDescription,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, height: 1.5),
              ),
              if (item.evolutions.isNotEmpty) ...[
                const SizedBox(height: 18),
                SectionTitle(title: l10n.itemEvolutions, fontSize: 16),
                const SizedBox(height: 10),
                for (final evolution in item.evolutions)
                  if ((byId[evolution.fromId], byId[evolution.toId]) case (final from?, final to?))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _EvolutionRow(from: from, to: to),
                    ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _EvolutionRow extends StatelessWidget {
  const _EvolutionRow({required this.from, required this.to});

  final PokemonSummary from;
  final PokemonSummary to;

  @override
  Widget build(BuildContext context) {
    final fromName = Formatters.displayName(from.name);
    final toName = Formatters.displayName(to.name);
    return Semantics(
      button: true,
      label: '$fromName → $toName',
      excludeSemantics: true,
      child: Material(
        color: PopColors.surface,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            Navigator.of(context).pop();
            PokemonDetailScreen.open(context, to);
          },
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                PokemonAvatar(id: from.id, types: from.types, size: 40),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    fromName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Icon(Icons.arrow_forward_rounded, size: 18, color: PopColors.muted),
                ),
                PokemonAvatar(id: to.id, types: to.types, size: 40),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    toName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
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
