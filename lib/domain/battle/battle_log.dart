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

/// A Pokémon's status condition was cured.
class CureStatusEvent extends BattleEvent {
  const CureStatusEvent(this.actor);

  final BattleActor actor;
}

/// A Pokémon Mega Evolved (or underwent Primal Reversion).
class MegaEvent extends BattleEvent {
  const MegaEvent(this.actor);

  final BattleActor actor;
}

/// A Pokémon changed form for the rest of the battle, e.g. into its Mega.
class FormChangeEvent extends BattleEvent {
  const FormChangeEvent(this.actor, this.species);

  final BattleActor actor;

  /// Showdown species name, e.g. `Charizard-Mega-X`.
  final String species;

  /// The PokeAPI-style name: `charizard-mega-x`.
  String get pokeApiName => species.toLowerCase().replaceAll(RegExp(r'[^a-z0-9-]'), '');
}

/// A Pokémon couldn't move this turn.
class CantEvent extends BattleEvent {
  const CantEvent(this.actor, this.reason);

  final BattleActor actor;

  /// `par`, `slp`, `frz`, `flinch`, `recharge`…
  final String reason;
}

enum BattleWeather { rain, sun, sand, snow }

/// The weather started (`weather` set) or ended (`null`).
class WeatherEvent extends BattleEvent {
  const WeatherEvent(this.weather);

  final BattleWeather? weather;
}

/// A lasting effect started or ended on a Pokémon.
class VolatileEvent extends BattleEvent {
  const VolatileEvent(this.actor, this.effect, {required this.started});

  final BattleActor actor;

  /// `yawn`, `curse`, `confusion`, `substitute`, `taunt`, `encore` or
  /// `leechseed`.
  final String effect;
  final bool started;

  static const shown = {'yawn', 'curse', 'confusion', 'substitute', 'taunt', 'encore', 'leechseed'};
}

/// A condition started or ended on one side of the field: hazards, screens,
/// Tailwind.
class SideConditionEvent extends BattleEvent {
  const SideConditionEvent(this.side, this.move, {required this.started});

  /// `p1` or `p2`.
  final String side;

  /// English name of the move behind it, e.g. `Stealth Rock`.
  final String move;
  final bool started;
}

/// A condition started or ended on the whole field: Trick Room, terrains.
class FieldEvent extends BattleEvent {
  const FieldEvent(this.move, {required this.started});

  /// English name of the move behind it, e.g. `Trick Room`.
  final String move;
  final bool started;
}

/// A Pokémon readies a two-turn move (Fly, Solar Beam…).
class ChargeEvent extends BattleEvent {
  const ChargeEvent(this.actor, this.move);

  final BattleActor actor;

  /// English move name.
  final String move;
}

enum ItemChange { used, eaten, lost, obtained }

/// A Pokémon used up, ate, lost or received an item.
class ItemEvent extends BattleEvent {
  const ItemEvent(this.actor, this.item, this.change);

  final BattleActor actor;

  /// English item name, e.g. `Sitrus Berry`.
  final String item;
  final ItemChange change;
}

/// A Pokémon's ability announced itself (Intimidate, Pressure…).
class AbilityEvent extends BattleEvent {
  const AbilityEvent(this.actor, this.ability);

  final BattleActor actor;

  /// English ability name.
  final String ability;
}

/// A Pokémon protected itself ([blocked] false) or its protection stopped
/// a move ([blocked] true).
class ProtectEvent extends BattleEvent {
  const ProtectEvent(this.actor, {required this.blocked});

  final BattleActor actor;
  final bool blocked;
}

/// A substitute took the hit for [actor].
class SubstituteHitEvent extends BattleEvent {
  const SubstituteHitEvent(this.actor);

  final BattleActor actor;
}

/// A move failed.
class FailEvent extends BattleEvent {
  const FailEvent(this.actor);

  final BattleActor actor;
}

/// A multi-hit move hit [actor] this many times.
class HitCountEvent extends BattleEvent {
  const HitCountEvent(this.actor, this.hits);

  final BattleActor actor;
  final int hits;
}

