import 'package:flutter/foundation.dart';

import 'package:pokedex/domain/battle/battle_set.dart';

/// A Pokémon in the log: which side and which team slot.
@immutable
class BattleActor {
  const BattleActor({required this.side, required this.slot});

  /// `p1` or `p2`.
  final String side;

  /// Index in the team the side brought.
  final int slot;

  /// Parses `p1a: M3` (the engine names members by slot).
  static BattleActor? parse(String text) {
    final side = text.length >= 2 ? text.substring(0, 2) : '';
    final slot = BattleTeam.slotOf(text);
    if ((side != 'p1' && side != 'p2') || slot == null) return null;
    return BattleActor(side: side, slot: slot);
  }

  @override
  bool operator ==(Object other) =>
      other is BattleActor && other.side == side && other.slot == slot;

  @override
  int get hashCode => Object.hash(side, slot);
}

/// One thing that happened in a battle, in the order it happened.
sealed class BattleEvent {
  const BattleEvent();
}

class TurnEvent extends BattleEvent {
  const TurnEvent(this.turn);

  final int turn;
}

class SwitchEvent extends BattleEvent {
  const SwitchEvent(this.actor, this.hp);

  final BattleActor actor;

  /// HP after entering, 0–1.
  final double hp;
}

class MoveEvent extends BattleEvent {
  const MoveEvent(this.actor, this.move, this.target);

  final BattleActor actor;

  /// English move name as the engine writes it, e.g. `Flamethrower`.
  final String move;
  final BattleActor? target;
}

class HpEvent extends BattleEvent {
  const HpEvent(this.actor, {required this.hp, required this.change, this.source});

  final BattleActor actor;

  /// HP after the change, 0–1.
  final double hp;

  /// Signed change, -1–1 (negative is damage).
  final double change;

  /// What caused it when not a move, e.g. `item: Leftovers`, `psn`.
  final String? source;
}

enum Effectiveness { superEffective, resisted, immune }

class EffectivenessEvent extends BattleEvent {
  const EffectivenessEvent(this.actor, this.effectiveness);

  final BattleActor actor;
  final Effectiveness effectiveness;
}

class CritEvent extends BattleEvent {
  const CritEvent(this.actor);

  final BattleActor actor;
}

class MissEvent extends BattleEvent {
  const MissEvent(this.actor, this.target);

  final BattleActor actor;
  final BattleActor? target;
}

class FaintEvent extends BattleEvent {
  const FaintEvent(this.actor);

  final BattleActor actor;
}

class StatusEvent extends BattleEvent {
  const StatusEvent(this.actor, this.status);

  final BattleActor actor;

  /// `brn`, `par`, `slp`, `frz`, `psn` or `tox`.
  final String status;
}

class BoostEvent extends BattleEvent {
  const BoostEvent(this.actor, this.stat, this.stages);

  final BattleActor actor;

  /// Engine stat key: `atk`, `def`, `spa`, `spd`, `spe`, `accuracy`, `evasion`.
  final String stat;

  /// Signed number of stages.
  final int stages;
}

class WinEvent extends BattleEvent {
  const WinEvent(this.side);

  /// `p1`, `p2`, or `null` for a draw.
  final String? side;
}

/// Reads the engine's log (Showdown protocol) into [BattleEvent]s. Lines the
/// app doesn't show yet are skipped.
abstract final class BattleLog {
  static List<BattleEvent> parse(String log) {
    final events = <BattleEvent>[];
    final hp = <BattleActor, double>{};
    final lines = log.split('\n');
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      // Lines after `|split|pN` come twice: exact HP for that player, then
      // the public percentage. Keep the public one.
      if (line.startsWith('|split|')) {
        i++;
        continue;
      }
      final parts = line.split('|');
      if (parts.length < 2) continue;
      final args = parts.sublist(2);
      final event = _event(parts[1], args, hp);
      if (event != null) events.add(event);
    }
    return events;
  }

  static BattleEvent? _event(String type, List<String> args, Map<BattleActor, double> hp) {
    BattleActor? actor() => args.isEmpty ? null : BattleActor.parse(args[0]);
    switch (type) {
      case 'turn':
        return TurnEvent(int.tryParse(args.firstOrNull ?? '') ?? 0);
      case 'switch' || 'drag':
        final who = actor();
        if (who == null || args.length < 3) return null;
        final value = _hp(args[2]);
        hp[who] = value;
        return SwitchEvent(who, value);
      case 'move':
        final who = actor();
        if (who == null || args.length < 2) return null;
        return MoveEvent(who, args[1], args.length > 2 ? BattleActor.parse(args[2]) : null);
      case '-damage' || '-heal' || '-sethp':
        final who = actor();
        if (who == null || args.length < 2) return null;
        final value = _hp(args[1]);
        final before = hp[who] ?? 1;
        hp[who] = value;
        final source = args.length > 2 && args[2].startsWith('[from] ')
            ? args[2].substring('[from] '.length)
            : null;
        return HpEvent(who, hp: value, change: value - before, source: source);
      case '-supereffective':
        final who = actor();
        return who == null ? null : EffectivenessEvent(who, Effectiveness.superEffective);
      case '-resisted':
        final who = actor();
        return who == null ? null : EffectivenessEvent(who, Effectiveness.resisted);
      case '-immune':
        final who = actor();
        return who == null ? null : EffectivenessEvent(who, Effectiveness.immune);
      case '-crit':
        final who = actor();
        return who == null ? null : CritEvent(who);
      case '-miss':
        final who = actor();
        if (who == null) return null;
        return MissEvent(who, args.length > 1 ? BattleActor.parse(args[1]) : null);
      case 'faint':
        final who = actor();
        if (who == null) return null;
        hp[who] = 0;
        return FaintEvent(who);
      case '-status':
        final who = actor();
        return who == null || args.length < 2 ? null : StatusEvent(who, args[1]);
      case '-boost' || '-unboost':
        final who = actor();
        if (who == null || args.length < 3) return null;
        final stages = int.tryParse(args[2]) ?? 0;
        if (stages == 0) return null;
        return BoostEvent(who, args[1], type == '-boost' ? stages : -stages);
      case 'win':
        final side = args.firstOrNull;
        return WinEvent(side == 'p1' || side == 'p2' ? side : null);
      case 'tie':
        return const WinEvent(null);
    }
    return null;
  }

  /// `45/100`, `0 fnt`, `100/100 par` -> 0.45, 0, 1.
  static double _hp(String text) {
    final value = text.split(' ').first;
    if (value == '0') return 0;
    final parts = value.split('/');
    if (parts.length != 2) return 0;
    final current = double.tryParse(parts[0]) ?? 0;
    final max = double.tryParse(parts[1]) ?? 1;
    return max == 0 ? 0 : (current / max).clamp(0, 1);
  }
}
