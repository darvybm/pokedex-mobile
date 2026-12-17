// A Garchomp at low HP keeps laying Spikes while a Corviknight with Defog
// faces it: removing them costs nothing and finishing Garchomp off costs
// recoil and Rough Skin, so without a cost for repeating itself the AI
// cleared Spikes every turn until Defog ran out of PP (a real battle).
// Runs on the real Showdown engine through Node; skipped without it.
@Tags(['engine'])
library;

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/domain/battle/battle_ai.dart';
import 'package:pokedex/domain/battle/battle_runner.dart';
import 'package:pokedex/domain/battle/battle_snapshot.dart';

import 'node_engine.dart';

Map<String, Object?> _set(
  String species,
  String nature,
  String ability,
  String item,
  List<String> moves,
  Map<String, int> evs,
) => {
  'species': species,
  'moves': moves,
  'ability': ability,
  'item': item,
  'nature': nature,
  'evs': evs,
};

const _fast = {'atk': 252, 'spd': 4, 'spe': 252};
const _fastSpecial = {'spa': 252, 'spd': 4, 'spe': 252};

final _clearer = {
  'name': 'Clearer',
  'sets': [
    _set('Gholdengo', 'Timid', 'goodasgold', 'choicescarf', [
      'makeitrain', 'shadowball', 'focusblast', 'trick', //
    ], _fastSpecial),
    _set('Dragapult', 'Timid', 'infiltrator', 'choicespecs', [
      'dracometeor', 'shadowball', 'flamethrower', 'uturn', //
    ], _fastSpecial),
    _set('Iron Valiant', 'Timid', 'quarkdrive', 'boosterenergy', [
      'calmmind', 'moonblast', 'aurasphere', 'shadowball', //
    ], _fastSpecial),
    _set(
      'Corviknight',
      'Impish',
      'mirrorarmor',
      'leftovers',
      [
        'bravebird', 'uturn', 'roost', 'defog', //
      ],
      {'hp': 252, 'def': 252, 'spd': 4},
    ),
  ],
};

final _setter = {
  'name': 'Setter',
  'sets': [
    _set('Garchomp', 'Jolly', 'roughskin', 'rockyhelmet', [
      'spikes', 'dragonclaw', 'earthquake', 'stealthrock', //
    ], _fast),
    _set(
      'Azumarill',
      'Adamant',
      'hugepower',
      'choiceband',
      [
        'wavecrash', 'superpower', 'aquajet', 'playrough', //
      ],
      {'hp': 252, 'atk': 252, 'spd': 4},
    ),
    _set(
      'Incineroar',
      'Careful',
      'intimidate',
      'leftovers',
      [
        'knockoff', 'flareblitz', 'partingshot', 'fakeout', //
      ],
      {'hp': 252, 'spd': 252, 'atk': 4},
    ),
  ],
};

/// Plays [script] on the given turns, keeps Garchomp on Spikes, and leaves
/// everything else to the AI.
class _Scripted implements BattlePlayer {
  _Scripted(this.script, {this.spikesForever = false});

  final Map<int, String> script;
  final bool spikesForever;
  final _ai = BattleAi();

  @override
  String choose(SideSnapshot s, {required int turn}) {
    if (s.kind == DecisionKind.move) {
      if (script[turn] case final choice?) return choice;
      if (spikesForever && s.me?.species == 'Garchomp') return 'move 1';
    }
    return _ai.choose(s, turn: turn);
  }
}

/// Most Defogs in a row from Corviknight.
int _defogStreak(String log) {
  var best = 0;
  var run = 0;
  for (final line in log.split('\n')) {
    if (!line.startsWith('|move|p1a: Corviknight|')) continue;
    run = line.startsWith('|move|p1a: Corviknight|Defog|') ? run + 1 : 0;
    if (run > best) best = run;
  }
  return best;
}

void main() {
  NodeEngine? engine;

  setUpAll(() async => engine = await NodeEngine.start());
  tearDownAll(() async => engine?.stop());

  test('Defog against Spikes does not loop until the PP run out', () async {
    if (engine == null) {
      markTestSkipped('Node engine not installed');
      return;
    }
    for (var g = 0; g < 12; g++) {
      final outcome = await playBattle(
        (method, args) async => engine!.call(method, args),
        setupJson: jsonEncode({
          'seed': 'sodium,${(g * 131 + 5).toRadixString(16).padLeft(64, '0')}',
          'p1': _clearer,
          'p2': _setter,
        }),
        // Gholdengo wears Garchomp down, then Corviknight comes in.
        p1: _Scripted({1: 'move 2', 2: 'move 2', 3: 'switch 4'}),
        p2: _Scripted({}, spikesForever: true),
      );
      expect(_defogStreak(outcome.log), lessThanOrEqualTo(3), reason: 'seed $g');
    }
  });
}
