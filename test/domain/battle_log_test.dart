import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/domain/battle/battle_log.dart';

void main() {
  test('reads a real engine log into events', () {
    final log = File('test/fixtures/battle_log.txt').readAsStringSync();
    final events = BattleLog.parse(log);

    final switches = events.whereType<SwitchEvent>().toList();
    expect(switches.first.actor, const BattleActor(side: 'p1', slot: 0));
    expect(switches.first.hp, 1);
    // The duplicated line after `|split|` is read once.
    expect(
      switches.where((s) => s.actor == switches.first.actor).length,
      lessThan(switches.length),
    );
    expect(events.whereType<MoveEvent>(), isNotEmpty);
    expect(events.whereType<FaintEvent>().length, 5);
    expect(
      events.whereType<EffectivenessEvent>().first.effectiveness,
      Effectiveness.superEffective,
    );
    expect(events.whereType<StatusEvent>().first.status, 'psn');
    expect(events.last, isA<WinEvent>().having((w) => w.side, 'side', 'p2'));

    // Damage is a negative change and HP never leaves 0–1.
    for (final e in events.whereType<HpEvent>()) {
      expect(e.hp, inInclusiveRange(0, 1));
    }
    expect(events.whereType<HpEvent>().any((e) => e.change < 0), isTrue);
  });

  test('parses single lines', () {
    final events = BattleLog.parse(
      [
        '|turn|3',
        '|switch|p2a: M4|Gengar, F|131/262',
        '|-damage|p2a: M4|0 fnt',
        '|-boost|p1a: M1|atk|2',
        '|-unboost|p1a: M1|spe|1',
        '|-heal|p1a: M1|80/100|[from] item: Leftovers',
        '|tie',
      ].join('\n'),
    );
    expect((events[0] as TurnEvent).turn, 3);
    expect((events[1] as SwitchEvent).hp, closeTo(0.5, 0.001));
    final damage = events[2] as HpEvent;
    expect(damage.hp, 0);
    expect(damage.change, closeTo(-0.5, 0.001));
    expect((events[3] as BoostEvent).stages, 2);
    expect((events[4] as BoostEvent).stages, -1);
    expect((events[5] as HpEvent).source, 'item: Leftovers');
    expect((events[6] as WinEvent).side, isNull);
  });

  test('parses Mega Evolution, weather and turns lost', () {
    final events = BattleLog.parse(
      [
        '|detailschange|p1a: M1|Charizard-Mega-X, L100, M',
        '|-mega|p1a: M1|Charizard|Charizardite X',
        '|-weather|RainDance',
        '|-weather|RainDance|[upkeep]',
        '|cant|p2a: M2|par',
        '|-weather|none',
      ].join('\n'),
    );
    final form = events[0] as FormChangeEvent;
    expect(form.species, 'Charizard-Mega-X');
    expect(form.pokeApiName, 'charizard-mega-x');
    expect(events[1], isA<MegaEvent>());
    expect((events[2] as WeatherEvent).weather, BattleWeather.rain);
    expect((events[3] as CantEvent).reason, 'par');
    expect((events[4] as WeatherEvent).weather, isNull);
    expect(events, hasLength(5));
  });

  test('parses the lasting effects, conditions and items the AI plays with', () {
    final events = BattleLog.parse(
      [
        '|-start|p1a: M1|move: Yawn|[of] p2a: M2',
        '|-start|p1a: M1|Curse|[of] p2a: M2',
        '|-end|p1a: M1|Substitute',
        '|-end|p1a: M1|move: Yawn|[silent]',
        '|-sidestart|p2: Rivals|move: Stealth Rock',
        '|-sideend|p1: Mine|Reflect',
        '|-fieldstart|move: Trick Room|[of] p1a: M1',
        '|-prepare|p2a: M2|Fly',
        '|-enditem|p1a: M1|Sitrus Berry|[eat]',
        '|-enditem|p2a: M2|Leftovers|[from] move: Knock Off|[of] p1a: M1',
        '|-enditem|p2a: M2|Focus Sash',
        '|-item|p1a: M1|Choice Scarf|[from] move: Trick',
        '|-item|p1a: M1|Leftovers|[from] ability: Frisk|[of] p2a: M2',
        '|-ability|p1a: M1|Intimidate|boost',
        '|-singleturn|p2a: M2|Protect',
        '|-activate|p2a: M2|move: Protect',
        '|-activate|p2a: M2|Substitute|[damage]',
        '|-fail|p1a: M1',
        '|-hitcount|p2a: M2|3',
        '|-clearallboost',
      ].join('\n'),
    );
    const m1 = BattleActor(side: 'p1', slot: 0);
    expect(
      events[0],
      isA<VolatileEvent>()
          .having((e) => e.effect, 'effect', 'yawn')
          .having((e) => e.started, 'started', isTrue)
          .having((e) => e.actor, 'actor', m1),
    );
    expect((events[1] as VolatileEvent).effect, 'curse');
    expect(
      events[2],
      isA<VolatileEvent>()
          .having((e) => e.effect, 'effect', 'substitute')
          .having((e) => e.started, 'started', isFalse),
    );
    // A silent end (Yawn turning into sleep) is skipped.
    expect(
      events[3],
      isA<SideConditionEvent>()
          .having((e) => e.side, 'side', 'p2')
          .having((e) => e.move, 'move', 'Stealth Rock')
          .having((e) => e.started, 'started', isTrue),
    );
    expect((events[4] as SideConditionEvent).move, 'Reflect');
    expect((events[5] as FieldEvent).move, 'Trick Room');
    expect((events[6] as ChargeEvent).move, 'Fly');
    expect((events[7] as ItemEvent).change, ItemChange.eaten);
    expect((events[8] as ItemEvent).change, ItemChange.lost);
    expect((events[9] as ItemEvent).change, ItemChange.used);
    expect(
      events[10],
      isA<ItemEvent>()
          .having((e) => e.item, 'item', 'Choice Scarf')
          .having((e) => e.change, 'change', ItemChange.obtained),
    );
    // Frisk only reveals an item: skipped.
    expect((events[11] as AbilityEvent).ability, 'Intimidate');
    expect((events[12] as ProtectEvent).blocked, isFalse);
    expect((events[13] as ProtectEvent).blocked, isTrue);
    expect(events[14], isA<SubstituteHitEvent>());
    expect(events[15], isA<FailEvent>());
    expect((events[16] as HitCountEvent).hits, 3);
    expect(events[17], isA<ClearBoostsEvent>());
    expect(events, hasLength(18));
  });
}
