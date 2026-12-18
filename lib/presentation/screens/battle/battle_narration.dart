import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:pokedex/domain/battle/battle_log.dart';
import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/presentation/formatters.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/screens/battle/battle_widgets.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';

/// Side colors: the user's team and the rival.
const battleMyColor = PopColors.coral;
const battleRivalColor = Color(0xFF4F7DF0);

/// Who is who in a battle being shown: the Pokémon on each side (by team
/// slot), the team names, and which side is the user's.
@immutable
class BattleCast {
  const BattleCast({
    required this.members,
    required this.teamNames,
    required this.mySide,
    this.airborne = const {},
  });

  /// `p1`/`p2` -> catalog entries in slot order.
  final Map<String, List<PokemonSummary>> members;

  /// `p1`/`p2` -> team name.
  final Map<String, String> teamNames;

  final String mySide;

  /// `p1`/`p2` -> whether each member flies or levitates (by slot).
  final Map<String, List<bool>> airborne;

  bool isAirborne(BattleActor actor) => airborne[actor.side]?.elementAtOrNull(actor.slot) ?? false;

  Color colorOf(String? side) => switch (side) {
    null => PopColors.muted,
    _ when side == mySide => battleMyColor,
    _ => battleRivalColor,
  };

  PokemonSummary? summaryOf(BattleActor actor) => members[actor.side]?.elementAtOrNull(actor.slot);

  String nameOf(BattleActor actor) {
    final summary = summaryOf(actor);
    return summary == null ? '?' : Formatters.displayName(summary.name);
  }
}

