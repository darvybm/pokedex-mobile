import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/domain/collection.dart';
import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/domain/pokemon_type.dart';
import 'package:pokedex/presentation/formatters.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/collection_providers.dart';
import 'package:pokedex/presentation/providers/favorites_provider.dart';
import 'package:pokedex/presentation/providers/navigation_providers.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/presentation/providers/team_providers.dart';
import 'package:pokedex/presentation/screens/collection/collection_status_sheet.dart';
import 'package:pokedex/presentation/screens/compare_screen.dart';
import 'package:pokedex/presentation/screens/detail/evolution_tab.dart';
import 'package:pokedex/presentation/screens/detail/info_tab.dart';
import 'package:pokedex/presentation/screens/detail/moves_tab.dart';
import 'package:pokedex/presentation/screens/detail/where_tab.dart';
import 'package:pokedex/presentation/screens/gallery_screen.dart';
import 'package:pokedex/presentation/screens/teams/team_picker_sheet.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/pokemon_artwork.dart';
import 'package:pokedex/presentation/widgets/pop.dart';

/// Detail page with four sections. The header is drawn from the
/// [PokemonSummary] it was opened with, so it appears at once while the
/// full data loads.
class PokemonDetailScreen extends ConsumerStatefulWidget {
  const PokemonDetailScreen({super.key, required this.summary, this.initialTab = 0});

  final PokemonSummary summary;
  final int initialTab;

  static Future<void> open(BuildContext context, PokemonSummary summary, {int initialTab = 0}) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PokemonDetailScreen(summary: summary, initialTab: initialTab),
        ),
      );

  @override
  ConsumerState<PokemonDetailScreen> createState() => _PokemonDetailScreenState();
}

class _PokemonDetailScreenState extends ConsumerState<PokemonDetailScreen> {
  late int _tab = widget.initialTab;

  /// How far the Info tab has scrolled the artwork away, 0 (full) to 1.
  final _collapse = ValueNotifier<double>(0);

