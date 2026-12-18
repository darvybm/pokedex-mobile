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
  int hp = 300,
}) => MonState(
  slot: slot,
  species: 'Mon$slot',
  active: active,
  types: const ['Normal'],
  hp: hp,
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
  bool contact = false,
  int hits = 1,
}) => MoveOption(
  index: index,
  id: id,
  type: 'Normal',
  kind: MoveKind.attack,
  category: 'Physical',
  damage: damage,
  secondaryVolatile: secondaryVolatile,
  secondaryChance: secondaryChance,
  contact: contact,
  hits: hits,
);

/// I'm faster and low on HP, facing a foe ([ability], [item]) that a
/// contact move would hurt me back for.
SideSnapshot _contactCase({String ability = '', String item = ''}) => SideSnapshot(
  kind: DecisionKind.move,
  team: [_mon(1, active: true, speed: 150, hp: 30)],
  foeTeam: [_mon(1, active: true, speed: 50, ability: ability, item: item)],
  moves: [
    _attack(1, 'dragonclaw', [0.5], contact: true),
    _attack(2, 'dragonpulse', [0.45]),
  ],
  foeMoves: [
    _attack(1, 'poke', [0.05]),
  ],
  hit: [
    [0.5],
  ],
  foeHit: [
    [0.05],
  ],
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

    test('avoids contact into Rough Skin when the recoil would knock it out', () {
      expect(BattleAi.decide(_contactCase())?.move?.id, 'dragonclaw');
      expect(BattleAi.decide(_contactCase(ability: 'roughskin'))?.move?.id, 'dragonpulse');
    });

    test('avoids contact into a Rocky Helmet when the recoil would knock it out', () {
      expect(BattleAi.decide(_contactCase(item: 'rockyhelmet'))?.move?.id, 'dragonpulse');
    });

    test('a multi-hit move breaks through a Focus Sash', () {
      // The foe knocks me out next unless it falls this turn.
      final s = SideSnapshot(
        kind: DecisionKind.move,
        team: [_mon(1, active: true, speed: 150)],
        foeTeam: [_mon(1, active: true, speed: 50, item: 'focussash')],
        moves: [
          _attack(1, 'gigaimpact', [1.4]),
          _attack(2, 'bulletseed', [1.1], hits: 5),
        ],
        foeMoves: [
          _attack(1, 'smash', [1.2]),
        ],
        hit: [
          [1.4],
        ],
        foeHit: [
          [1.2],
        ],
      );
      expect(BattleAi.decide(s)?.move?.id, 'bulletseed');
    });

    test('Pain Split when low against a healthy foe', () {
      final s = SideSnapshot(
        kind: DecisionKind.move,
        team: [_mon(1, active: true, speed: 150, hp: 60)],
        foeTeam: [_mon(1, active: true, speed: 50)],
        moves: [
          const MoveOption(index: 1, id: 'painsplit', type: 'Normal', kind: MoveKind.painSplit),
          _attack(2, 'tackle', [0.1]),
        ],
        foeMoves: [
          _attack(1, 'poke', [0.15]),
        ],
        hit: [
          [0.1],
        ],
        foeHit: [
          [0.15],
        ],
      );
      expect(BattleAi.decide(s)?.move?.id, 'painsplit');
    });

    test('a Ghost-type Curse wears down a foe it cannot hurt', () {
      final s = SideSnapshot(
        kind: DecisionKind.move,
        team: [_mon(1, active: true, speed: 150)],
        foeTeam: [_mon(1, active: true, speed: 50)],
        moves: [
          const MoveOption(index: 1, id: 'curse', type: 'Ghost', kind: MoveKind.curse),
          _attack(2, 'tackle', [0.02]),
        ],
        foeMoves: [
          _attack(1, 'poke', [0.05]),
        ],
        hit: [
          [0.02],
        ],
        foeHit: [
          [0.05],
        ],
      );
      expect(BattleAi.decide(s)?.move?.id, 'curse');
    });

    test('counts on a priority move to finish a faster foe', () {
      // Both are slower than the foe, which knocks either out in one hit;
      // only slot 2 can strike first, with a priority move that finishes it.
      final s = SideSnapshot(
        kind: DecisionKind.forceSwitch,
        team: [_mon(1, speed: 50), _mon(2, speed: 50)],
        foeTeam: [_mon(1, active: true, hp: 60)],
        hit: [
          [0.4],
          [0.4],
        ],
        quickHit: [
          [0],
          [0.3],
        ],
        foeHit: [
          [1.2, 1.2],
        ],
      );
      expect(BattleAi.bestSwitchIn(s), 2);
    });

    test('Intimidate into Mirror Armor bounces back, so it sends in another', () {
      final s = SideSnapshot(
        kind: DecisionKind.forceSwitch,
        team: [
          _mon(1, ability: 'intimidate'),
          _mon(2),
        ],
        foeTeam: [_mon(1, active: true, ability: 'mirrorarmor')],
        hit: [
          [0.3],
          [0.3],
        ],
        foeHit: [
          [0.3, 0.3],
        ],
      );
      expect(BattleAi.bestSwitchIn(s), 2);
    });
  });
}
