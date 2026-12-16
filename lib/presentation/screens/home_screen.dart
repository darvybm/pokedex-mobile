import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/domain/collection.dart';
import 'package:pokedex/domain/pokemon_query.dart';
import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/domain/sprites.dart';
import 'package:pokedex/presentation/formatters.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/collection_providers.dart';
import 'package:pokedex/presentation/providers/favorites_provider.dart';
import 'package:pokedex/presentation/providers/navigation_providers.dart';
import 'package:pokedex/presentation/providers/pokemon_list_provider.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/presentation/providers/team_providers.dart';
import 'package:pokedex/presentation/screens/compare_screen.dart';
import 'package:pokedex/presentation/screens/favorites_screen.dart';
import 'package:pokedex/presentation/screens/gallery_screen.dart';
import 'package:pokedex/presentation/screens/items_screen.dart';
import 'package:pokedex/presentation/screens/pokemon_detail_screen.dart';
import 'package:pokedex/presentation/screens/quiz_screen.dart';
import 'package:pokedex/presentation/screens/regions_screen.dart';
import 'package:pokedex/presentation/screens/teams/team_widgets.dart';
import 'package:pokedex/presentation/screens/type_chart_screen.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/pokemon_artwork.dart';
import 'package:pokedex/presentation/widgets/pop.dart';
import 'package:pokedex/presentation/widgets/search_field.dart';
import 'package:pokedex/presentation/widgets/state_views.dart';

