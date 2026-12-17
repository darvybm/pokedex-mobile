import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/domain/battle/battle_ai.dart';
import 'package:pokedex/domain/battle/battle_seed.dart';
import 'package:pokedex/domain/battle/battle_set.dart';
import 'package:pokedex/domain/battle/battle_snapshot.dart';

MonState mon(
  int slot,
  String species, {
  bool active = false,
  List<String> types = const ['Normal'],
  double hp = 1,
  int speed = 100,
  String? status,
  int rockWeakness = 0,
}) => MonState(
  slot: slot,
  species: species,
  active: active,
  types: types,
  hp: (300 * hp).round(),
  maxHp: 300,
  speed: speed,
  status: status,
  rockWeakness: rockWeakness,
);

MoveOption move(
  int index,
  String id,
  List<double> damage, {
  MoveKind kind = MoveKind.attack,
  int priority = 0,
  bool blocked = false,
  Map<String, int> boosts = const {},
  double heal = 0,
}) => MoveOption(
  index: index,
  id: id,
  type: 'Normal',
  kind: kind,
  category: kind == MoveKind.attack ? 'Physical' : 'Status',
  damage: damage,
  priority: priority,
  blocked: blocked,
  boosts: boosts,
  heal: heal,
);

/// A turn where my slot 1 faces the foe's slot 1. [hit] and [foeHit] are
/// each Pokémon's best damage on every Pokémon of the other side.
SideSnapshot turn({
  required List<MonState> team,
  required List<MonState> foeTeam,
  required List<MoveOption> moves,
  required List<MoveOption> foeMoves,
  required List<List<double>> hit,
  required List<List<double>> foeHit,
  DecisionKind kind = DecisionKind.move,
  Map<String, int> myConditions = const {},
  bool canMega = false,
}) => SideSnapshot(
  kind: kind,
  team: team,
  foeTeam: foeTeam,
  moves: moves,
  foeMoves: foeMoves,
  hit: hit,
  foeHit: foeHit,
  myConditions: myConditions,
  canMega: canMega,
);

String pick(SideSnapshot s) => BattleAi().choose(s, turn: 5);

