import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/domain/battle/battle_set.dart';
import 'package:pokedex/domain/battle/shared_team.dart';
import 'package:pokedex/domain/battle/team_code.dart';

BattleSet _set(String species, {Map<String, int> evs = const {'spa': 252, 'spe': 252, 'hp': 4}}) =>
    BattleSet(
      species: species,
      moves: const ['flamethrower', 'airslash', 'roost', 'focusblast'],
      ability: 'Solar Power',
      item: 'heavydutyboots',
      nature: 'Timid',
      evs: evs,
    );

SharedTeam _team(String name, List<(int, String)> members) => SharedTeam(
  name: name,
  members: [for (final (id, species) in members) SharedMember(pokemonId: id, set: _set(species))],
);

void main() {
  final full = _team('Fuego', [
    for (var i = 0; i < 6; i++)
      (6 + i, ['Charizard', 'Arcanine', 'Ninetales', 'Talonflame', 'Volcarona', 'Heatran'][i]),
  ]);

  test('a team survives the round trip through a code', () {
    final code = full.encode();
    expect(code, startsWith(TeamCode.prefix));
    final back = SharedTeam.decode(code);
    expect(back, full);
    expect(back.pokemonIds, full.pokemonIds);
    expect(back.members.first.set, full.members.first.set);
    // Short enough to send in a chat without filling the screen.
    expect(code.length, lessThan(200));
  });

  test('the order of stat maps does not change the code', () {
    final a = SharedTeam(
      name: 'A',
      members: [
        SharedMember(pokemonId: 6, set: _set('Charizard', evs: {'spe': 252, 'spa': 252})),
      ],
    );
    final b = SharedTeam(
      name: 'A',
      members: [
        SharedMember(pokemonId: 6, set: _set('Charizard', evs: {'spa': 252, 'spe': 252})),
      ],
    );
    expect(a.canonical, b.canonical);
  });

  test('finds the code inside a copied chat message', () {
    final message = 'Battle me with «Fuego»:\n\n${full.encode()}\n';
    expect(SharedTeam.find(message), full);
    expect(SharedTeam.find('PKDXB1:broken ${full.encode()}'), full);
    expect(SharedTeam.find('no code here'), isNull);
    expect(SharedTeam.find('PKDXB1:AAAA'), isNull);
  });

  test('codes in the first, longer format still work', () {
    final legacy =
        SharedTeam.legacyPrefix + base64Url.encode(gzip.encode(utf8.encode(full.canonical)));
    expect(SharedTeam.decode(legacy), full);
    expect(SharedTeam.find('Battle me: $legacy'), full);
  });

  test('one team, one code: names and defaults are written one way', () {
    final loose = SharedTeam(
      name: 'Fuego',
      members: [
        const SharedMember(
          pokemonId: 6,
          set: BattleSet(
            species: 'Charizard',
            moves: ['Flamethrower', 'Air Slash'],
            ability: 'Solar Power',
            item: 'Heavy-Duty Boots',
            nature: 'timid',
            evs: {'spa': 252, 'atk': 0},
            ivs: {'hp': 31, 'atk': 0},
          ),
        ),
      ],
    );
    final set = loose.members.single.set;
    expect(set.moves, ['flamethrower', 'airslash']);
    expect((set.ability, set.item, set.nature), ('solarpower', 'heavydutyboots', 'Timid'));
    expect(set.evs, {'spa': 252});
    expect(set.ivs, {'atk': 0});
    expect(SharedTeam.decode(loose.encode()).canonical, loose.canonical);
  });

  test('odd sets survive the compact code', () {
    final odd = SharedTeam(
      name: 'Équipe ñ 🔥',
      members: [
        const SharedMember(
          pokemonId: 10034,
          set: BattleSet(
            species: 'Charizard-Mega-X',
            moves: ['hiddenpowerice', 'dragondance', 'flareblitz'],
            ability: 'toughclaws',
            item: '',
            nature: 'Adamant',
            evs: {'hp': 6, 'atk': 251, 'spe': 1},
            ivs: {'spa': 0, 'spe': 30},
            level: 50,
          ),
        ),
        SharedMember(pokemonId: 26, set: _set('Raichu-Alola')),
      ],
    );
    final code = odd.encode();
    expect(code, startsWith(TeamCode.prefix));
    expect(SharedTeam.decode(code), odd);
  });

  test('a set the tables do not know falls back to the longer format', () {
    final custom = SharedTeam(
      name: 'Custom',
      members: [
        const SharedMember(
          pokemonId: 6,
          set: BattleSet(
            species: 'Charizard',
            moves: ['notarealmove'],
            ability: 'blaze',
            item: '',
            nature: 'Timid',
            evs: {},
          ),
        ),
      ],
    );
    final code = custom.encode();
    expect(code, startsWith(SharedTeam.legacyPrefix));
    expect(SharedTeam.decode(code), custom);
  });

  test('rejects anything that is not a team code', () {
    expect(() => SharedTeam.decode('https://example.com'), throwsFormatException);
    expect(() => SharedTeam.decode('${TeamCode.prefix}not-base64!'), throwsFormatException);
    expect(() => SharedTeam.decode(TeamCode.prefix), throwsFormatException);
    expect(() => SharedTeam.decode(SharedTeam.legacyPrefix), throwsFormatException);
  });

  test('both phones order the match the same way', () {
    final mine = _team('Rojo', [(6, 'Charizard')]);
    final rival = _team('Azul', [(9, 'Blastoise')]);
    final here = BattleMatch(mine, rival);
    final there = BattleMatch(rival, mine);
    expect(here.p1, there.p1);
    expect(here.p2, there.p2);
    expect(here.seed, there.seed);
    expect(here.mySide, isNot(there.mySide));
    expect(here.mine, mine);
    expect(there.mine, rival);
    expect(here.again().seed, isNot(here.seed));
    expect(here.again().seed, there.again().seed);
  });
}
