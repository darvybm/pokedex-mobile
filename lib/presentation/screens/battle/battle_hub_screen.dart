import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:pokedex/data/repositories/battle_history_repository.dart';
import 'package:pokedex/data/repositories/rivals_repository.dart';
import 'package:pokedex/domain/team.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/battle_providers.dart';
import 'package:pokedex/presentation/providers/navigation_providers.dart';
import 'package:pokedex/presentation/providers/team_providers.dart';
import 'package:pokedex/presentation/screens/battle/battle_scene_screen.dart';
import 'package:pokedex/presentation/screens/battle/battle_sets_screen.dart';
import 'package:pokedex/presentation/screens/battle/qr_exchange_screen.dart';
import 'package:pokedex/presentation/screens/battle/rival_team_screen.dart';
import 'package:pokedex/presentation/screens/battle/scene/battle_arena.dart';
import 'package:pokedex/presentation/screens/battle/scene/battle_effects.dart';
import 'package:pokedex/presentation/screens/teams/team_create_sheet.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/ball_outline.dart';
import 'package:pokedex/presentation/widgets/option_sheet.dart';
import 'package:pokedex/presentation/widgets/pop.dart';
import 'package:pokedex/presentation/widgets/state_views.dart';

/// Text on the dark battle menu.
const _dim = Color(0xA6FFFFFF);

/// Cards on the dark battle menu.
const _panel = Color(0x14FFFFFF);

/// The battle section, as a dark game menu: the user's team on an arena,
/// their record, a friend battle over QR, saved rivals, their other teams
/// and the battles they played, each one ready to watch again.
class BattleHubScreen extends ConsumerStatefulWidget {
  const BattleHubScreen({super.key, this.teamId});

  /// The team to start with; by default the team in use.
  final int? teamId;

  static Future<void> open(BuildContext context, {int? teamId}) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => BattleHubScreen(teamId: teamId)));

  @override
  ConsumerState<BattleHubScreen> createState() => _BattleHubScreenState();
}

class _BattleHubScreenState extends ConsumerState<BattleHubScreen> {
  late int? _picked = widget.teamId;

  @override
  void initState() {
    super.initState();
    // Start loading the engine while the user picks a rival.
    ref.read(battleEngineProvider).warmUp().ignore();
  }

  void _battle(Team team, BattleRival rival) =>
      Navigator.of(context).push(BattleSceneScreen.route(myTeamId: team.id, rival: rival));