void main() {
  group('BattleAi', () {
    test('takes a knockout when it moves first instead of setting up', () {
      final s = turn(
        team: [mon(1, 'Me', active: true, speed: 120), mon(2, 'Bench')],
        foeTeam: [mon(1, 'Foe', active: true), mon(2, 'FoeBench')],
        moves: [
          move(1, 'swordsdance', [0, 0], kind: MoveKind.setup, boosts: {'atk': 2}),
          move(2, 'strike', [1.2, 0.5]),
        ],
        foeMoves: [
          move(1, 'hit', [0.6, 0.6]),
        ],
        hit: [
          [1.2, 0.5],
          [0.3, 0.3],
        ],
        foeHit: [
          [0.6, 0.6],
          [0.4, 0.4],
        ],
      );
      expect(pick(s), 'move 2');
    });

    test('uses priority to finish a faster foe that would knock it out', () {
      final s = turn(
        team: [mon(1, 'Me', active: true, speed: 80)],
        foeTeam: [mon(1, 'Foe', active: true, hp: 0.2), mon(2, 'FoeBench')],
        moves: [
          move(1, 'bigmove', [1.0, 0.6]),
          move(2, 'quickattack', [0.3, 0.15], priority: 1),
        ],
        foeMoves: [
          move(1, 'hit', [1.5]),
        ],
        hit: [
          [1.0, 0.6],
        ],
        foeHit: [
          [1.5],
          [0.4],
        ],
      );
      expect(pick(s), 'move 2');
    });

    test('switches out of a sure knockout to a Pokémon that walls the foe', () {
      final s = turn(
        team: [mon(1, 'Me', active: true, speed: 80), mon(2, 'Wall')],
        foeTeam: [mon(1, 'Foe', active: true)],
        moves: [
          move(1, 'strike', [0.3]),
        ],
        foeMoves: [
          move(1, 'hit', [1.5, 0.1]),
        ],
        hit: [
          [0.3],
          [0.6],
        ],
        foeHit: [
          [1.5, 0.1],
        ],
      );
      expect(pick(s), 'switch 2');
    });

    test('sets up when the foe cannot hurt it', () {
      final s = turn(
        team: [mon(1, 'Me', active: true, speed: 120)],
        foeTeam: [mon(1, 'Foe', active: true), mon(2, 'FoeBench')],
        moves: [
          move(1, 'strike', [0.2, 0.2]),
          move(2, 'swordsdance', [0, 0], kind: MoveKind.setup, boosts: {'atk': 2}),
        ],
        foeMoves: [
          move(1, 'tickle', [0.05]),
        ],
        hit: [
          [0.2, 0.2],
        ],
        foeHit: [
          [0.05],
          [0.05],
        ],
      );
      expect(pick(s), 'move 2');
    });

    test('never picks a move that would fail', () {
      final s = turn(
        team: [mon(1, 'Me', active: true)],
        foeTeam: [
          mon(1, 'Foe', active: true, types: ['Electric']),
        ],
        moves: [
          move(1, 'thunderwave', [0], kind: MoveKind.status, blocked: true),
          move(2, 'strike', [0.1]),
        ],
        foeMoves: [
          move(1, 'hit', [0.2]),
        ],
        hit: [
          [0.1],
        ],
        foeHit: [
          [0.2],
        ],
      );
      expect(pick(s), 'move 2');
    });

    test('does not attack into an immunity while the foe stays in', () {
      final s = turn(
        team: [mon(1, 'Me', active: true)],
        foeTeam: [mon(1, 'Flyer', active: true), mon(2, 'Grounded')],
        moves: [
          move(1, 'earthquake', [0, 0.9]),
          move(2, 'strike', [0.3, 0.3]),
        ],
        foeMoves: [
          move(1, 'hit', [0.2]),
        ],
        hit: [
          [0.3, 0.9],
        ],
        foeHit: [
          [0.2],
          [0.2],
        ],
      );
      expect(pick(s), 'move 2');
    });

    test('heals when low and the foe barely hurts it', () {
      final s = turn(
        team: [mon(1, 'Me', active: true, hp: 0.3)],
        foeTeam: [mon(1, 'Foe', active: true), mon(2, 'FoeBench')],
        moves: [
          move(1, 'strike', [0.1, 0.1]),
          move(2, 'recover', [0, 0], kind: MoveKind.recovery, heal: 0.5),
        ],
        foeMoves: [
          move(1, 'hit', [0.1]),
        ],
        hit: [
          [0.1, 0.1],
        ],
        foeHit: [
          [0.1],
          [0.1],
        ],
      );
      expect(pick(s), 'move 2');
    });

    test('mega evolves with the move it picks', () {
      final s = turn(
        team: [mon(1, 'Me', active: true, speed: 120)],
        foeTeam: [mon(1, 'Foe', active: true)],
        moves: [
          move(1, 'strike', [0.5]),
        ],
        foeMoves: [
          move(1, 'hit', [0.2]),
        ],
        hit: [
          [0.5],
        ],
        foeHit: [
          [0.2],
        ],
        canMega: true,
      );
      expect(pick(s), 'move 1 mega');
    });

    test('after a faint, sends in what wins the matchup, minding Stealth Rock', () {
      final s = turn(
        kind: DecisionKind.forceSwitch,
        team: [
          mon(1, 'Fainted', active: true, hp: 0),
          mon(2, 'Slow', speed: 50),
          mon(3, 'RockWeak', speed: 150, rockWeakness: 2, hp: 0.4),
          mon(4, 'Answer', speed: 150),
        ],
        foeTeam: [mon(1, 'Foe', active: true), mon(2, 'FoeBench')],
        moves: const [],
        foeMoves: [
          move(1, 'hit', [0, 0.8, 0.5, 0.4]),
        ],
        hit: [
          [0, 0],
          [0.3, 0.3],
          [1.0, 0.5],
          [1.0, 0.5],
        ],
        foeHit: [
          [0, 0.8, 0.5, 0.4],
          [0.3, 0.3, 0.3, 0.3],
        ],
        myConditions: {'stealthrock': 1},
      );
      expect(pick(s), 'switch 4');
    });

    test('decides the same way every time', () {
      final s = turn(
        team: [mon(1, 'Me', active: true), mon(2, 'Bench')],
        foeTeam: [mon(1, 'Foe', active: true), mon(2, 'FoeBench')],
        moves: [
          move(1, 'a', [0.4, 0.4]),
          move(2, 'b', [0.4, 0.4]),
        ],
        foeMoves: [
          move(1, 'hit', [0.4, 0.4]),
        ],
        hit: [
          [0.4, 0.4],
          [0.4, 0.4],
        ],
        foeHit: [
          [0.4, 0.4],
          [0.4, 0.4],
        ],
      );
      expect({for (var i = 0; i < 5; i++) pick(s)}, hasLength(1));
    });
  });

  group('BattleSeed', () {
    const set = BattleSet(
      species: 'Pikachu',
      moves: ['thunderbolt'],
      ability: 'static',
      item: 'lightball',
      nature: 'Timid',
      evs: {'spa': 252, 'spe': 252, 'hp': 4},
    );
    const a = BattleTeam(name: 'A', sets: [set]);
    const b = BattleTeam(name: 'B', sets: [set, set]);

    test('is stable for the same teams and changes with them', () {
      expect(BattleSeed.of(a, b), BattleSeed.of(a, b));
      expect(BattleSeed.of(a, b), isNot(BattleSeed.of(b, a)));
      expect(BattleSeed.of(a, b), isNot(BattleSeed.of(a, b, round: 1)));
      expect(BattleSeed.of(a, b), matches(RegExp(r'^sodium,[0-9a-f]{64}$')));
    });
  });

  group('BattleTeam', () {
    test('names members by slot so the log maps back to them', () {
      expect(BattleTeam.slotOf('p1a: M3'), 2);
      expect(BattleTeam.slotOf('p2a: Pikachu'), isNull);
    });

    test('sets survive a JSON round trip', () {
      const set = BattleSet(
        species: 'Raichu-Alola',
        moves: ['thunderbolt', 'psyshock'],
        ability: 'surgesurfer',
        item: 'lifeorb',
        nature: 'Timid',
        evs: {'spa': 252, 'spe': 252, 'hp': 4},
        ivs: {'atk': 0},
      );
      expect(BattleSet.fromJson(set.toJson()), set);
      expect(set.evTotal, 508);
    });
  });
}
