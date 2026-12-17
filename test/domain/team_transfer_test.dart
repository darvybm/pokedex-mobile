import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/domain/battle/battle_set.dart';
import 'package:pokedex/domain/battle/team_transfer.dart';
import 'package:pokedex/domain/team.dart';

void main() {
  const set = BattleSet(
    species: 'Raichu-Alola',
    moves: ['thunderbolt', 'psychic'],
    ability: 'surgesurfer',
    item: 'lifeorb',
    nature: 'Timid',
    evs: {'spa': 252, 'spe': 252},
    ivs: {'atk': 0},
    level: 50,
  );

  test('a teams file keeps names, colors, members and sets', () {
    final text = TeamFile.encode(const [
      TransferTeam(
        name: 'Alola',
        color: TeamColor.pink,
        members: [
          TransferMember(pokemonId: 10100, set: set),
          TransferMember(pokemonId: 25),
        ],
      ),
      TransferTeam(name: 'Vacío', members: []),
    ]);
    expect(TeamFile.looksLike(text), isTrue);

    final teams = TeamFile.decode(text);
    expect(teams.map((t) => t.name), ['Alola', 'Vacío']);
    expect(teams.first.color, TeamColor.pink);
    expect(teams.last.color, isNull);
    expect(teams.first.members.map((m) => m.pokemonId), [10100, 25]);
    expect(teams.first.members.first.set, set);
    expect(teams.first.members.last.set, isNull);
  });

  test('rejects other files and newer versions', () {
    expect(() => TeamFile.decode('{"format": "other", "teams": []}'), throwsFormatException);
    expect(
      () => TeamFile.decode('{"format": "pokedex-teams", "version": 99, "teams": []}'),
      throwsFormatException,
    );
    expect(() => TeamFile.decode('{not json'), throwsFormatException);
    expect(TeamFile.looksLike('PKDX2:abc'), isFalse);
  });
}