  @override
  void dispose() {
    _collapse.dispose();
    super.dispose();
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification.depth == 0 && notification.metrics.axis == Axis.vertical) {
      _collapse.value = (notification.metrics.pixels / _ArtworkStage.height).clamp(0, 1);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final summary = widget.summary;
    // Forms outside the catalog have no types until their data loads.
    final types = summary.types.isNotEmpty
        ? summary.types
        : ref.watch(pokemonProvider(summary.id)).value?.types ?? const <PokemonType>[];
    final mainType = types.firstOrNull;
    final headerColor = mainType?.color ?? NeutralTones.color;
    final onHeader = mainType?.onColor ?? PopColors.ink;
    final expanded = _tab == 0;

    return Scaffold(
      backgroundColor: headerColor,
      body: Stack(
        children: [
          // The compact header keeps the Poké Ball decoration of the full one.
          if (!expanded) ...[
            const Positioned(right: -70, top: -60, child: DecorCircle(size: 230)),
            const Positioned(
              right: 90,
              top: 40,
              child: DecorCircle(size: 120, opacity: 0.25, ringWidth: 14),
            ),
          ],
          Column(
            children: [
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: _TopBar(
                    summary: summary,
                    expanded: expanded,
                    onHeader: onHeader,
                    subtitle: _compactSubtitle(context),
                  ),
                ),
              ),
              if (expanded)
                ValueListenableBuilder(
                  valueListenable: _collapse,
                  builder: (context, collapse, _) =>
                      _ArtworkStage(summary: summary, mainType: mainType, collapse: collapse),
                )
              else
                const SizedBox(height: 24),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: PopColors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
                  ),
                  child: Column(
                    children: [
                      if (expanded) _NameBlock(summary: summary, types: types),
                      Padding(
                        padding: EdgeInsets.fromLTRB(16, expanded ? 16 : 20, 16, 14),
                        child: PillTabs(
                          labels: [l10n.tabAbout, l10n.tabMoves, l10n.tabEvolution, l10n.tabWhere],
                          selected: _tab,
                          onSelected: (tab) => setState(() {
                            _tab = tab;
                            _collapse.value = 0;
                          }),
                        ),
                      ),
                      Expanded(
                        // Each tab keeps its own scroll position instead of
                        // inheriting the previous tab's offset.
                        child: NotificationListener<ScrollNotification>(
                          onNotification: expanded ? _onScroll : null,
                          child: KeyedSubtree(
                            key: PageStorageKey<int>(_tab),
                            child: switch (_tab) {
                              0 => InfoTab(summary: summary),
                              1 => MovesTab(summary: summary),
                              2 => EvolutionTab(summary: summary),
                              _ => WhereTab(summary: summary),
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _compactSubtitle(BuildContext context) {
    final l10n = context.l10n;
    final number = Formatters.pokedexNumber(widget.summary.id);
    final pokemon = ref.watch(pokemonProvider(widget.summary.id)).value;
    final moves = pokemon?.movesIn(pokemon.defaultMoveGame).length;
    final detail = switch (_tab) {
      1 => moves == null ? null : l10n.moveCount(moves),
      2 => l10n.tabEvolution,
      3 => l10n.whereTitle,
      _ => null,
    };
    return detail == null ? number : '$number · $detail';
  }
}

class _TopBar extends ConsumerWidget {
  const _TopBar({
    required this.summary,
    required this.expanded,
    required this.onHeader,
    required this.subtitle,
  });

  final PokemonSummary summary;
  final bool expanded;
  final Color onHeader;
  final String subtitle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final name = Formatters.displayName(summary.name);
    final isFavorite = ref.watch(favoriteIdsProvider).value?.contains(summary.id) ?? false;
    final inTeam =
        ref.watch(teamsProvider).value?.teams.any((t) => t.contains(summary.id)) ?? false;
    final status =
        ref.watch(collectionProvider).value?.statusOf(summary.id) ?? CollectionStatus.unseen;
    const glass = Color(0xB3FFFFFF);

    return SizedBox(
      height: 64,
      child: Row(
        children: [
          const PopBackButton(),
          if (expanded) ...[
            const Spacer(),
            RoundButton(
              icon: Icons.compare_arrows_rounded,
              tooltip: l10n.compareWith,
              background: glass,
              onPressed: () => CompareScreen.open(context, left: summary),
            ),
            const SizedBox(width: 8),
            RoundButton(
              icon: Icons.photo_library_outlined,
              tooltip: l10n.galleryOpen,
              background: glass,
              onPressed: () => GalleryScreen.open(context, summary),
            ),
            const SizedBox(width: 8),
            RoundButton(
              icon: switch (status) {
                CollectionStatus.caught => Icons.catching_pokemon,
                CollectionStatus.seen => Icons.visibility_rounded,
                CollectionStatus.unseen => Icons.add_task_rounded,
              },
              tooltip: '${l10n.collectionMark}: ${l10n.collectionStatus(status)}',
              background: status == CollectionStatus.caught ? PopColors.white : glass,
              onPressed: () => CollectionStatusSheet.show(context, summary, showDetailLink: false),
            ),
            const SizedBox(width: 8),
            RoundButton(
              icon: inTeam ? Icons.how_to_reg_rounded : Icons.group_add_outlined,
              tooltip: l10n.teamAddTitle,
              background: glass,
              onPressed: () => _addToTeam(context, ref, name),
            ),
            const SizedBox(width: 8),
            RoundButton(
              icon: isFavorite ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
              tooltip: isFavorite ? l10n.favoriteRemove : l10n.favoriteAdd,
              background: PopColors.white,
              foreground: PopColors.coralDark,
              onPressed: () => _toggleFavorite(context, ref, name),
            ),
          ] else ...[
            const SizedBox(width: 12),
            PokemonArtwork(
              url: summary.artworkUrl,
              size: 64,
              fallbackType: summary.types.firstOrNull,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                      letterSpacing: -0.5,
                      color: onHeader,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: onHeader.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _addToTeam(BuildContext context, WidgetRef ref, String name) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    final navigator = Navigator.of(context);
    try {
      final teams = await ref.read(teamsProvider.future);
      int? teamId;
      if (teams.teams.length > 1) {
        if (!context.mounted) return;
        final chosen = await TeamPickerSheet.show(context, summary);
        if (chosen == null) return;
        teamId = chosen.id;
      }
      final (result, team) = await ref
          .read(teamsProvider.notifier)
          .addTo(
            summary.id,
            teamId: teamId,
            newTeamName: l10n.teamDefaultName(teams.teams.length + 1),
          );
      messenger.showSnackBar(
        SnackBar(
          content: Text(switch (result) {
            AddToTeamResult.added => l10n.teamAddedTo(name, team.name),
            AddToTeamResult.alreadyIn => l10n.teamAlreadyIn(name, team.name),
            AddToTeamResult.full => l10n.teamFull(team.name),
          }),
          // With an action a SnackBar stays until dismissed unless told otherwise.
          persist: false,
          action: SnackBarAction(
            label: l10n.teamView,
            textColor: PopColors.white,
            onPressed: () {
              // The Teams tab shows the team in use: switch to this one.
              if (teamId != null) ref.read(teamsProvider.notifier).setActive(team.id);
              navigator.popUntil((route) => route.isFirst);
              ref.read(shellTabProvider.notifier).select(ShellTab.teams);
            },
          ),
        ),
      );
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(l10n.errorGeneric)));
    }
  }

  Future<void> _toggleFavorite(BuildContext context, WidgetRef ref, String name) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final added = await ref.read(favoriteIdsProvider.notifier).toggle(summary.id);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(added ? l10n.favoriteAdded(name) : l10n.favoriteRemoved(name))),
        );
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(l10n.errorGeneric)));
    }
  }
}

class _ArtworkStage extends StatelessWidget {
  const _ArtworkStage({required this.summary, required this.mainType, this.collapse = 0});

  static const height = 196.0;

  final PokemonSummary summary;
  final PokemonType? mainType;

  /// 0 shows the artwork in full; 1 hides it, giving the room to the tab.
  final double collapse;

  @override
  Widget build(BuildContext context) {
    // The white panel is painted after the stage, so the artwork slides
    // behind it while it shrinks and fades.
    final fade = (1 - collapse * 1.4).clamp(0.0, 1.0);
    return SizedBox(
      height: height * (1 - collapse),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            top: -44,
            child: Opacity(opacity: fade, child: const DecorCircle(size: 290)),
          ),
          Positioned(
            top: -4,
            child: Opacity(
              opacity: fade,
              child: const DecorCircle(size: 210, opacity: 0.25, ringWidth: 18),
            ),
          ),
          Positioned(
            top: -20,
            child: Opacity(
              opacity: fade,
              child: Transform.scale(
                scale: 1 - collapse * 0.35,
                alignment: Alignment.topCenter,
                child: PokemonArtwork(
                  url: summary.artworkUrl,
                  size: 220,
                  fallbackType: mainType,
                  semanticLabel: Formatters.displayName(summary.name),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NameBlock extends ConsumerWidget {
  const _NameBlock({required this.summary, required this.types});

  final PokemonSummary summary;
  final List<PokemonType> types;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pokemon = ref.watch(pokemonProvider(summary.id)).value;
    final species = pokemon == null
        ? null
        : ref.watch(speciesProvider((pokemon.speciesId, context.languageCode))).value;
    final parts = [
      Formatters.pokedexNumber(summary.id),
      ?species?.genus,
      if (pokemon != null) ...[
        context.formatMeasure(pokemon.heightMetres, 'm'),
        context.formatMeasure(pokemon.weightKilograms, 'kg'),
      ],
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
      child: Column(
        children: [
          Semantics(
            header: true,
            child: Text(
              species?.localizedName ?? Formatters.displayName(summary.name),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w800,
                height: 1.1,
                letterSpacing: -0.6,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            parts.join(' · '),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: PopColors.muted,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            alignment: WrapAlignment.center,
            children: [
              for (final type in types)
                TypeBadge(type: type, background: type.softColor, iconSize: 26),
            ],
          ),
        ],
      ),
    );
  }
}
