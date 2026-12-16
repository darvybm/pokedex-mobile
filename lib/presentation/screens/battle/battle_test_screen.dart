import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/domain/battle/battle_engine.dart';
import 'package:pokedex/domain/battle/battle_log.dart';
import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/domain/team.dart';
import 'package:pokedex/presentation/formatters.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/battle_providers.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/presentation/providers/team_providers.dart';
import 'package:pokedex/presentation/screens/battle/battle_widgets.dart';
import 'package:pokedex/presentation/screens/teams/team_widgets.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/pokeball_loader.dart';
import 'package:pokedex/presentation/widgets/pop.dart';
import 'package:pokedex/presentation/widgets/state_views.dart';

/// Side colors in the log: the user's team and the rival.
const _p1Color = PopColors.coral;
const _p2Color = Color(0xFF4F7DF0);

/// Simulates a battle between a team and another of the user's teams. Shows
/// the result and a written account of the battle; the animated scene comes
/// later on top of the same log.
class BattleTestScreen extends ConsumerStatefulWidget {
  const BattleTestScreen({super.key, required this.teamId});

  final int teamId;

  static Future<void> open(BuildContext context, {required int teamId}) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => BattleTestScreen(teamId: teamId)));

  @override
  ConsumerState<BattleTestScreen> createState() => _BattleTestScreenState();
}

class _BattleTestScreenState extends ConsumerState<BattleTestScreen> {
  int? _rivalId;
  int _round = 0;

  @override
  void initState() {
    super.initState();
    // Start loading the engine while the user picks a rival.
    ref.read(battleEngineProvider).warmUp().ignore();
  }

  @override
  Widget build(BuildContext context) {
    final teams = ref.watch(teamsProvider).value;
    final team = teams?.byId(widget.teamId);
    final rival = _rivalId == null ? null : teams?.byId(_rivalId!);

    return Scaffold(
      body: SafeArea(
        child: team == null
            ? const LoadingView()
            : rival == null
            ? _RivalPicker(
                team: team,
                rivals: [
                  for (final t in teams!.teams)
                    if (t.id != team.id && t.memberIds.isNotEmpty) t,
                ],
                onPick: (t) => setState(() {
                  _rivalId = t.id;
                  _round = 0;
                }),
              )
            : _BattleView(
                team: team,
                rival: rival,
                round: _round,
                onAgain: () => setState(() => _round++),
                onChangeRival: () => setState(() => _rivalId = null),
              ),
      ),
    );
  }
}

class _RivalPicker extends StatelessWidget {
  const _RivalPicker({required this.team, required this.rivals, required this.onPick});

  final Team team;
  final List<Team> rivals;
  final ValueChanged<Team> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        ScreenHeader(title: l10n.battleTest, subtitle: l10n.battlePickOpponent),
        const SizedBox(height: 16),
        if (rivals.isEmpty)
          NoticeCard(message: l10n.battleNoOpponents)
        else
          for (final rival in rivals) ...[
            _TeamRow(team: rival, onTap: () => onPick(rival)),
            const SizedBox(height: 10),
          ],
      ],
    );
  }
}

class _TeamRow extends ConsumerWidget {
  const _TeamRow({required this.team, required this.onTap});

  final Team team;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final members =
        ref.watch(pokemonSummariesProvider(PokemonIds(team.memberIds))).value ?? const [];
    return Material(
      color: PopColors.surface,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      team.name,
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: [
                        for (final m in members) PokemonAvatar(id: m.id, types: m.types, size: 36),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}

class _BattleView extends ConsumerWidget {
  const _BattleView({
    required this.team,
    required this.rival,
    required this.round,
    required this.onAgain,
    required this.onChangeRival,
  });

  final Team team;
  final Team rival;
  final int round;
  final VoidCallback onAgain;
  final VoidCallback onChangeRival;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final key = (p1TeamId: team.id, p2TeamId: rival.id, round: round);
    final battle = ref.watch(battleProvider(key));
    final p1 = ref.watch(pokemonSummariesProvider(PokemonIds(team.memberIds))).value;
    final p2 = ref.watch(pokemonSummariesProvider(PokemonIds(rival.memberIds))).value;

    return switch ((battle, p1, p2)) {
      (AsyncData(:final value), final p1?, final p2?) => _Result(
        record: value,
        team: team,
        rival: rival,
        members: {'p1': p1, 'p2': p2},
        onAgain: onAgain,
        onChangeRival: onChangeRival,
      ),
      (AsyncError(:final error), _, _) => MessageView(
        message: error is BattleEngineException ? l10n.battleFailed : l10n.failureMessage(error),
        actionLabel: l10n.retry,
        onAction: () => ref.invalidate(battleProvider(key)),
      ),
      _ => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const PokeballLoader(size: 64),
            const SizedBox(height: 18),
            Text(
              l10n.battlePreparing,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.battleVersus(team.name, rival.name),
              style: const TextStyle(fontWeight: FontWeight.w600, color: PopColors.muted),
            ),
          ],
        ),
      ),
    };
  }
}

class _Result extends StatelessWidget {
  const _Result({
    required this.record,
    required this.team,
    required this.rival,
    required this.members,
    required this.onAgain,
    required this.onChangeRival,
  });