/// Every stat change on the field was cleared (Haze).
class ClearBoostsEvent extends BattleEvent {
  const ClearBoostsEvent();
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
      case '-curestatus':
        final who = actor();
        return who == null ? null : CureStatusEvent(who);
      case '-mega' || '-primal':
        final who = actor();
        return who == null ? null : MegaEvent(who);
      case 'detailschange':
        final who = actor();
        // A fainted Mega silently goes back to its base form: not shown.
        if (who == null || args.length < 2 || args.contains('[silent]')) return null;
        return FormChangeEvent(who, args[1].split(',').first.trim());
      case 'cant':
        final who = actor();
        return who == null || args.length < 2 ? null : CantEvent(who, args[1]);
      case '-weather':
        if (args.any((arg) => arg == '[upkeep]')) return null;
        return WeatherEvent(switch (args.firstOrNull) {
          'RainDance' || 'PrimordialSea' => BattleWeather.rain,
          'SunnyDay' || 'DesolateLand' => BattleWeather.sun,
          'Sandstorm' => BattleWeather.sand,
          'Snowscape' || 'Hail' => BattleWeather.snow,
          _ => null,
        });
      case '-start' || '-end':
        final who = actor();
        if (who == null || args.length < 2 || args.contains('[silent]')) return null;
        final effect = _id(args[1]);
        if (!VolatileEvent.shown.contains(effect)) return null;
        return VolatileEvent(who, effect, started: type == '-start');
      case '-activate':
        final who = actor();
        if (who == null || args.length < 2) return null;
        final effect = _id(args[1]);
        if (_protects.contains(effect)) return ProtectEvent(who, blocked: true);
        if (effect == 'substitute') return SubstituteHitEvent(who);
        if (effect == 'confusion') return VolatileEvent(who, effect, started: true);
        return null;
      case '-singleturn':
        final who = actor();
        if (who == null || args.length < 2 || !_protects.contains(_id(args[1]))) return null;
        return ProtectEvent(who, blocked: false);
      case '-sidestart' || '-sideend':
        final side = args.firstOrNull ?? '';
        if (args.length < 2 || !(side.startsWith('p1') || side.startsWith('p2'))) return null;
        return SideConditionEvent(
          side.substring(0, 2),
          _name(args[1]),
          started: type == '-sidestart',
        );
      case '-fieldstart' || '-fieldend':
        if (args.isEmpty) return null;
        return FieldEvent(_name(args[0]), started: type == '-fieldstart');
      case '-prepare':
        final who = actor();
        return who == null || args.length < 2 ? null : ChargeEvent(who, args[1]);
      case '-enditem':
        final who = actor();
        if (who == null || args.length < 2) return null;
        final from = args.skip(2).firstWhere((a) => a.startsWith('[from]'), orElse: () => '');
        final change = args.contains('[eat]')
            ? ItemChange.eaten
            : from.contains('move:') || args[1] == 'Air Balloon'
            ? ItemChange.lost
            : ItemChange.used;
        return ItemEvent(who, args[1], change);
      case '-item':
        final who = actor();
        // Only items handed over (Trick); Frisk and the like just reveal one.
        if (who == null || args.length < 3 || !args[2].startsWith('[from] move:')) return null;
        return ItemEvent(who, args[1], ItemChange.obtained);
      case '-ability':
        final who = actor();
        return who == null || args.length < 2 ? null : AbilityEvent(who, args[1]);
      case '-fail':
        final who = actor();
        return who == null ? null : FailEvent(who);
      case '-hitcount':
        final who = actor();
        final hits = int.tryParse(args.elementAtOrNull(1) ?? '') ?? 0;
        return who == null || hits < 2 ? null : HitCountEvent(who, hits);
      case '-clearallboost':
        return const ClearBoostsEvent();
      case 'win':
        final side = args.firstOrNull;
        return WinEvent(side == 'p1' || side == 'p2' ? side : null);
      case 'tie':
        return const WinEvent(null);
    }
    return null;
  }

  /// Moves that protect the user for a turn.
  static const _protects = {
    'protect',
    'detect',
    'kingsshield',
    'spikyshield',
    'banefulbunker',
    'silktrap',
    'burningbulwark',
    'obstruct',
    'maxguard',
  };

  /// `move: Stealth Rock` -> `Stealth Rock`.
  static String _name(String text) => text.replaceFirst(RegExp(r'^(move|ability|item): '), '');

  /// `move: Leech Seed` -> `leechseed`.
  static String _id(String text) => _name(text).toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '');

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