/// One line of commentary for an event, or `null` for events that are only
/// shown (a new turn) or not shown at all.
String? battleNarration(BuildContext context, WidgetRef ref, BattleEvent event, BattleCast cast) {
  final l10n = context.l10n;
  String name(BattleActor actor) => cast.nameOf(actor);
  String percent(double value) => context.formatPercent(value.abs(), decimals: 0);
  String move(String english) => MoveName.of(ref, context, english);
  String item(String english) => ItemName.of(ref, context, english);
  String team(String side) => cast.teamNames[side] ?? '';

  // What caused damage or healing that didn't come from a move: an item,
  // an ability, hazards, weather, status… `null` when it can't be named.
  String? cause(String? source) {
    if (source == null) return null;
    if (source.startsWith('item: ')) return item(source.substring(6));
    if (source.startsWith('ability: ')) return AbilityName.of(ref, context, source.substring(9));
    if (source.startsWith('move: ')) return move(source.substring(6));
    return switch (source) {
      'Recoil' => l10n.battleCauseRecoil,
      'psn' || 'tox' => l10n.battleCausePoison,
      'brn' => l10n.battleCauseBurn,
      'confusion' => l10n.battleCauseConfusion,
      'drain' => l10n.battleCauseDrain,
      // Hazards, weather, Leech Seed, Curse, crash damage: named by a move.
      _ when source.isNotEmpty && source[0] == source[0].toUpperCase() => move(source),
      _ => null,
    };
  }

  return switch (event) {
    SwitchEvent(:final actor) => l10n.battleLogSwitch(
      cast.teamNames[actor.side] ?? '',
      name(actor),
    ),
    MoveEvent(:final actor, :final move) => l10n.battleLogMove(
      name(actor),
      MoveName.of(ref, context, move),
    ),
    HpEvent(:final actor, :final change, :final source) when change < 0 => switch (cause(source)) {
      final by? => l10n.battleLogDamageFrom(name(actor), percent(change), by),
      null => l10n.battleLogDamage(name(actor), percent(change)),
    },
    HpEvent(:final actor, :final change, :final source) when change > 0 => switch (cause(source)) {
      final by? => l10n.battleLogHealFrom(name(actor), percent(change), by),
      null => l10n.battleLogHeal(name(actor), percent(change)),
    },
    EffectivenessEvent(:final actor, :final effectiveness) => switch (effectiveness) {
      Effectiveness.superEffective => l10n.battleLogSuper,
      Effectiveness.resisted => l10n.battleLogResisted,
      Effectiveness.immune => l10n.battleLogImmune(name(actor)),
    },
    CritEvent() => l10n.battleLogCrit,
    MissEvent(:final actor) => l10n.battleLogMiss(name(actor)),
    FaintEvent(:final actor) => l10n.battleLogFaint(name(actor)),
    StatusEvent(:final actor, :final status) => switch (status) {
      'brn' => l10n.battleLogBurn(name(actor)),
      'par' => l10n.battleLogParalysis(name(actor)),
      'slp' => l10n.battleLogSleep(name(actor)),
      'frz' => l10n.battleLogFreeze(name(actor)),
      'tox' => l10n.battleLogToxic(name(actor)),
      _ => l10n.battleLogPoison(name(actor)),
    },
    BoostEvent(:final actor, :final stat, :final stages) =>
      stages > 0
          ? l10n.battleLogStatUp(name(actor), l10n.battleStatName(stat))
          : l10n.battleLogStatDown(name(actor), l10n.battleStatName(stat)),
    MegaEvent(:final actor) => l10n.battleLogMega(name(actor)),
    CantEvent(:final actor, :final reason) => switch (reason) {
      'slp' => l10n.battleLogCantSleep(name(actor)),
      'frz' => l10n.battleLogCantFreeze(name(actor)),
      'par' => l10n.battleLogCantParalysis(name(actor)),
      'flinch' => l10n.battleLogFlinch(name(actor)),
      'recharge' => l10n.battleLogRecharge(name(actor)),
      _ => l10n.battleLogCant(name(actor)),
    },
    WeatherEvent(:final weather) => switch (weather) {
      BattleWeather.rain => l10n.battleLogRain,
      BattleWeather.sun => l10n.battleLogSun,
      BattleWeather.sand => l10n.battleLogSand,
      BattleWeather.snow => l10n.battleLogSnow,
      null => l10n.battleLogWeatherEnd,
    },
    VolatileEvent(:final actor, :final effect, :final started) => switch ((effect, started)) {
      ('yawn', true) => l10n.battleLogDrowsy(name(actor)),
      ('curse', true) => l10n.battleLogCursed(name(actor)),
      ('confusion', true) => l10n.battleLogConfused(name(actor)),
      ('confusion', false) => l10n.battleLogConfusionEnd(name(actor)),
      ('substitute', true) => l10n.battleLogSubstitute(name(actor)),
      ('substitute', false) => l10n.battleLogSubstituteEnd(name(actor)),
      ('taunt', true) => l10n.battleLogTaunt(name(actor)),
      ('taunt', false) => l10n.battleLogTauntEnd(name(actor)),
      ('encore', true) => l10n.battleLogEncore(name(actor)),
      ('encore', false) => l10n.battleLogEncoreEnd(name(actor)),
      ('leechseed', true) => l10n.battleLogSeeded(name(actor)),
      ('leechseed', false) => l10n.battleLogSeedEnd(name(actor)),
      _ => null,
    },
    SideConditionEvent(:final side, move: final condition, :final started) =>
      started
          ? l10n.battleLogSideStart(move(condition), team(side))
          : l10n.battleLogSideEnd(move(condition), team(side)),
    FieldEvent(move: final condition, :final started) =>
      started ? l10n.battleLogFieldStart(move(condition)) : l10n.battleLogFieldEnd(move(condition)),
    ChargeEvent(:final actor, move: final charged) => l10n.battleLogCharge(
      name(actor),
      move(charged),
    ),
    ItemEvent(:final actor, item: final held, :final change) => switch (change) {
      ItemChange.used => l10n.battleLogItemUsed(name(actor), item(held)),
      ItemChange.eaten => l10n.battleLogItemEaten(name(actor), item(held)),
      ItemChange.lost => l10n.battleLogItemLost(name(actor), item(held)),
      ItemChange.obtained => l10n.battleLogItemObtained(name(actor), item(held)),
    },
    AbilityEvent(:final actor, :final ability) => l10n.battleLogAbility(
      name(actor),
      AbilityName.of(ref, context, ability),
    ),
    ProtectEvent(:final actor, :final blocked) =>
      blocked ? l10n.battleLogProtected(name(actor)) : l10n.battleLogProtect(name(actor)),
    SubstituteHitEvent(:final actor) => l10n.battleLogSubstituteHit(name(actor)),
    FailEvent() => l10n.battleLogFail,
    HitCountEvent(:final hits) => l10n.battleLogHitCount(hits),
    ClearBoostsEvent() => l10n.battleLogClearBoosts,
    WinEvent(:final side) =>
      side == null ? l10n.battleLogDraw : l10n.battleLogWin(cast.teamNames[side] ?? ''),
    _ => null,
  };
}