/// Hub: search, Pokémon of the day and shortcuts to every section.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final daily = ref.watch(dailyPokemonProvider);
    final count = ref.watch(catalogCountProvider).value;
    final favorites = ref.watch(favoriteIdsProvider).value?.length ?? 0;
    final activeTeam = ref.watch(teamsProvider).value?.active;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        children: [
          Text(
            l10n.appTitle,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: PopColors.coralDark,
            ),
          ),
          const SizedBox(height: 4),
          Semantics(
            header: true,
            child: Text(
              l10n.homeHeadline,
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                height: 1.15,
                letterSpacing: -0.6,
              ),
            ),
          ),
          const SizedBox(height: 18),
          const _HomeSearch(),
          const SizedBox(height: 18),
          SizedBox(
            height: 230,
            child: daily.when(
              loading: () => _DailyPlaceholder(child: LoadingView(message: l10n.catalogSyncing)),
              error: (error, _) => _DailyPlaceholder(
                child: ErrorView(error: error, onRetry: () => ref.invalidate(catalogProvider)),
              ),
              data: (pokemon) => _DailyCard(pokemon: pokemon),
            ),
          ),
          const SizedBox(height: 18),
          _TileGrid(
            tiles: [
              _Tile(
                color: PopColors.tilePokedex,
                icon: Icons.grid_view_rounded,
                title: l10n.tabPokedex,
                subtitle: count == null ? '' : l10n.pokemonCount(context.formatInteger(count)),
                onTap: () => ref.read(shellTabProvider.notifier).select(ShellTab.pokedex),
              ),
              _Tile(
                color: PopColors.tileFavorites,
                icon: Icons.favorite_rounded,
                title: l10n.favoritesTitle,
                subtitle: l10n.favoritesSaved(favorites),
                onTap: () => FavoritesScreen.open(context),
              ),
              _Tile(
                color: PopColors.tileGallery,
                icon: Icons.photo_library_rounded,
                title: l10n.galleryTitle,
                subtitle: l10n.homeGallerySubtitle,
                onTap: daily.value == null ? null : () => GalleryScreen.open(context, daily.value!),
              ),
              _Tile(
                color: PopColors.tileTeam,
                icon: Icons.groups_rounded,
                title: l10n.homeTeamTitle,
                subtitle: switch (activeTeam) {
                  final team? => l10n.teamOfSix(team.memberIds.length),
                  null => l10n.homeTeamSubtitle,
                },
                onTap: () => ref.read(shellTabProvider.notifier).select(ShellTab.teams),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _CollectionCard(
            tally: ref.watch(collectionProvider).value?.tally(count ?? 0),
            onTap: () => ref.read(shellTabProvider.notifier).select(ShellTab.collection),
          ),
          const SizedBox(height: 12),
          _PillGrid(
            pills: [
              (
                PopColors.pillTypes,
                Icons.category_rounded,
                l10n.typeChartShort,
                () {
                  TypeChartScreen.open(context);
                },
              ),
              (
                PopColors.pillCompare,
                Icons.compare_arrows_rounded,
                l10n.compareTitle,
                () {
                  CompareScreen.open(context);
                },
              ),
              (
                PopColors.pillRegions,
                Icons.map_rounded,
                l10n.regionsTitle,
                () {
                  RegionsScreen.open(context);
                },
              ),
              (
                PopColors.pillItems,
                Icons.backpack_rounded,
                l10n.itemsTitle,
                () {
                  ItemsScreen.open(context);
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          _QuizCard(
            silhouetteId: ref.watch(dailyQuizProvider).value?.answer.id,
            solvedToday: switch ((
              ref.watch(dailyQuizProvider).value,
              ref.watch(quizProgressProvider).value,
            )) {
              (final round?, final progress?) => progress.solvedOn(
                ref.watch(quizDayProvider),
                round.answer.id,
              ),
              _ => false,
            },
            onTap: () => QuizScreen.open(context),
          ),
        ],
      ),
    );
  }
}

/// Search box that lists the first matches while typing. Submitting, or
/// "see all", opens the Pokédex tab with the full results.
class _HomeSearch extends ConsumerStatefulWidget {
  const _HomeSearch();

  @override
  ConsumerState<_HomeSearch> createState() => _HomeSearchState();
}

class _HomeSearchState extends ConsumerState<_HomeSearch> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  String _search = '';
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 150), () {
      if (mounted) setState(() => _search = value.trim());
    });
  }

  void _clear() {
    _debounce?.cancel();
    _controller.clear();
    setState(() => _search = '');
  }

  void _openPokedex() {
    ref.read(pokedexQueryProvider.notifier).setSearch(_controller.text.trim());
    ref.read(shellTabProvider.notifier).select(ShellTab.pokedex);
    _focus.unfocus();
    _clear();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final suggestions = _search.isEmpty ? null : ref.watch(searchSuggestionsProvider(_search));
    final total = _search.isEmpty
        ? null
        : ref.watch(pokemonCountProvider(PokemonQuery(search: _search))).value;
    final results = suggestions?.value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SearchField(
          controller: _controller,
          focusNode: _focus,
          onChanged: _onChanged,
          onSubmitted: (_) => _openPokedex(),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: results == null
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Container(
                    decoration: BoxDecoration(
                      color: PopColors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: PopColors.line),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        if (results.isEmpty)
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(
                              l10n.homeSearchNone(_search),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: PopColors.muted,
                              ),
                            ),
                          ),
                        for (final pokemon in results)
                          _SuggestionRow(
                            pokemon: pokemon,
                            onTap: () {
                              _focus.unfocus();
                              PokemonDetailScreen.open(context, pokemon);
                            },
                          ),
                        if (total != null && total > results.length)
                          InkWell(
                            onTap: _openPokedex,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      l10n.homeSearchSeeAll(total, context.formatInteger(total)),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: PopColors.coralDark,
                                      ),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 20,
                                    color: PopColors.coralDark,
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

class _SuggestionRow extends StatelessWidget {
  const _SuggestionRow({required this.pokemon, required this.onTap});

  final PokemonSummary pokemon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 6, 16, 6),
        child: Row(
          children: [
            PokemonAvatar(id: pokemon.id, types: pokemon.types, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                Formatters.displayName(pokemon.name),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
            ),
            Text(
              Formatters.pokedexNumber(pokemon.id),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: PopColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Collection progress, opening the Collection tab.
class _CollectionCard extends StatelessWidget {
  const _CollectionCard({required this.tally, required this.onTap});

  final CollectionTally? tally;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tally = this.tally;
    final ratio = tally == null || tally.total == 0 ? 0.0 : tally.caughtRatio;

    return Material(
      color: PopColors.collectionCard,
      borderRadius: BorderRadius.circular(28),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          children: [
            const Positioned(right: -30, top: -40, child: DecorCircle(size: 140)),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.catching_pokemon, size: 22),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.collectionTitle,
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '${context.formatInteger(tally?.caught ?? 0)} ',
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                        ),
                        TextSpan(
                          text: l10n.collectionCaughtOf(
                            context.formatInteger(tally?.total ?? 0),
                            context.formatPercent(ratio, decimals: 0),
                          ),
                        ),
                      ],
                    ),
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 10,
                      color: PopColors.ink,
                      backgroundColor: PopColors.white.withValues(alpha: 0.6),
                    ),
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

class _DailyPlaceholder extends StatelessWidget {
  const _DailyPlaceholder({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: PopColors.surface, borderRadius: BorderRadius.circular(32)),
    child: child,
  );
}

class _DailyCard extends StatelessWidget {
  const _DailyCard({required this.pokemon});

  final PokemonSummary pokemon;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final mainType = pokemon.types.firstOrNull;
    final name = Formatters.displayName(pokemon.name);
    return Material(
      color: mainType?.mediumColor ?? NeutralTones.medium,
      borderRadius: BorderRadius.circular(32),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => PokemonDetailScreen.open(context, pokemon),
        child: Semantics(
          button: true,
          label: '${l10n.homeDailyTitle}: $name',
          child: Stack(
            children: [
              const Positioned(right: -40, top: -30, child: DecorCircle(size: 260, opacity: 0.28)),
              const Positioned(
                right: 30,
                top: 40,
                child: DecorCircle(size: 130, opacity: 0.22, ringWidth: 14),
              ),
              Positioned(
                right: -10,
                bottom: -8,
                child: PokemonArtwork(url: pokemon.artworkUrl, size: 200, fallbackType: mainType),
              ),
              Positioned(
                left: 20,
                top: 20,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: PopColors.ink,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    l10n.homeDailyTitle,
                    style: const TextStyle(
                      color: PopColors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 20,
                bottom: 20,
                right: 150,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      Formatters.pokedexNumber(pokemon.id),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: PopColors.body,
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        name,
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.6,
                          height: 1.05,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [for (final type in pokemon.types) TypeBadge(type: type)],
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

class _Tile {
  const _Tile({
    required this.color,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final Color color;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
}

class _TileGrid extends StatelessWidget {
  const _TileGrid({required this.tiles});

  final List<_Tile> tiles;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 165 / 118,
      children: [
        for (final tile in tiles)
          Material(
            color: tile.color,
            borderRadius: BorderRadius.circular(28),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: tile.onTap,
              child: Stack(
                children: [
                  const Positioned(right: -22, top: -22, child: DecorCircle(size: 90)),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Icon(tile.icon, color: PopColors.ink, size: 26),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tile.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                            ),
                            Text(
                              tile.subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: PopColors.body,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _PillGrid extends StatelessWidget {
  const _PillGrid({required this.pills});

  final List<(Color, IconData, String, VoidCallback)> pills;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 165 / 56,
      children: [
        for (final (color, icon, label, onTap) in pills)
          Material(
            color: color,
            borderRadius: BorderRadius.circular(999),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  children: [
                    Icon(icon, size: 20, color: PopColors.ink),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _QuizCard extends StatelessWidget {
  const _QuizCard({required this.silhouetteId, required this.solvedToday, required this.onTap});

  /// Today's Pokémon; Raichu while the catalog loads.
  final int? silhouetteId;
  final bool solvedToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Material(
      color: PopColors.ink,
      borderRadius: BorderRadius.circular(28),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 120,
          child: Stack(
            children: [
              Positioned(
                right: -20,
                top: -20,
                child: Container(
                  width: 160,
                  height: 160,
                  decoration: const BoxDecoration(color: Color(0xFFF7D02C), shape: BoxShape.circle),
                ),
              ),
              Positioned(
                right: 8,
                top: 8,
                child: PokemonArtwork(
                  url: Sprites.officialArtwork(silhouetteId ?? 26),
                  size: 104,
                  silhouette: true,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      solvedToday ? l10n.quizSolvedToday : l10n.quizEyebrow,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFF7D02C),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.quizTitleMultiline,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                        color: PopColors.white,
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
