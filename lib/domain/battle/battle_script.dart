import 'package:pokedex/domain/battle/battle_log.dart';

/// How a battle plays back on screen: the events worth showing, how long each
/// one takes at normal speed, and the state of the field after each one.
class BattleScript {
  BattleScript(Iterable<BattleEvent> events)
    : events = List.unmodifiable(_hitFirst(events.where((e) => durationOf(e) > Duration.zero)));

  /// The engine announces "super effective" or a critical hit before the
  /// damage; on screen the hit lands first and the message follows, as in
  /// the games.
  static List<BattleEvent> _hitFirst(Iterable<BattleEvent> events) {
    final out = <BattleEvent>[];
    final held = <BattleEvent>[];
    BattleActor? heldFor;
    for (final event in events) {
      switch (event) {
        case CritEvent(:final actor) ||
                EffectivenessEvent(
                  :final actor,
                  effectiveness: Effectiveness.superEffective || Effectiveness.resisted,
                )
            when heldFor == null || heldFor == actor:
          held.add(event);
          heldFor = actor;
          continue;
        case HpEvent(:final actor, :final change) when change < 0 && actor == heldFor:
          out
            ..add(event)
            ..addAll(held);
        default:
          out
            ..addAll(held)
            ..add(event);
      }
      held.clear();
      heldFor = null;
    }
    return out..addAll(held);
  }

  /// Whether the hit at [index] is followed by its "super effective",
  /// "not very effective" or critical-hit message.
  Effectiveness? effectivenessAfter(int index) {
    for (var i = index + 1; i < events.length && i <= index + 2; i++) {
      final next = events[i];
      if (next is EffectivenessEvent) return next.effectiveness;
      if (next is! CritEvent) break;
    }
    return null;
  }

  bool critAfter(int index) {
    for (var i = index + 1; i < events.length && i <= index + 2; i++) {
      final next = events[i];
      if (next is CritEvent) return true;
      if (next is! EffectivenessEvent) break;
    }
    return false;
  }

  final List<BattleEvent> events;

  int get length => events.length;

  /// Time an event stays on screen at x1.
  static Duration durationOf(BattleEvent event) => Duration(
    milliseconds: switch (event) {
      TurnEvent() => 500,
      SwitchEvent() => 1250,
      MoveEvent() => 1000,
      HpEvent(:final change) when change.abs() < 0.005 => 0,
      HpEvent(:final change) => change < 0 ? 800 : 700,
      EffectivenessEvent(:final effectiveness) => effectiveness == Effectiveness.immune ? 950 : 750,
      CritEvent() => 750,
      MissEvent() => 850,
      FaintEvent() => 1400,
      StatusEvent() => 950,
      CureStatusEvent() => 350,
      BoostEvent() => 750,
      MegaEvent() => 1600,
      FormChangeEvent() => 450,
      CantEvent() => 950,
      WeatherEvent() => 1100,
      VolatileEvent() => 950,
      SideConditionEvent() => 1000,
      FieldEvent() => 1000,
      ChargeEvent() => 950,
      ItemEvent() => 850,
      AbilityEvent() => 900,
      ProtectEvent() => 800,
      SubstituteHitEvent() => 700,
      FailEvent() => 800,
      HitCountEvent() => 700,
      ClearBoostsEvent() => 850,
      WinEvent() => 1800,
    },
  );

  /// The field after the first [count] events.
  BattleField fieldAfter(int count) {
    final field = BattleField();
    for (final event in events.take(count)) {
      field.apply(event);
    }
    return field;
  }
}

/// One Pokémon as the scene shows it.
class MonView {
  MonView({required this.slot});

  final int slot;
  double hp = 1;

  /// `brn`, `par`, `slp`, `frz`, `psn`, `tox` or `null`.
  String? status;
  bool fainted = false;

  /// API name of the form it changed into (a Mega), if any.
  String? form;

  MonView copy() => MonView(slot: slot)
    ..hp = hp
    ..status = status
    ..fainted = fainted
    ..form = form;
}

/// One side of the field.
class SideView {
  SideView();

  /// Slot of the Pokémon in battle, `null` before the first switch.
  int? active;
  final mons = <int, MonView>{};

  /// Stat stages of the active Pokémon (cleared when it leaves).
  final boosts = <String, int>{};

  MonView mon(int slot) => mons.putIfAbsent(slot, () => MonView(slot: slot));

  MonView? get activeMon => active == null ? null : mons[active];

  int get faintedCount => mons.values.where((m) => m.fainted).length;

  SideView copy() {
    final side = SideView()..active = active;
    for (final entry in mons.entries) {
      side.mons[entry.key] = entry.value.copy();
    }
    side.boosts.addAll(boosts);
    return side;
  }
}

/// Everything on the field at one moment of the battle.
class BattleField {
  BattleField();

  final sides = {'p1': SideView(), 'p2': SideView()};
  BattleWeather? weather;
  int turn = 0;

  /// Set once the battle ends: `p1`, `p2`, or `null` with [over] for a draw.
  String? winner;
  bool over = false;

  SideView side(String side) => sides[side]!;

  void apply(BattleEvent event) {
    switch (event) {
      case TurnEvent(:final turn):
        this.turn = turn;
      case SwitchEvent(:final actor, :final hp):
        final side = this.side(actor.side)
          ..active = actor.slot
          ..boosts.clear();
        side.mon(actor.slot).hp = hp;
      case HpEvent(:final actor, :final hp):
        side(actor.side).mon(actor.slot).hp = hp;
      case FaintEvent(:final actor):
        side(actor.side).mon(actor.slot)
          ..hp = 0
          ..fainted = true;
      case StatusEvent(:final actor, :final status):
        side(actor.side).mon(actor.slot).status = status;
      case CureStatusEvent(:final actor):
        side(actor.side).mon(actor.slot).status = null;
      case BoostEvent(:final actor, :final stat, :final stages):
        final side = this.side(actor.side);
        if (side.active == actor.slot) {
          side.boosts[stat] = ((side.boosts[stat] ?? 0) + stages).clamp(-6, 6);
        }
      case FormChangeEvent(:final actor, :final pokeApiName):
        side(actor.side).mon(actor.slot).form = pokeApiName;
      case WeatherEvent(:final weather):
        this.weather = weather;
      case ClearBoostsEvent():
        for (final side in sides.values) {
          side.boosts.clear();
        }
      case WinEvent(:final side):
        winner = side;
        over = true;
      default:
        break;
    }
  }

  BattleField copy() {
    final field = BattleField()
      ..weather = weather
      ..turn = turn
      ..winner = winner
      ..over = over;
    for (final entry in sides.entries) {
      field.sides[entry.key] = entry.value.copy();
    }
    return field;
  }
}
