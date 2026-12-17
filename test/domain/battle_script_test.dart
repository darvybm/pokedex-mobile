import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/domain/battle/battle_log.dart';
import 'package:pokedex/domain/battle/battle_script.dart';

void main() {
  test('plays a real battle back to its end', () {
    final script = BattleScript(
      BattleLog.parse(File('test/fixtures/battle_log.txt').readAsStringSync()),
    );
    expect(script.length, greaterThan(20));
    expect(script.events.last, isA<WinEvent>());

    final end = script.fieldAfter(script.length);
    expect(end.over, isTrue);
    expect(end.winner, 'p2');
    expect(end.side('p1').faintedCount + end.side('p2').faintedCount, 5);
    for (final side in end.sides.values) {
      for (final mon in side.mons.values) {
        expect(mon.hp, inInclusiveRange(0, 1));
        if (mon.fainted) expect(mon.hp, 0);
      }
    }
    // Copies don't share state.
    final middle = script.fieldAfter(script.length ~/ 2);
    final copy = middle.copy()..apply(const WinEvent('p1'));
    expect(middle.over, isFalse);
    expect(copy.winner, 'p1');
  });

  test('tracks switches, boosts, forms, status and weather', () {
    final field = BattleField();
    const me = BattleActor(side: 'p1', slot: 0);
    const bench = BattleActor(side: 'p1', slot: 1);
    for (final event in const <BattleEvent>[
      SwitchEvent(me, 1),
      BoostEvent(me, 'atk', 2),
      BoostEvent(me, 'atk', 6),
      FormChangeEvent(me, 'Charizard-Mega-X'),
      StatusEvent(me, 'brn'),
      WeatherEvent(BattleWeather.sun),
      HpEvent(me, hp: 0.4, change: -0.6),
    ]) {
      field.apply(event);
    }
    final side = field.side('p1');
    expect(side.boosts['atk'], 6);
    expect(side.activeMon!.form, 'charizard-mega-x');
    expect(side.activeMon!.status, 'brn');
    expect(side.activeMon!.hp, 0.4);
    expect(field.weather, BattleWeather.sun);

    field
      ..apply(const SwitchEvent(bench, 1))
      ..apply(const CureStatusEvent(me));
    expect(side.active, 1);
    expect(side.boosts, isEmpty);
    expect(side.mon(0).status, isNull);
    expect(side.mon(0).hp, 0.4);
  });

  test('skips changes too small to see', () {
    const me = BattleActor(side: 'p1', slot: 0);
    final script = BattleScript(const [HpEvent(me, hp: 1, change: 0), TurnEvent(1)]);
    expect(script.events.single, isA<TurnEvent>());
  });

  test('the hit lands before its "super effective" and critical messages', () {
    const foe = BattleActor(side: 'p2', slot: 0);
    const me = BattleActor(side: 'p1', slot: 0);
    final script = BattleScript(const [
      MoveEvent(me, 'Hurricane', foe),
      CritEvent(foe),
      EffectivenessEvent(foe, Effectiveness.superEffective),
      HpEvent(foe, hp: 0.1, change: -0.9),
      MoveEvent(foe, 'Splash', null),
      EffectivenessEvent(me, Effectiveness.immune),
    ]);
    expect(script.events[1], isA<HpEvent>());
    expect(script.events[2], isA<CritEvent>());
    expect(script.events[3], isA<EffectivenessEvent>());
    expect(script.effectivenessAfter(1), Effectiveness.superEffective);
    expect(script.critAfter(1), isTrue);
    // Immunities stay where they are (there is no hit).
    expect(script.events.last, isA<EffectivenessEvent>());
    expect(script.events, hasLength(6));
  });
}
