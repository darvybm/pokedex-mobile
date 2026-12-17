import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/domain/sprites.dart';
import 'package:pokedex/domain/team.dart';
import 'package:pokedex/presentation/formatters.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/collection_providers.dart';
import 'package:pokedex/presentation/providers/daily_providers.dart';
import 'package:pokedex/presentation/providers/navigation_providers.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/presentation/providers/team_providers.dart';
import 'package:pokedex/presentation/screens/battle/battle_hub_screen.dart';
import 'package:pokedex/presentation/screens/battle/qr_exchange_screen.dart';
import 'package:pokedex/presentation/screens/compare_screen.dart';
import 'package:pokedex/presentation/screens/favorites_screen.dart';
import 'package:pokedex/presentation/screens/gallery_home_screen.dart';
import 'package:pokedex/presentation/screens/items_screen.dart';
import 'package:pokedex/presentation/screens/pokemon_detail_screen.dart';
import 'package:pokedex/presentation/screens/quiz_screen.dart';
import 'package:pokedex/presentation/screens/regions_screen.dart';
import 'package:pokedex/presentation/screens/teams/add_to_team_screen.dart';
import 'package:pokedex/presentation/screens/teams/team_create_sheet.dart';
import 'package:pokedex/presentation/screens/teams/team_widgets.dart';
import 'package:pokedex/presentation/screens/type_chart_screen.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/pokemon_artwork.dart';
import 'package:pokedex/presentation/widgets/pokemon_search_box.dart';
import 'package:pokedex/presentation/widgets/pop.dart';
import 'package:pokedex/presentation/widgets/state_views.dart';

/// Where the launch bumper lands: its last page turns into this card. Home
/// is built once, so the key stays unique.
final homeDailyCardKey = GlobalKey(debugLabel: 'homeDailyCard');

/// Hub in three parts: today (Pokémon of the day and the quiz), the team in
/// use with a way into battles, and shortcuts to the reference screens.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final daily = ref.watch(dailyPickProvider);
    final count = ref.watch(catalogCountProvider).value;
    final teams = ref.watch(teamsProvider).value;
    final quiz = ref.watch(dailyQuizProvider).value;
    final progress = ref.watch(quizProgressProvider).value;
    final solved =
        quiz != null &&
        progress != null &&
        progress.solvedOn(ref.watch(quizDayProvider), quiz.answer.id);
    final tally = ref.watch(collectionProvider).value?.tally(count ?? 0);
    final today = DateFormat.MMMMEEEEd(context.languageCode).format(DateTime.now());

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        children: [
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
          PokemonSearchBox(
            onSelected: (pokemon) => PokemonDetailScreen.open(context, pokemon),
            onSeeAll: (search) {
              ref.read(pokedexQueryProvider.notifier).setSearch(search);
              ref.read(shellTabProvider.notifier).select(ShellTab.pokedex);
            },
          ),
          const SizedBox(height: 26),
          _SectionHeader(
            title: l10n.homeToday,
            trailing: Text(today, style: _SectionHeader.aside),
          ),
          const SizedBox(height: 12),
          SizedBox(
            key: homeDailyCardKey,
            height: 230,
            child: daily.when(
              loading: () => _DailyPlaceholder(child: LoadingView(message: l10n.catalogSyncing)),
              error: (error, _) => _DailyPlaceholder(
                child: ErrorView(error: error, onRetry: () => ref.invalidate(catalogProvider)),
              ),
              data: (pick) => _DailyCard(pokemon: pick.pokemon, art: pick.art),
            ),
          ),
          const SizedBox(height: 10),
          _QuizStrip(
            silhouetteId: quiz?.answer.id,
            solvedToday: solved,
            onTap: () => QuizScreen.open(context),
          ),
          const SizedBox(height: 30),
          _SectionHeader(
            title: l10n.homeYourTeam,
            trailing: teams?.active == null
                ? null
                : _HeaderLink(
                    label: l10n.homeSeeTeams,
                    onTap: () => ref.read(shellTabProvider.notifier).select(ShellTab.teams),
                  ),
          ),
          const SizedBox(height: 12),
          if (teams != null)
            switch (teams.active) {
              final team? => _TeamCard(team: team),
              null => const _NoTeamCard(),
            },
          const SizedBox(height: 30),
          _SectionHeader(title: l10n.homeExplore),
          const SizedBox(height: 12),
          _ExploreGrid(
            items: [
              (
                PopColors.tileFavorites,
                Icons.favorite_rounded,
                l10n.favoritesTitle,
                FavoritesScreen.open,
              ),
              (
                PopColors.tileGallery,
                Icons.photo_library_rounded,
                l10n.galleryTitle,
                GalleryHomeScreen.open,
              ),
              (
                PopColors.pillTypes,
                Icons.category_rounded,
                l10n.typeChartShort,
                TypeChartScreen.open,
              ),
              (
                PopColors.pillCompare,
                Icons.compare_arrows_rounded,
                l10n.compareTitle,
                CompareScreen.open,
              ),
              (PopColors.pillRegions, Icons.map_rounded, l10n.regionsTitle, RegionsScreen.open),
              (PopColors.pillItems, Icons.backpack_rounded, l10n.itemsTitle, ItemsScreen.open),
            ],
          ),
          const SizedBox(height: 22),
          _CollectionLine(
            caught: tally?.caught ?? 0,
            total: tally?.total ?? 0,
            onTap: () => ref.read(shellTabProvider.notifier).select(ShellTab.collection),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.trailing});

  static const aside = TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: PopColors.muted);

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}

