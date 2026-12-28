// A real battle in which the AI made poor choices: a Pokémon low on HP
// switched into an attack and fell (twice), and a Gliscor healed turn after
// turn against a Clefable instead of laying Stealth Rock or bringing in
// Scizor. The battle is replayed with the choices made then; at those points
// the AI is asked again.
// Runs on the real Showdown engine through Node; skipped without it.
@Tags(['engine'])
library;

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/domain/battle/battle_ai.dart';
import 'package:pokedex/domain/battle/battle_runner.dart';
import 'package:pokedex/domain/battle/battle_snapshot.dart';
import 'package:pokedex/domain/battle/shared_team.dart';

import 'node_engine.dart';

// Gliscor, Primarina, Scizor, Dragapult, Skeledirge, Meowscarada.
const _first =
    'PKDX2:wgiuLq0uDeQNLa4N7k6MLI3nYAOBZN8WMjRaEQVT9uUAW0AcSSDlyoOiGUA+b/+CANQA4A40RcS5GVGAGX78IBu4Bw2Q9walxS4lODYP/4DjwDjZx7kFJebUYBVf/wQHGAHGzEaLiy1UCPrT/g/gAA';

// Ting-Lu, Corviknight, Rotom-Wash, Clefable, Weavile, Heatran.
const _second =
    'PKDX2:wgiuLq0uDeQNLa4N7k6MLI3vrAOG+baFkCVCDqLl/B/AZuAcLGXEzpsBcQ4qr/UsAd+kJxnAcIJIKNwNIwCp/5HAAkAOJJEOFYjRtDqFV//BAOaAcZaRo0gQxcG4tP+D+AeUA4c8zxriGhIOrA/8H8A';

// Every choice each side made in that battle, in order.
const _p1 = [
  'move 2',
  'move 4',
  'move 3',
  'move 3',
  'default',
  'switch 3',
  'move 4',
  'switch 3',
  'switch 2',
  'move 3',
  'move 2',
  'switch 3',
  'move 1',
  'switch 6',
  'move 3',
  'move 2',
  'move 1',
  'switch 3',
  'move 3',
  'default',
  'move 2',
  'switch 6',
  'switch 5',
  'move 2',
  'default',
  'switch 4',
  'move 1',
  'move 1',
  'move 1',
  'move 1',
  'move 1',
  'move 1',
  'move 1',
  'move 1',
  'move 1',
  'move 2',
  'move 1',
  'move 3',
  'move 3',
  'move 2',
  'move 2',
  'move 1',
  'move 2',
  'switch 6',
  'move 1',
  'move 4',
  'move 1',
  'move 3',
  'move 3',
  'switch 4',
  'move 2',
  'default',
  'move 2',
  'move 2',
];
const _p2 = [
  'switch 6',
  'move 1',
  'move 1',
  'move 1',
  'switch 2',
  'move 4',
  'move 2',
  'move 2',
  'default',
  'switch 5',
  'move 2',
  'default',
  'switch 4',
  'move 1',
  'switch 5',
  'move 2',
  'move 2',
  'default',
  'switch 5',
  'switch 4',
  'move 2',
  'default',
  'default',
  'switch 5',
  'switch 6',
  'move 1',
  'move 4',
  'move 3',
  'move 3',
  'move 3',
  'move 3',
  'move 3',
  'move 3',
  'move 3',
  'move 3',
  'move 2',
  'switch 3',
  'move 1',
  'move 2',
  'move 2',
  'move 2',
  'move 2',
  'move 2',
  'default',
  'switch 5',
  'move 1',
  'move 1',
  'move 4',
  'move 1',
  'default',
  'switch 5',
  'switch 3',
  'move 1',
  'move 1',
];

/// Plays [choices] back and, wherever [ask] matches, records what the AI
/// would pick now.
class _Replay implements BattlePlayer {
  _Replay(this.choices, this.ask);

  final List<String> choices;
  final bool Function(SideSnapshot s) ask;
  final asked = <(SideSnapshot, AiDecision?)>[];
  var _next = 0;

  @override
  String choose(SideSnapshot s, {required int turn}) {
    if (s.kind == DecisionKind.move && ask(s)) asked.add((s, BattleAi.decide(s)));
    return choices[_next++];
  }
}

double _hp(MonState mon) => mon.hp / mon.maxHp;

String _label(SideSnapshot s, AiDecision? d) => d == null
    ? 'nothing'
    : d.isSwitch
    ? 'switch to ${s.bench.firstWhere((m) => m.slot == d.slot).species}'
    : d.move!.id;

void main() {
  NodeEngine? engine;

  setUpAll(() async => engine = await NodeEngine.start());
  tearDownAll(() async => engine?.stop());

  test(
    'does not throw a weak Pokémon into an attack or heal against a Clefable it cannot beat',
    () async {
      if (engine == null) {
        markTestSkipped('Node engine not installed');
        return;
      }
      final match = BattleMatch(SharedTeam.decode(_first), SharedTeam.decode(_second));
      final first = _Replay(
        match.mySide == 'p1' ? _p1 : _p2,
        (s) =>
            (s.me?.species == 'Primarina' &&
                s.foe?.species == 'Corviknight' &&
                _hp(s.me!) < 0.35) ||
            (s.me?.species == 'Gliscor' && s.foe?.species == 'Clefable'),
      );
      final second = _Replay(
        match.mySide == 'p1' ? _p2 : _p1,
        (s) =>
            s.me?.species == 'Rotom-Wash' &&
            s.foe?.species == 'Primarina' &&
            s.bench.any((m) => m.species == 'Ting-Lu' && _hp(m) < 0.3),
      );
      final outcome = await playBattle(
        (method, args) async => engine!.call(method, args),
        setupJson: jsonEncode({
          'seed': match.seed,
          'p1': match.p1.battleTeam.toJson(),
          'p2': match.p2.battleTeam.toJson(),
        }),
        p1: match.mySide == 'p1' ? first : second,
        p2: match.mySide == 'p1' ? second : first,
      );
      expect(outcome.turns, 43, reason: 'the replay should follow the original battle');

      final rotom = second.asked.map((a) => _label(a.$1, a.$2)).toList();
      expect(rotom, isNotEmpty);
      expect(rotom, isNot(contains('switch to Ting-Lu')), reason: '$rotom');

      final primarina = [
        for (final (s, d) in first.asked)
          if (s.me?.species == 'Primarina') _label(s, d),
      ];
      expect(primarina, isNotEmpty);
      expect(primarina, isNot(contains('switch to Meowscarada')), reason: '$primarina');

      // Neither can wear the other down: healing turn after turn leads nowhere,
      // so the first free turns go to something lasting (rocks) or to Scizor,
      // which resists Moonblast.
      final gliscor = [
        for (final (s, d) in first.asked)
          if (s.me?.species == 'Gliscor') _label(s, d),
      ];
      expect(gliscor.first, isNot('roost'), reason: '$gliscor');
      expect(
        gliscor.take(2),
        anyOf(contains('stealthrock'), contains('switch to Scizor')),
        reason: '$gliscor',
      );
    },
  );
}
