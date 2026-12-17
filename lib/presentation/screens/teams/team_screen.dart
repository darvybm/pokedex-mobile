import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex/domain/pokemon.dart';
import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/domain/pokemon_type.dart';
import 'package:pokedex/domain/team.dart';
import 'package:pokedex/domain/team_analysis.dart';
import 'package:pokedex/presentation/formatters.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/presentation/providers/team_providers.dart';
import 'package:pokedex/presentation/screens/battle/battle_hub_screen.dart';
import 'package:pokedex/presentation/screens/battle/battle_sets_screen.dart';
import 'package:pokedex/presentation/screens/pokemon_detail_screen.dart';
import 'package:pokedex/presentation/screens/teams/add_to_team_screen.dart';
import 'package:pokedex/presentation/screens/teams/share_team_screen.dart';
import 'package:pokedex/presentation/screens/teams/team_create_sheet.dart';
import 'package:pokedex/presentation/screens/teams/team_editor_sheet.dart';
import 'package:pokedex/presentation/screens/teams/team_transfer_sheets.dart';
import 'package:pokedex/presentation/screens/teams/team_widgets.dart';
import 'package:pokedex/presentation/screens/teams/teams_list_screen.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/ball_outline.dart';
import 'package:pokedex/presentation/widgets/pokeball_loader.dart';
import 'package:pokedex/presentation/widgets/pokemon_artwork.dart';
import 'package:pokedex/presentation/widgets/pop.dart';
import 'package:pokedex/presentation/widgets/state_views.dart';

/// The "Teams" tab: the team in use, its members and an analysis of how
/// they cover each other.
class TeamScreen extends ConsumerWidget {
  const TeamScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return SafeArea(
      bottom: false,
      child: ref
          .watch(teamsProvider)
          .when(
            loading: () => const LoadingView(),
            error: (error, _) =>
                ErrorView(error: error, onRetry: () => ref.invalidate(teamsProvider)),
            data: (state) => switch (state.active) {
              final team? => _TeamView(team: team),
              null => Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Column(
                  children: [
                    ScreenHeader(title: l10n.homeTeamTitle, showBack: false),
                    Expanded(
                      child: MessageView(
                        message: l10n.teamsEmpty,
                        actionLabel: l10n.teamCreate,
                        onAction: () => TeamCreateSheet.show(context, ref),
                      ),
                    ),
                  ],
                ),
              ),
            },
          ),
    );
  }
}

class _TeamView extends ConsumerStatefulWidget {
  const _TeamView({required this.team});

  final Team team;

  @override
  ConsumerState<_TeamView> createState() => _TeamViewState();
}

class _TeamViewState extends ConsumerState<_TeamView> {
  final _defenseKey = GlobalKey();
  final _attackKey = GlobalKey();
  final _statsKey = GlobalKey();
  final _gapsKey = GlobalKey();