class _HeaderLink extends StatelessWidget {
  const _HeaderLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: PopColors.coralDark,
        minimumSize: const Size(48, 40),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        textStyle: const TextStyle(
          fontFamily: AppTheme.fontFamily,
          fontSize: 14,
          fontWeight: FontWeight.w800,
        ),
      ),
      child: Text(label),
    );
  }
}

/// Two crossed swords, the mark for battles across Home.
class SwordsIcon extends StatelessWidget {
  const SwordsIcon({super.key, this.size = 18, this.color = PopColors.white});

  final double size;
  final Color color;

  static const _svg =
      '<svg viewBox="0 0 24 24" fill="none" stroke="#000" stroke-width="2.2" '
      'stroke-linecap="round" stroke-linejoin="round"><path d="M14.5 17.5L3 6V3h3l11.5 11.5'
      'M13 19l6-6M16 16l4 4M19 21l2-2M14.5 6.5L18 3h3v3l-3.5 3.5M5 14l4 4M7 17l-3 3M3 19l2 2"/></svg>';

  @override
  Widget build(BuildContext context) => SvgPicture.string(
    _svg,
    width: size,
    height: size,
    colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
  );
}

/// Today's quiz, one line under the Pokémon of the day.
class _QuizStrip extends StatelessWidget {
  const _QuizStrip({required this.silhouetteId, required this.solvedToday, required this.onTap});

  /// Today's Pokémon; Raichu while the catalog loads.
  final int? silhouetteId;
  final bool solvedToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Material(
      color: PopColors.ink,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: const BoxDecoration(color: Color(0xFFF7D02C), shape: BoxShape.circle),
                child: PokemonArtwork(
                  url: Sprites.officialArtwork(silhouetteId ?? 26),
                  size: 50,
                  silhouette: true,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      solvedToday ? l10n.quizSolvedToday : l10n.quizEyebrow,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFF7D02C),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.quizTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                        color: PopColors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: PopColors.white),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pill buttons at the foot of the team cards: filled or outlined.
class _CardButton extends StatelessWidget {
  const _CardButton({required this.label, required this.onTap, this.icon, this.filled = false});