  Future<void> _pickTeam(List<Team> teams, Team current) async {
    final picked = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      builder: (context) => OptionSheet(
        title: context.l10n.battleChangeTeam,
        children: [
          for (final team in teams)
            OptionTile(
              label: _TeamLabel(team: team),
              selected: team.id == current.id,
              onTap: () => Navigator.of(context).pop(team.id),
            ),
        ],
      ),
    );
    if (picked != null && mounted) setState(() => _picked = picked);
  }

  void _goToTeams() {
    ref.read(shellTabProvider.notifier).select(ShellTab.teams);
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  Future<bool> _confirm(String title, String message, String action) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(action)),
        ],
      ),
    );
    return confirmed ?? false;
  }

  Future<void> _deleteRival(Rival rival) async {
    final l10n = context.l10n;
    final ok = await _confirm(
      l10n.battleDeleteRival,
      l10n.battleDeleteRivalConfirm(rival.team.name),
      l10n.battleDelete,
    );
    if (!ok) return;
    await ref.read(rivalsRepositoryProvider).delete(rival.id);
    ref.invalidate(rivalsProvider);
  }

  Future<void> _clearHistory() async {
    final l10n = context.l10n;
    final ok = await _confirm(
      l10n.battleClearHistory,
      l10n.battleClearHistoryConfirm,
      l10n.battleClear,
    );
    if (!ok) return;
    await ref.read(battleHistoryRepositoryProvider).clear();
    ref
      ..invalidate(battleHistoryProvider)
      ..invalidate(battleTallyProvider);
  }

  @override
  Widget build(BuildContext context) {
    final teams = ref.watch(teamsProvider).value;
    final Widget body;
    if (teams == null) {
      body = const LoadingView();
    } else {
      final ready = [
        for (final t in teams.teams)
          if (t.memberIds.isNotEmpty) t,
      ];
      final team =
          ready.where((t) => t.id == _picked).firstOrNull ??
          ready.where((t) => t.id == teams.active?.id).firstOrNull ??
          ready.firstOrNull;
      body = team == null ? _noTeam() : _menu(team, ready);
    }
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: ArenaColors.wallTop,
        body: DefaultTextStyle.merge(
          style: const TextStyle(color: PopColors.white),
          child: IconTheme.merge(
            data: const IconThemeData(color: PopColors.white),
            child: body,
          ),
        ),
      ),
    );
  }

  Widget _noTeam() {
    final l10n = context.l10n;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Align(alignment: Alignment.centerLeft, child: PopBackButton(dark: false)),
            const Spacer(),
            Text(
              l10n.battleNeedTeam,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, height: 1.35),
            ),
            const SizedBox(height: 20),
            PopButton(
              label: l10n.teamCreateTitle,
              icon: Icons.add_rounded,
              light: true,
              onPressed: () => TeamCreateSheet.show(context, ref),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _goToTeams,
              style: TextButton.styleFrom(
                foregroundColor: PopColors.white,
                minimumSize: const Size.fromHeight(48),
                textStyle: const TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              child: Text(l10n.battleGoToTeams),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }

  Widget _menu(Team team, List<Team> ready) {
    final l10n = context.l10n;
    final rivals = ref.watch(rivalsProvider).value ?? const <Rival>[];
    final history = ref.watch(battleHistoryProvider).value ?? const <BattleHistoryEntry>[];
    final tally = ref.watch(battleTallyProvider).value;
    final others = [
      for (final t in ready)
        if (t.id != team.id) t,
    ];
    final dates = DateFormat.yMMMd(context.languageCode);
    final bottom = MediaQuery.paddingOf(context).bottom;

    return ListView(
      padding: EdgeInsets.only(bottom: bottom + 32),
      children: [
        _Hero(team: team),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
          child: Row(
            children: [
              if (ready.length > 1) ...[
                Expanded(
                  child: _GhostButton(
                    label: l10n.battleChangeTeam,
                    icon: Icons.swap_horiz_rounded,
                    onPressed: () => _pickTeam(ready, team),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: _GhostButton(
                  label: l10n.battleEditSets,
                  icon: Icons.tune_rounded,
                  onPressed: () => BattleSetsScreen.open(context, teamId: team.id),
                ),
              ),
            ],
          ),
        ),
        if (tally != null && tally.total > 0)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: _Record(tally: tally),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: _FriendCard(
            onTap: () => Navigator.of(context).push(QrExchangeScreen.route(teamId: team.id)),
          ),
        ),
        if (rivals.isNotEmpty) ...[
          _Heading(title: l10n.battleSavedRivals),
          _Shelf(
            children: [
              for (final rival in rivals)
                _TeamCard(
                  name: rival.team.name,
                  caption: l10n.battleRivalScanned(dates.format(rival.addedAt)),
                  pokemonIds: rival.team.pokemonIds,
                  onTap: () => _battle(team, ScannedRival(rival.team)),
                  onDelete: () => _deleteRival(rival),
                ),
            ],
          ),
        ],
        _Heading(title: l10n.battleMyTeams),
        if (others.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              l10n.battleNoOpponents,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: _dim),
            ),
          )
        else
          _Shelf(
            children: [
              for (final other in others)
                _TeamCard(
                  name: other.name,
                  caption: l10n.teamOfSix(other.memberIds.length),
                  pokemonIds: other.memberIds,
                  onTap: () => _battle(team, OwnTeamRival(other.id)),
                ),
            ],
          ),
        _Heading(
          title: l10n.battleHistory,
          action: history.isEmpty
              ? null
              : TextButton(
                  onPressed: _clearHistory,
                  style: TextButton.styleFrom(foregroundColor: _dim),
                  child: Text(l10n.battleClearHistory),
                ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: history.isEmpty
              ? Text(
                  l10n.battleHistoryEmpty,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: _dim),
                )
              : Column(
                  children: [
                    for (final entry in history) ...[
                      _HistoryRow(
                        entry: entry,
                        date: dates.format(entry.playedAt),
                        onTap: () =>
                            Navigator.of(context).push(BattleSceneScreen.replayRoute(entry)),
                        onRival: () =>
                            Navigator.of(context).push(RivalTeamScreen.route(entry.rival)),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

/// The user's team standing on an arena: its lead on the platform, the
/// team's name and every member below.
class _Hero extends StatelessWidget {
  const _Hero({required this.team});

  final Team team;

  static const _height = 270.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final top = MediaQuery.paddingOf(context).top;
    final arena = BattleArenas.forSeed('team-${team.id}');
    return SizedBox(
      height: top + _height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final scale = math.max(width / arena.size.width, (top + _height) / arena.size.height);
          final spot = arena.rivalSpot * scale;
          final feet = Offset(width * 0.74, top + _height * 0.66);
          return Stack(
            children: [
              Positioned(
                left: feet.dx - spot.dx,
                top: feet.dy - spot.dy,
                width: arena.size.width * scale,
                height: arena.size.height * scale,
                child: Image.asset(arena.asset, fit: BoxFit.fill, excludeFromSemantics: true),
              ),
              Positioned(
                left: feet.dx - 90,
                width: 180,
                top: top + 40,
                height: feet.dy - top - 40,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: BattleSprite(
                    pokemonId: team.memberIds.first,
                    back: false,
                    fallbackSize: 120,
                  ),
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        ArenaColors.wallTop.withValues(alpha: 0.9),
                        ArenaColors.wallTop.withValues(alpha: 0.35),
                        ArenaColors.wallTop.withValues(alpha: 0),
                      ],
                      stops: const [0, 0.5, 0.75],
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        ArenaColors.wallTop.withValues(alpha: 0.6),
                        ArenaColors.wallTop.withValues(alpha: 0),
                        ArenaColors.wallTop.withValues(alpha: 0),
                        ArenaColors.wallTop,
                      ],
                      stops: const [0, 0.3, 0.7, 1],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 20,
                right: 20,
                top: top + 12,
                child: Row(
                  children: [
                    const PopBackButton(dark: false),
                    const SizedBox(width: 14),
                    Text(
                      l10n.battleTitle,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 20,
                right: 20,
                bottom: 8,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.battleYourTeam,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: _dim,
                      ),
                    ),
                    SizedBox(
                      width: width * 0.62,
                      child: Transform(
                        transform: Matrix4.skewX(-0.14),
                        alignment: Alignment.centerLeft,
                        child: Text(
                          team.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1,
                            height: 1.05,
                            shadows: [
                              Shadow(color: Color(0x80000000), offset: Offset(2, 3), blurRadius: 4),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        for (final id in team.memberIds)
                          Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: BattleSpriteIcon(pokemonId: id, size: 44),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Wins, losses and draws.
class _Record extends StatelessWidget {
  const _Record({required this.tally});

  final BattleTally tally;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget stat(int value, String label, Color color) => Expanded(
      child: Column(
        children: [
          Text(
            context.formatInteger(value),
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: color, height: 1.1),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: _dim),
          ),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(22)),
      child: Row(
        children: [
          stat(tally.wins, l10n.battleWins, FxColors.hpHigh),
          stat(tally.losses, l10n.battleLosses, FxColors.hpLow),
          stat(tally.draws, l10n.battleDraws, PopColors.white),
        ],
      ),
    );
  }
}

/// The way into a battle with a friend's phone.
class _FriendCard extends StatelessWidget {
  const _FriendCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Material(
      color: PopColors.coral,
      borderRadius: BorderRadius.circular(28),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          children: [
            Positioned(
              right: -50,
              top: -40,
              child: Transform.rotate(
                angle: 0.4,
                child: BallOutline(size: 190, color: PopColors.white.withValues(alpha: 0.18)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 16, 20),
              child: Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: PopColors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(Icons.qr_code_2_rounded, color: PopColors.ink, size: 42),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Transform(
                          transform: Matrix4.skewX(-0.12),
                          alignment: Alignment.centerLeft,
                          child: Text(
                            l10n.battleQrTitle,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: PopColors.white,
                              letterSpacing: -0.5,
                              height: 1.1,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.battleQrSubtitle,
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.35,
                            fontWeight: FontWeight.w600,
                            color: PopColors.white.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: PopColors.white),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading({required this.title, this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 26, 12, 10),
    child: Row(
      children: [
        Expanded(
          child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        ),
        ?action,
      ],
    ),
  );
}

/// A row of cards that scrolls sideways.
class _Shelf extends StatelessWidget {
  const _Shelf({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 132,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: children.length,
      separatorBuilder: (_, _) => const SizedBox(width: 10),
      itemBuilder: (_, i) => children[i],
    ),
  );
}

/// A team to battle: its name and members, tapped to battle it.
class _TeamCard extends StatelessWidget {
  const _TeamCard({
    required this.name,
    required this.caption,
    required this.pokemonIds,
    required this.onTap,
    this.onDelete,
  });

  final String name;
  final String caption;
  final List<int> pokemonIds;

  final VoidCallback onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SizedBox(
      width: 232,
      child: Material(
        color: _panel,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 4, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: PopColors.white,
                            ),
                          ),
                          Text(
                            caption,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _dim,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (onDelete != null)
                      IconButton(
                        tooltip: l10n.battleDeleteRival,
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.close_rounded, size: 20, color: _dim),
                        onPressed: onDelete,
                      ),
                  ],
                ),
                const Spacer(),
                Wrap(
                  spacing: 2,
                  children: [
                    for (final id in pokemonIds) BattleSpriteIcon(pokemonId: id, size: 34),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One battle played: how it ended, against whom, and a way to watch it.
class _HistoryRow extends StatelessWidget {
  const _HistoryRow({
    required this.entry,
    required this.date,
    required this.onTap,
    required this.onRival,
  });

  final BattleHistoryEntry entry;
  final String date;
  final VoidCallback onTap;

  /// Opens the rival's team.
  final VoidCallback onRival;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (label, color) = switch (entry.outcome) {
      BattleOutcome.win => (l10n.battleWin, FxColors.hpHigh),
      BattleOutcome.loss => (l10n.battleDefeat, FxColors.hpLow),
      BattleOutcome.draw => (l10n.battleDrawResult, PopColors.muted),
    };
    return Material(
      color: _panel,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
          child: Row(
            children: [
              BattleSpriteIcon(pokemonId: entry.rival.pokemonIds.first, size: 44),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            label,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: PopColors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.battleHistoryVs(entry.rival.name),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: PopColors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${entry.mine.name} · ${l10n.battleTurns(entry.turns)} · $date',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _dim,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onRival,
                tooltip: l10n.battleRivalTeam,
                icon: const Icon(Icons.groups_rounded, color: _dim),
              ),
              Icon(
                Icons.play_circle_rounded,
                size: 32,
                color: PopColors.white,
                semanticLabel: l10n.battleReplay,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A secondary action on the dark menu.
class _GhostButton extends StatelessWidget {
  const _GhostButton({required this.label, required this.icon, required this.onPressed});

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: onPressed,
    icon: Icon(icon, size: 20),
    label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    style: OutlinedButton.styleFrom(
      foregroundColor: PopColors.white,
      side: BorderSide(color: PopColors.white.withValues(alpha: 0.35), width: 1.5),
      minimumSize: const Size.fromHeight(48),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      shape: const StadiumBorder(),
      textStyle: const TextStyle(
        fontFamily: AppTheme.fontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}

/// A team's name and members, for the team picker (on a light sheet).
class _TeamLabel extends StatelessWidget {
  const _TeamLabel({required this.team});

  final Team team;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(team.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
      const SizedBox(height: 4),
      Wrap(
        spacing: 2,
        children: [for (final id in team.memberIds) BattleSpriteIcon(pokemonId: id, size: 32)],
      ),
    ],
  );
}