  void _scrollTo(GlobalKey key) {
    final target = key.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final team = widget.team;
    // Sorted, so changing the order doesn't reload anything.
    final key = PokemonIds([...team.memberIds]..sort());
    final analysis = ref.watch(teamAnalysisProvider(key));

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ScreenHeader(
            title: l10n.homeTeamTitle,
            subtitle: l10n.teamSubtitle(team.name, team.memberIds.length),
            showBack: false,
            trailing: Row(
              children: [
                RoundButton(
                  icon: Icons.format_list_bulleted_rounded,
                  tooltip: l10n.teamsOpenList,
                  onPressed: () => TeamsListScreen.open(context),
                ),
                const SizedBox(width: 8),
                RoundButton(
                  icon: Icons.ios_share_rounded,
                  tooltip: l10n.teamExport,
                  onPressed: () => TeamExportSheet.show(context, ref, [team]),
                ),
                const SizedBox(width: 8),
                RoundButton(
                  icon: Icons.edit_outlined,
                  tooltip: l10n.teamEdit,
                  onPressed: () => TeamEditorSheet.edit(context, team),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _MembersGrid(team: team, analysis: analysis.value),
          if (team.memberIds.isNotEmpty) ...[const SizedBox(height: 16), _BattleCard(team: team)],
          const SizedBox(height: 16),
          if (team.memberIds.isEmpty)
            NoticeCard(message: l10n.teamEmptyMembers)
          else
            analysis.when(
              skipLoadingOnReload: true,
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: PokeballLoader()),
              ),
              error: (error, _) => NoticeCard(
                message: l10n.failureMessage(error),
                actionLabel: l10n.retry,
                onAction: () => ref.invalidate(teamAnalysisProvider(key)),
              ),
              data: (analysis) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SummaryTiles(analysis: analysis),
                  const SizedBox(height: 16),
                  _SectionNav(
                    items: [
                      (l10n.teamNavDefense, () => _scrollTo(_defenseKey)),
                      (l10n.teamNavAttack, () => _scrollTo(_attackKey)),
                      (l10n.teamNavStats, () => _scrollTo(_statsKey)),
                      if (!team.isFull) (l10n.teamNavGaps, () => _scrollTo(_gapsKey)),
                    ],
                  ),
                  if (analysis.criticalWeaknesses.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _CriticalSection(analysis: analysis),
                  ],
                  const SizedBox(height: 16),
                  _DefenseSection(key: _defenseKey, analysis: analysis),
                  const SizedBox(height: 16),
                  _AttackSection(key: _attackKey, analysis: analysis),
                  const SizedBox(height: 16),
                  _StatsSection(key: _statsKey, analysis: analysis),
                  const SizedBox(height: 16),
                  _RolesSection(analysis: analysis),
                  const SizedBox(height: 16),
                  _SpeedSection(analysis: analysis),
                  if (!team.isFull) ...[
                    const SizedBox(height: 16),
                    _GapsSection(key: _gapsKey, team: team, analysis: analysis),
                  ],
                  const SizedBox(height: 16),
                  PopButton(
                    label: l10n.teamShare,
                    icon: Icons.image_outlined,
                    light: true,
                    onPressed: () => ShareTeamScreen.open(context, team: team),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Battle
// -----------------------------------------------------------------------------

class _BattleCard extends StatelessWidget {
  const _BattleCard({required this.team});

  final Team team;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: PopColors.ink, borderRadius: BorderRadius.circular(28)),
      child: Stack(
        children: [
          Positioned(
            right: -40,
            top: -40,
            child: BallOutline(size: 170, color: PopColors.white.withValues(alpha: 0.08)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.battleTitle,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: PopColors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.battleCardSubtitle,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                    color: PopColors.white.withValues(alpha: 0.75),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _CardButton(
                        label: l10n.battleTest,
                        icon: Icons.bolt_rounded,
                        primary: true,
                        onPressed: () => BattleHubScreen.open(context, teamId: team.id),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _CardButton(
                        label: l10n.battleSets,
                        icon: Icons.tune_rounded,
                        onPressed: () => BattleSetsScreen.open(context, teamId: team.id),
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

class _CardButton extends StatelessWidget {
  const _CardButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.primary = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final foreground = primary ? PopColors.ink : PopColors.white;
    return Material(
      color: primary ? PopColors.coral : PopColors.white.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(999),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 46),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18, color: foreground),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: foreground),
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

// -----------------------------------------------------------------------------
// Members
// -----------------------------------------------------------------------------

class _MembersGrid extends ConsumerWidget {
  const _MembersGrid({required this.team, required this.analysis});

  final Team team;
  final TeamAnalysis? analysis;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final loaded = ref
        .watch(pokemonSummariesProvider(PokemonIds([...team.memberIds]..sort())))
        .value;
    final byId = {for (final s in loaded ?? const <PokemonSummary>[]) s.id: s};
    // In the team's order: the first one starts the battle.
    final summaries = [for (final id in team.memberIds) ?byId[id]];
    final totals = {for (final m in analysis?.members ?? const <Pokemon>[]) m.id: m.baseStatTotal};

    void move(int pokemonId, int to) {
      final ids = [...team.memberIds]..remove(pokemonId);
      ids.insert(to.clamp(0, ids.length), pokemonId);
      ref.read(teamsProvider.notifier).setMembers(team.id, ids);
      HapticFeedback.selectionClick();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - 10) / 2;
        Widget card(PokemonSummary summary, int index) =>
            _MemberCard(team: team, summary: summary, total: totals[summary.id], lead: index == 0);
        final grid = Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final (index, summary) in summaries.indexed)
              SizedBox(
                width: width,
                child: DragTarget<int>(
                  onWillAcceptWithDetails: (details) => details.data != summary.id,
                  onAcceptWithDetails: (details) => move(details.data, index),
                  builder: (context, candidates, _) => LongPressDraggable<int>(
                    data: summary.id,
                    feedback: SizedBox(
                      width: width,
                      child: Transform.scale(
                        scale: 1.04,
                        child: Material(
                          color: Colors.transparent,
                          elevation: 10,
                          shadowColor: const Color(0x55000000),
                          borderRadius: BorderRadius.circular(28),
                          child: card(summary, index),
                        ),
                      ),
                    ),
                    childWhenDragging: Opacity(opacity: 0.3, child: card(summary, index)),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(31),
                        border: Border.all(
                          color: candidates.isEmpty ? Colors.transparent : PopColors.ink,
                          width: 3,
                        ),
                      ),
                      child: card(summary, index),
                    ),
                  ),
                ),
              ),
            for (var i = 0; i < team.freeSlots; i++)
              Semantics(
                button: true,
                label: l10n.teamAddTitle,
                excludeSemantics: true,
                child: InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () => AddToTeamScreen.open(context, team: team),
                  child: DashedSlot.box(
                    width: width,
                    height: 64,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.add_rounded, color: PopColors.muted, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          l10n.teamAddSlot,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: PopColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
        if (summaries.length < 2) return grid;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            grid,
            const SizedBox(height: 10),
            Text(
              l10n.teamReorderHint,
              style: const TextStyle(
                fontSize: 13,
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

class _MemberCard extends ConsumerWidget {
  const _MemberCard({
    required this.team,
    required this.summary,
    required this.total,
    required this.lead,
  });

  final Team team;
  final PokemonSummary summary;
  final int? total;

  /// The first member: it starts every battle.
  final bool lead;

  Future<void> _showActions(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final name = Formatters.displayName(summary.name);
    final messenger = ScaffoldMessenger.of(context);
    final notifier = ref.read(teamsProvider.notifier);

    final action = await showModalBottomSheet<_MemberAction>(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  PokemonAvatar(id: summary.id, types: summary.types, size: 52),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      name,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              PopButton(
                label: l10n.teamViewDetails,
                onPressed: () => Navigator.of(context).pop(_MemberAction.details),
              ),
              if (!lead) ...[
                const SizedBox(height: 10),
                PopButton(
                  label: l10n.teamMakeLead,
                  light: true,
                  onPressed: () => Navigator.of(context).pop(_MemberAction.lead),
                ),
              ],
              const SizedBox(height: 10),
              PopButton(
                label: l10n.teamRemoveMember,
                light: true,
                onPressed: () => Navigator.of(context).pop(_MemberAction.remove),
              ),
            ],
          ),
        ),
      ),
    );
    if (!context.mounted) return;

    switch (action) {
      case _MemberAction.details:
        await PokemonDetailScreen.open(context, summary);
      case _MemberAction.lead:
        await notifier.setMembers(team.id, [
          summary.id,
          ...team.memberIds.where((id) => id != summary.id),
        ]);
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.teamLeadSet(name))));
      case _MemberAction.remove:
        final previous = team.memberIds;
        await notifier.removeMember(team, summary.id);
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(l10n.teamMemberRemoved(name)),
              // With an action a SnackBar stays until dismissed unless told otherwise.
              persist: false,
              action: SnackBarAction(
                label: l10n.undo,
                textColor: PopColors.white,
                onPressed: () => notifier.setMembers(team.id, previous),
              ),
            ),
          );
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final name = Formatters.displayName(summary.name);
    final type = summary.types.firstOrNull;

    return Semantics(
      button: true,
      label: [
        name,
        if (lead) l10n.teamLeadBadge,
        if (total != null) l10n.teamMemberPoints(total!),
      ].join(', '),
      excludeSemantics: true,
      child: Material(
        color: type?.mediumColor ?? NeutralTones.medium,
        borderRadius: BorderRadius.circular(28),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _showActions(context, ref),
          child: SizedBox(
            height: 124,
            child: Stack(
              children: [
                const Positioned(right: -24, bottom: -24, child: DecorCircle(size: 116)),
                Positioned(
                  right: 4,
                  bottom: 4,
                  child: PokemonArtwork(url: summary.artworkUrl, size: 84, fallbackType: type),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                            ),
                          ),
                          if (lead) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: PopColors.ink,
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                l10n.teamLeadBadge,
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: PopColors.white,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (total != null)
                        Text(
                          l10n.teamMemberPoints(total!),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: PopColors.body,
                          ),
                        ),
                      const Spacer(),
                      Row(
                        children: [
                          for (final t in summary.types) ...[
                            TypeIcon(type: t, size: 24, ring: PopColors.white),
                            const SizedBox(width: 6),
                          ],
                        ],
                      ),
                    ],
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

enum _MemberAction { details, lead, remove }

// -----------------------------------------------------------------------------
// Summary and navigation
// -----------------------------------------------------------------------------

class _SummaryTiles extends StatelessWidget {
  const _SummaryTiles({required this.analysis});

  final TeamAnalysis analysis;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tiles = [
      ('${analysis.types.length}', l10n.teamUniqueTypesLabel),
      (
        l10n.teamCoverageValue(analysis.coverage.length, PokemonType.values.length),
        l10n.teamCoverageLabel,
      ),
      ('${analysis.averageTotal}', l10n.teamAverageLabel),
    ];
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, (value, label)) in tiles.indexed) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: Semantics(
                label: '$value $label',
                excludeSemantics: true,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF1B3),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          value,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                            height: 1.1,
                          ),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        label,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                          color: PopColors.subtle,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionNav extends StatelessWidget {
  const _SectionNav({required this.items});

  final List<(String, VoidCallback)> items;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final (label, onTap) = items[index];
          return PopChip(label: label, selected: false, onTap: onTap);
        },
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Analysis sections
// -----------------------------------------------------------------------------

const _strongBad = Color(0xFFC5360F);
const _strongGood = (Color(0xFF7FCB5C), Color(0xFF15330B));
const _tableLine = Color(0xFFE0DDE9);
const _barTrack = Color(0xFFDEDBE8);

/// Base stat that fills a whole bar.
const _statScale = 160;

String _name(Pokemon p) => Formatters.displayName(p.name);

class _CriticalSection extends StatelessWidget {
  const _CriticalSection({required this.analysis});

  final TeamAnalysis analysis;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final critical = analysis.criticalWeaknesses;
    return SectionCard(
      title: l10n.teamCriticalTitle,
      subtitle: l10n.teamCriticalSubtitle(critical.length),
      color: const Color(0xFFFFE1D8),
      children: [
        for (final c in critical)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: PopColors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                PokemonAvatar(id: c.member.id, types: c.member.types, size: 44),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.teamCriticalRow(_name(c.member), l10n.typeName(c.type)),
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                      ),
                      Text(
                        switch (c.resisters) {
                          [] => l10n.teamResistNone,
                          [final only] => l10n.teamResistOnly(_name(only)),
                          final many => l10n.teamResistMany(
                            l10n.joinList(many.map(_name).toList()),
                          ),
                        },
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
                const SizedBox(width: 8),
                const _MultiplierTag(multiplier: 4, height: 32),
              ],
            ),
          ),
      ],
    );
  }
}

class _MultiplierTag extends StatelessWidget {
  const _MultiplierTag({required this.multiplier, this.height = 30});

  final double multiplier;
  final double height;

  @override
  Widget build(BuildContext context) {
    final (Color background, Color foreground) = switch (multiplier) {
      >= 4 => (_strongBad, PopColors.white),
      > 1 => (PopColors.badBackground, PopColors.badForeground),
      == 1 => (Colors.transparent, PopColors.muted),
      <= .25 => _strongGood,
      _ => (PopColors.goodBackground, PopColors.goodForeground),
    };
    return Container(
      height: height,
      constraints: const BoxConstraints(minWidth: 28),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      alignment: Alignment.center,
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(10)),
      // Six members leave narrow cells: shrink the text rather than wrap it.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          multiplier == 1 ? '1' : Formatters.multiplier(multiplier),
          maxLines: 1,
          softWrap: false,
          style: TextStyle(
            fontSize: 13,
            fontWeight: multiplier == 1 ? FontWeight.w600 : FontWeight.w800,
            color: foreground,
          ),
        ),
      ),
    );
  }
}