  final String label;
  final VoidCallback onTap;
  final Widget? icon;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final foreground = filled ? PopColors.white : PopColors.ink;
    return Material(
      color: filled ? PopColors.ink : PopColors.white,
      shape: StadiumBorder(
        side: filled ? BorderSide.none : const BorderSide(color: PopColors.lineStrong, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 48,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[icon!, const SizedBox(width: 8)],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: foreground),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The team in use: its six slots (the lead ringed, free ones to fill) and
/// the ways into a battle.
class _TeamCard extends ConsumerWidget {
  const _TeamCard({required this.team});

  final Team team;

  static const _slot = 46.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final members = team.memberIds;
    final summaries = members.isEmpty
        ? const <PokemonSummary>[]
        : ref.watch(pokemonSummariesProvider(PokemonIds(members))).value ?? const [];
    final types = {for (final s in summaries) s.id: s.types};
    final names = {for (final s in summaries) s.id: Formatters.displayName(s.name)};

    return DecoratedBox(
      decoration: BoxDecoration(color: PopColors.surface, borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Text(
                    team.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                ),
                Text(
                  l10n.teamOfSix(members.length),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: PopColors.subtle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final (i, id) in members.take(6).indexed)
                  PokemonAvatar(
                    id: id,
                    types: types[id] ?? const [],
                    border: i == 0 ? PopColors.ink : null,
                    label: names[id],
                  ),
                for (var i = members.length; i < 6; i++)
                  Semantics(
                    button: true,
                    label: l10n.homeAddMember(team.name),
                    excludeSemantics: true,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => AddToTeamScreen.open(context, team: team),
                      child: const DashedSlot.circle(size: _slot),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _CardButton(
                    label: l10n.battleTest,
                    icon: const SwordsIcon(),
                    filled: true,
                    onTap: () => BattleHubScreen.open(context, teamId: team.id),
                  ),
                ),
                if (members.isNotEmpty) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: _CardButton(
                      label: l10n.homeChallengeQr,
                      onTap: () =>
                          Navigator.of(context).push(QrExchangeScreen.route(teamId: team.id)),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// No team yet: six free slots, a way to build one and, all the same, a
/// way into battles.
class _NoTeamCard extends ConsumerWidget {
  const _NoTeamCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: PopColors.line, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ExcludeSemantics(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var i = 0; i < 6; i++) const DashedSlot.circle(size: _TeamCard._slot),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.homeNoTeamTitle,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.homeNoTeamBody,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                height: 1.4,
                color: PopColors.subtle,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _CardButton(
                    label: l10n.teamCreateTitle,
                    icon: const Icon(Icons.add_rounded, color: PopColors.white, size: 20),
                    filled: true,
                    onTap: () => TeamCreateSheet.show(context, ref),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _CardButton(
                    label: l10n.battleTest,
                    icon: const SwordsIcon(color: PopColors.ink),
                    onTap: () => BattleHubScreen.open(context),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Reference screens as equal tiles, three to a row.
class _ExploreGrid extends StatelessWidget {
  const _ExploreGrid({required this.items});

  final List<(Color, IconData, String, Future<void> Function(BuildContext))> items;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 110 / 96,
      children: [
        for (final (color, icon, label, open) in items)
          Material(
            color: color,
            borderRadius: BorderRadius.circular(24),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => open(context),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(icon, color: PopColors.ink, size: 24),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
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

/// Collection progress in one line, opening the Collection tab.
class _CollectionLine extends StatelessWidget {
  const _CollectionLine({required this.caught, required this.total, required this.onTap});

  final int caught;
  final int total;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.homeYourCollection,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                  ),
                ),
                Text(
                  l10n.homeCollectionCount(
                    context.formatInteger(caught),
                    context.formatInteger(total),
                  ),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: PopColors.subtle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: total == 0 ? 0 : caught / total,
                minHeight: 6,
                color: PopColors.coral,
                backgroundColor: PopColors.surface,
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
  const _DailyCard({required this.pokemon, required this.art});

  final PokemonSummary pokemon;

  /// The same picture the launch bumper lands on.
  final ImageProvider art;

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
                child: SizedBox.square(
                  dimension: 200,
                  child: Image(
                    image: art,
                    fit: BoxFit.contain,
                    gaplessPlayback: true,
                    excludeFromSemantics: true,
                    errorBuilder: (_, _, _) =>
                        PokemonArtwork(url: pokemon.artworkUrl, size: 200, fallbackType: mainType),
                  ),
                ),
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
