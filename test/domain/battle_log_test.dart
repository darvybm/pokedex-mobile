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
}
