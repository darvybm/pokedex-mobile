import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/domain/battle/battle_ai.dart';
import 'package:pokedex/domain/battle/battle_snapshot.dart';

MonState _mon(
  int slot, {
  bool active = false,
  int speed = 100,
  String ability = '',
  String item = '',
  String? lastMove,
  bool physical = true,
}) => MonState(
  slot: slot,
  species: 'Mon$slot',
  active: active,
  types: const ['Normal'],
  hp: 300,
  maxHp: 300,
  speed: speed,
  ability: ability,
  item: item,
  lastMove: lastMove,
  physical: physical,
);

MoveOption _attack(
  int index,
  String id,
  List<double> damage, {
  String? secondaryVolatile,
  double secondaryChance = 0,
}) => MoveOption(
  index: index,
  id: id,
  type: 'Normal',
  kind: MoveKind.attack,
  category: 'Physical',
  damage: damage,
  secondaryVolatile: secondaryVolatile,
  secondaryChance: secondaryChance,
);

void main() {
  group('BattleAi mechanics', () {
    test('a faster flinching hit beats a slightly stronger one', () {
      // The foe knocks me out this turn unless it flinches.
      final s = SideSnapshot(
        kind: DecisionKind.move,
        team: [_mon(1, active: true, speed: 150)],
        foeTeam: [_mon(1, active: true, speed: 50)],
        moves: [
          _attack(1, 'fakeout', [0.3], secondaryVolatile: 'flinch', secondaryChance: 1),
          _attack(2, 'tackle', [0.35]),
        ],
        foeMoves: [
          _attack(1, 'smash', [1.2]),
        ],
        hit: [
          [0.35],
        ],
        foeHit: [
          [1.2],
        ],
      );
      expect(BattleAi.decide(s)?.move?.id, 'fakeout');
    });

    test('sends in the Intimidate Pokémon against a physical attacker', () {
      final s = SideSnapshot(
        kind: DecisionKind.forceSwitch,
        team: [
          _mon(1),
          _mon(2),
          _mon(3, ability: 'intimidate'),
        ],
        foeTeam: [_mon(1, active: true)],
        hit: [
          [0.3],
          [0.3],
          [0.3],
        ],
        foeHit: [
          [0.4, 0.4, 0.4],
        ],
      );
      expect(BattleAi.bestSwitchIn(s), 3);
    });

    test('Encore on a foe that just set up keeps it from attacking', () {
      // The foe used Swords Dance; Encore holds it to that move.
      final s = SideSnapshot(
        kind: DecisionKind.move,
        team: [_mon(1, active: true, speed: 150)],
        foeTeam: [_mon(1, active: true, speed: 50, lastMove: 'swordsdance')],
        moves: [
          const MoveOption(index: 1, id: 'encore', type: 'Normal', kind: MoveKind.encore),
          _attack(2, 'tackle', [0.1]),
        ],
        foeMoves: [
          const MoveOption(
            id: 'swordsdance',
            index: 0,
            type: 'Normal',
            kind: MoveKind.setup,
            boosts: {'atk': 2},
          ),
          _attack(0, 'smash', [0.45]),
        ],
        hit: [
          [0.1],
        ],
        foeHit: [
          [0.45],
        ],
      );
      expect(BattleAi.decide(s)?.move?.id, 'encore');
    });
  });
}