class _DefenseSection extends StatelessWidget {
  const _DefenseSection({super.key, required this.analysis});

  final TeamAnalysis analysis;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final members = analysis.members;
    final dangers = analysis.dangers;
    final safe = analysis.safeTypes;

    return SectionCard(
      title: l10n.teamDefenseTitle,
      subtitle: l10n.teamDefenseSubtitle,
      children: [
        if (dangers.isNotEmpty)
          LayoutBuilder(
            builder: (context, constraints) {
              final labelWidth = constraints.maxWidth * 0.34;
              final cellWidth = (constraints.maxWidth - labelWidth) / members.length;
              final avatarSize = (cellWidth - 4).clamp(24, 36).toDouble();
              return Column(
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: labelWidth,
                        child: Text(
                          l10n.teamDefenseColumn,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: PopColors.subtle,
                          ),
                        ),
                      ),
                      for (final m in members)
                        SizedBox(
                          width: cellWidth,
                          child: Center(
                            child: PokemonAvatar(
                              id: m.id,
                              types: m.types,
                              size: avatarSize,
                              label: _name(m),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  for (final exposure in dangers)
                    Semantics(
                      label: [
                        l10n.typeName(exposure.type),
                        for (final (i, m) in exposure.multipliers.indexed)
                          '${_name(members[i])} ${Formatters.multiplier(m)}',
                      ].join(', '),
                      excludeSemantics: true,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        decoration: const BoxDecoration(
                          border: Border(top: BorderSide(color: _tableLine)),
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: labelWidth,
                              child: Row(
                                children: [
                                  TypeIcon(type: exposure.type, size: 24),
                                  const SizedBox(width: 7),
                                  Expanded(
                                    child: Text(
                                      l10n.typeName(exposure.type),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            for (final m in exposure.multipliers)
                              SizedBox(
                                width: cellWidth,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 2),
                                  child: _MultiplierTag(multiplier: m),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        Text(
          l10n.teamDefenseNote,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            height: 1.45,
            color: PopColors.subtle,
          ),
        ),
        if (safe.isNotEmpty) ...[
          _SubTitle(l10n.teamDefenseSafe(safe.length)),
          _TypeChips(types: safe),
        ],
      ],
    );
  }
}

class _AttackSection extends StatelessWidget {
  const _AttackSection({super.key, required this.analysis});

  final TeamAnalysis analysis;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final members = analysis.members;
    final total = PokemonType.values.length;
    final covered = analysis.coverage.length;
    final uncovered = analysis.uncovered;
    final suggestion = analysis.coverageSuggestion;

    // Who hits each defending type, then the thinnest rows first so gaps and
    // single points of failure sit at the top of the table.
    final rows = [
      for (final defense in PokemonType.values)
        (type: defense, hits: [for (final m in members) TeamAnalysis.hittingType(m, defense)]),
    ]..sort((x, y) => x.hits.nonNulls.length.compareTo(y.hits.nonNulls.length));

    return SectionCard(
      title: l10n.teamAttackTitle,
      subtitle: l10n.teamAttackSubtitle,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CoverageRing(covered: covered, total: total),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.teamAttackSummary(covered, total),
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, height: 1.25),
                  ),
                  const SizedBox(height: 6),
                  if (uncovered.isEmpty)
                    Text(
                      l10n.teamAttackAll,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: PopColors.subtle,
                      ),
                    )
                  else ...[
                    Text(
                      l10n.teamAttackGaps,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: PopColors.subtle,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: [
                        for (final t in uncovered)
                          TypeIcon(type: t, size: 24, label: l10n.typeName(t)),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final labelWidth = constraints.maxWidth * 0.34;
            final cellWidth = (constraints.maxWidth - labelWidth) / members.length;
            final avatarSize = (cellWidth - 4).clamp(24, 36).toDouble();
            final iconSize = (cellWidth - 14).clamp(16, 22).toDouble();
            return Column(
              children: [
                Row(
                  children: [
                    SizedBox(
                      width: labelWidth,
                      child: Text(
                        l10n.teamAttackColumn,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: PopColors.subtle,
                        ),
                      ),
                    ),
                    for (final m in members)
                      SizedBox(
                        width: cellWidth,
                        child: Center(
                          child: PokemonAvatar(
                            id: m.id,
                            types: m.types,
                            size: avatarSize,
                            label: _name(m),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                for (final row in rows)
                  Semantics(
                    label: [
                      l10n.typeName(row.type),
                      if (row.hits.nonNulls.isEmpty)
                        l10n.teamAttackNobody
                      else
                        for (final (i, hit) in row.hits.indexed)
                          if (hit != null) '${_name(members[i])} (${l10n.typeName(hit)})',
                    ].join(', '),
                    excludeSemantics: true,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      decoration: BoxDecoration(
                        color: row.hits.nonNulls.isEmpty
                            ? PopColors.badBackground.withValues(alpha: .55)
                            : null,
                        border: const Border(top: BorderSide(color: _tableLine)),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: labelWidth,
                            child: Row(
                              children: [
                                const SizedBox(width: 2),
                                TypeIcon(type: row.type, size: 24),
                                const SizedBox(width: 7),
                                Expanded(
                                  child: Text(
                                    l10n.typeName(row.type),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: row.hits.nonNulls.isEmpty
                                          ? PopColors.badForeground
                                          : PopColors.ink,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          for (final hit in row.hits)
                            SizedBox(
                              width: cellWidth,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 2),
                                child: _HitCell(type: hit, iconSize: iconSize),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        Text(
          l10n.teamAttackLegend,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            height: 1.45,
            color: PopColors.subtle,
          ),
        ),
        if (suggestion != null)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: suggestion.type.softColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                TypeIcon(type: suggestion.type, size: 32),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.teamAttackSuggestion(
                      l10n.typeName(suggestion.type),
                      suggestion.covers.map(l10n.typeName).join(', '),
                    ),
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, height: 1.35),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// One cell of the attack table: the type of the move that hits hard, or a
/// faint dot when this member has no advantage.
class _HitCell extends StatelessWidget {
  const _HitCell({required this.type, required this.iconSize});

  final PokemonType? type;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final hit = type;
    return Container(
      height: 30,
      alignment: Alignment.center,
      decoration: hit == null
          ? null
          : BoxDecoration(color: hit.softColor, borderRadius: BorderRadius.circular(10)),
      child: hit == null
          ? Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(color: Color(0xFFD3D0DE), shape: BoxShape.circle),
            )
          : TypeIcon(type: hit, size: iconSize),
    );
  }
}

class _CoverageRing extends StatelessWidget {
  const _CoverageRing({required this.covered, required this.total});

  final int covered;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.teamCoverageSemantics(covered, total),
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: 68,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CircularProgressIndicator(
              value: covered / total,
              strokeWidth: 7,
              strokeCap: StrokeCap.round,
              color: covered == total ? PopColors.goodForeground : PopColors.coral,
              backgroundColor: PopColors.line,
            ),
            Center(
              child: Text.rich(
                TextSpan(
                  text: '$covered',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                  children: [
                    TextSpan(
                      text: '/$total',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: PopColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatsSection extends StatelessWidget {
  const _StatsSection({super.key, required this.analysis});

  final TeamAnalysis analysis;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SectionCard(
      title: l10n.teamStatsTitle,
      subtitle: l10n.teamStatsSubtitle(analysis.members.length),
      children: [
        for (final kind in StatKind.values)
          _StatRow(
            label: l10n.statName(kind),
            average: analysis.averageStat(kind),
            leader: analysis.leader(kind)!,
            kind: kind,
          ),
      ],
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.label,
    required this.average,
    required this.leader,
    required this.kind,
  });

  final String label;
  final int average;
  final Pokemon leader;
  final StatKind kind;

  @override
  Widget build(BuildContext context) {
    final best = leader.baseStat(kind);
    return Semantics(
      label: '$label $average, ${_name(leader)} $best',
      excludeSemantics: true,
      child: Row(
        children: [
          SizedBox(
            width: 66,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
          ),
          SizedBox(
            width: 30,
            child: Text(
              '$average',
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: _Bar(value: average / _statScale)),
          const SizedBox(width: 10),
          SizedBox(
            width: 70,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text('$best', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                const SizedBox(width: 6),
                PokemonAvatar(id: leader.id, types: leader.types, size: 30),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: LinearProgressIndicator(
        value: value.clamp(0, 1),
        minHeight: 8,
        backgroundColor: _barTrack,
        color: PopColors.ink,
      ),
    );
  }
}

class _RolesSection extends StatelessWidget {
  const _RolesSection({required this.analysis});

  final TeamAnalysis analysis;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final physical = analysis.physicalAttackers;
    final special = analysis.specialAttackers;
    return SectionCard(
      title: l10n.teamRolesTitle,
      subtitle: l10n.teamRolesSubtitle,
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _RoleBox(
                  title: l10n.teamPhysical(physical.length),
                  color: const Color(0xFFFFD9C7),
                  members: physical,
                  stat: StatKind.attack,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _RoleBox(
                  title: l10n.teamSpecial(special.length),
                  color: const Color(0xFFDCE7FF),
                  members: special,
                  stat: StatKind.specialAttack,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RoleBox extends StatelessWidget {
  const _RoleBox({
    required this.title,
    required this.color,
    required this.members,
    required this.stat,
  });

  final String title;
  final Color color;
  final List<Pokemon> members;
  final StatKind stat;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
          for (final m in members) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                PokemonAvatar(id: m.id, types: m.types, size: 32),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _name(m),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '${m.baseStat(stat)}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: PopColors.subtle,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _SpeedSection extends StatelessWidget {
  const _SpeedSection({required this.analysis});

  final TeamAnalysis analysis;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SectionCard(
      title: l10n.teamSpeedTitle,
      subtitle: l10n.teamSpeedSubtitle,
      children: [
        for (final (i, m) in analysis.speedOrder.indexed)
          Semantics(
            label: '${i + 1}. ${_name(m)}, ${m.baseStat(StatKind.speed)}',
            excludeSemantics: true,
            child: Row(
              children: [
                SizedBox(
                  width: 16,
                  child: Text(
                    '${i + 1}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: PopColors.subtle,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                PokemonAvatar(id: m.id, types: m.types, size: 32),
                const SizedBox(width: 10),
                SizedBox(
                  width: 82,
                  child: Text(
                    _name(m),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                ),
                Expanded(child: _Bar(value: m.baseStat(StatKind.speed) / _statScale)),
                SizedBox(
                  width: 36,
                  child: Text(
                    '${m.baseStat(StatKind.speed)}',
                    textAlign: TextAlign.right,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _GapsSection extends StatelessWidget {
  const _GapsSection({super.key, required this.team, required this.analysis});

  final Team team;
  final TeamAnalysis analysis;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final threats = analysis.threats;
    final suggestions = analysis.suggestions;
    final names = l10n.joinList([for (final s in suggestions) l10n.typeName(s.type)]);
    final covered = analysis.threatsCoveredBySuggestions;

    final subtitle = switch (threats.length) {
      0 => l10n.teamGapsNone,
      final total when covered == total => l10n.teamGapsSubtitleAll(total, names),
      final total => l10n.teamGapsSubtitleSome(names, covered, total),
    };

    return SectionCard(
      title: l10n.teamGapsTitle(team.freeSlots),
      subtitle: subtitle,
      color: const Color(0xFFDDF3CF),
      children: [
        for (final s in suggestions)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: PopColors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                TypeIcon(type: s.type, size: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.typeName(s.type),
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 5,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            l10n.teamResists,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: PopColors.subtle,
                            ),
                          ),
                          for (final t in s.resists) TypeIcon(type: t, label: l10n.typeName(t)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        PopButton(
          label: l10n.teamFindPokemon,
          onPressed: () => AddToTeamScreen.open(context, team: team),
        ),
      ],
    );
  }
}

class _SubTitle extends StatelessWidget {
  const _SubTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
  );
}

class _TypeChips extends StatelessWidget {
  const _TypeChips({required this.types});

  final List<PokemonType> types;

  @override
  Widget build(BuildContext context) =>
      Wrap(spacing: 6, runSpacing: 6, children: [for (final t in types) TypeDotChip(type: t)]);
}