  final BattleRecord record;
  final Team team;
  final Team rival;
  final Map<String, List<PokemonSummary>> members;
  final VoidCallback onAgain;
  final VoidCallback onChangeRival;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final events = BattleLog.parse(record.log);
    final fainted = {
      for (final side in const ['p1', 'p2'])
        side: events.whereType<FaintEvent>().where((e) => e.actor.side == side).length,
    };
    final winner = record.winner;
    final winnerTeam = winner == 'p1' ? team : (winner == 'p2' ? rival : null);
    final winnerColor = winner == 'p1' ? _p1Color : _p2Color;

    // Group the narration by turn.
    final turns = <(int, List<BattleEvent>)>[(0, [])];
    for (final event in events) {
      if (event is TurnEvent) {
        turns.add((event.turn, []));
      } else {
        turns.last.$2.add(event);
      }
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        ScreenHeader(title: l10n.battleTitle, subtitle: l10n.battleVersus(team.name, rival.name)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: winnerTeam == null ? PopColors.surface : winnerColor,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                winnerTeam == null ? l10n.battleDrawResult : l10n.battleWinner(winnerTeam.name),
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.6,
                  color: winnerTeam == null ? PopColors.ink : PopColors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                [
                  l10n.battleTurns(record.turns),
                  if (winner != null)
                    l10n.battleRemaining(members[winner]!.length - (fainted[winner] ?? 0)),
                ].join(' · '),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: winnerTeam == null
                      ? PopColors.body
                      : PopColors.white.withValues(alpha: 0.9),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: PopButton(label: l10n.battleAgain, onPressed: onAgain),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: PopButton(
                label: l10n.battlePickOpponent,
                light: true,
                onPressed: onChangeRival,
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        SectionTitle(title: l10n.battleLogTitle, fontSize: 17),
        const SizedBox(height: 8),
        for (final (turn, turnEvents) in turns)
          if (turnEvents.isNotEmpty) ...[
            if (turn > 0)
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 4),
                child: Text(
                  l10n.battleLogTurn(turn),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: PopColors.subtle,
                  ),
                ),
              ),
            for (final event in turnEvents)
              _LogLine(event: event, members: members, teams: {'p1': team, 'p2': rival}),
          ],
      ],
    );
  }
}

class _LogLine extends ConsumerWidget {
  const _LogLine({required this.event, required this.members, required this.teams});

  final BattleEvent event;
  final Map<String, List<PokemonSummary>> members;
  final Map<String, Team> teams;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    String name(BattleActor actor) {
      final list = members[actor.side]!;
      return actor.slot < list.length ? Formatters.displayName(list[actor.slot].name) : '?';
    }

    String percent(double value) => context.formatPercent(value.abs(), decimals: 0);

    final (side, text, strong) = switch (event) {
      SwitchEvent(:final actor) => (
        actor.side,
        l10n.battleLogSwitch(teams[actor.side]!.name, name(actor)),
        true,
      ),
      MoveEvent(:final actor, :final move) => (
        actor.side,
        l10n.battleLogMove(name(actor), MoveName.of(ref, context, move)),
        true,
      ),
      HpEvent(:final actor, :final change) when change < 0 => (
        actor.side,
        l10n.battleLogDamage(name(actor), percent(change)),
        false,
      ),
      HpEvent(:final actor, :final change) when change > 0 => (
        actor.side,
        l10n.battleLogHeal(name(actor), percent(change)),
        false,
      ),
      EffectivenessEvent(:final actor, :final effectiveness) => (
        actor.side,
        switch (effectiveness) {
          Effectiveness.superEffective => l10n.battleLogSuper,
          Effectiveness.resisted => l10n.battleLogResisted,
          Effectiveness.immune => l10n.battleLogImmune(name(actor)),
        },
        false,
      ),
      CritEvent(:final actor) => (actor.side, l10n.battleLogCrit, false),
      MissEvent(:final actor) => (actor.side, l10n.battleLogMiss(name(actor)), false),
      FaintEvent(:final actor) => (actor.side, l10n.battleLogFaint(name(actor)), true),
      StatusEvent(:final actor, :final status) => (
        actor.side,
        switch (status) {
          'brn' => l10n.battleLogBurn(name(actor)),
          'par' => l10n.battleLogParalysis(name(actor)),
          'slp' => l10n.battleLogSleep(name(actor)),
          'frz' => l10n.battleLogFreeze(name(actor)),
          'tox' => l10n.battleLogToxic(name(actor)),
          _ => l10n.battleLogPoison(name(actor)),
        },
        false,
      ),
      BoostEvent(:final actor, :final stat, :final stages) => (
        actor.side,
        stages > 0
            ? l10n.battleLogStatUp(name(actor), l10n.battleStatName(stat))
            : l10n.battleLogStatDown(name(actor), l10n.battleStatName(stat)),
        false,
      ),
      WinEvent(:final side) => (
        side,
        side == null ? l10n.battleLogDraw : l10n.battleLogWin(teams[side]!.name),
        true,
      ),
      _ => (null, null, false),
    };
    if (text == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(top: 6, right: 10),
            decoration: BoxDecoration(
              color: switch (side) {
                'p1' => _p1Color,
                'p2' => _p2Color,
                _ => PopColors.muted,
              },
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                height: 1.35,
                fontWeight: strong ? FontWeight.w700 : FontWeight.w500,
                color: strong ? PopColors.ink : PopColors.body,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