/// The side an event is about, for its color.
String? battleEventSide(BattleEvent event) => switch (event) {
  SwitchEvent(:final actor) ||
  MoveEvent(:final actor) ||
  HpEvent(:final actor) ||
  EffectivenessEvent(:final actor) ||
  CritEvent(:final actor) ||
  MissEvent(:final actor) ||
  FaintEvent(:final actor) ||
  StatusEvent(:final actor) ||
  BoostEvent(:final actor) ||
  MegaEvent(:final actor) ||
  FormChangeEvent(:final actor) ||
  CantEvent(:final actor) ||
  VolatileEvent(:final actor) ||
  ChargeEvent(:final actor) ||
  ItemEvent(:final actor) ||
  AbilityEvent(:final actor) ||
  ProtectEvent(:final actor) ||
  SubstituteHitEvent(:final actor) ||
  FailEvent(:final actor) ||
  HitCountEvent(:final actor) => actor.side,
  SideConditionEvent(:final side) => side,
  WinEvent(:final side) => side,
  _ => null,
};

/// The whole battle as plain text, event by event, for exporting: a short
/// header (teams, date, result), both line-ups, then every turn. Each line
/// names the team it is about, so mirror matches still read.
String battleLogText(
  BuildContext context,
  WidgetRef ref, {
  required List<BattleEvent> events,
  required BattleCast cast,
  required int turns,
  required String? winner,
  DateTime? date,
}) {
  final l10n = context.l10n;
  final mine = cast.mySide;
  final rival = mine == 'p1' ? 'p2' : 'p1';
  String team(String side) => cast.teamNames[side] ?? side;
  final when = DateFormat.yMMMd(context.languageCode).add_Hm().format(date ?? DateTime.now());
  final out = StringBuffer()
    ..writeln(l10n.battleExportHeading)
    ..writeln(l10n.battleVersus(team(mine), team(rival)))
    ..writeln(l10n.battleExportDate(when))
    ..writeln(
      winner == null ? l10n.battleExportDraw(turns) : l10n.battleExportResult(team(winner), turns),
    )
    ..writeln()
    ..writeln(l10n.battleExportTeams);
  for (final side in [mine, rival]) {
    final names = [
      for (final m in cast.members[side] ?? const <PokemonSummary>[])
        Formatters.displayName(m.name),
    ];
    out.writeln('${team(side)}: ${names.join(', ')}');
  }
  for (final event in events) {
    if (event is TurnEvent) {
      out
        ..writeln()
        ..writeln(l10n.battleLogTurn(event.turn));
      continue;
    }
    final text = battleNarration(context, ref, event, cast);
    if (text == null) continue;
    final side = battleEventSide(event);
    out.writeln(side == null || event is WinEvent ? '- $text' : '- [${team(side)}] $text');
  }
  return out.toString();
}

/// The whole battle in writing, grouped by turn.
class BattleLogList extends ConsumerWidget {
  const BattleLogList({super.key, required this.events, required this.cast});

  final List<BattleEvent> events;
  final BattleCast cast;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final children = <Widget>[];
    for (final event in events) {
      if (event is TurnEvent) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(top: 14, bottom: 4),
            child: Text(
              l10n.battleLogTurn(event.turn),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: PopColors.subtle,
              ),
            ),
          ),
        );
        continue;
      }
      final text = battleNarration(context, ref, event, cast);
      if (text == null) continue;
      final strong =
          event is SwitchEvent || event is MoveEvent || event is FaintEvent || event is WinEvent;
      children.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.only(top: 6, right: 10),
                decoration: BoxDecoration(
                  color: cast.colorOf(battleEventSide(event)),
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
        ),
      );
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: children);
  }
}
