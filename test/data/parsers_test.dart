import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/data/remote/parsers.dart';
import 'package:pokedex/domain/pokemon.dart';

Map<String, dynamic> _entry(String text, String language, String version) => {
  'flavor_text': text,
  'language': {'name': language, 'url': ''},
  'version': {'name': version, 'url': ''},
};

Map<String, dynamic> _named(String name) => {'name': name, 'url': ''};

Map<String, dynamic> _learned(String game, int gameId, String method, int level) => {
  'version_group': {'name': game, 'url': 'https://pokeapi.co/api/v2/version-group/$gameId/'},
  'move_learn_method': _named(method),
  'level_learned_at': level,
};

void main() {
  test('keeps moves per game, newest first, and skips games without learn data', () {
    final pokemon = PokeApiParsers.pokemon({
      'id': 254,
      'name': 'sceptile',
      'species': {'url': 'https://pokeapi.co/api/v2/pokemon-species/254/'},
      'types': <dynamic>[],
      'height': 17,
      'weight': 522,
      'abilities': <dynamic>[],
      'stats': <dynamic>[],
      'sprites': <String, dynamic>{},
      'moves': [
        {
          'move': _named('leaf-blade'),
          'version_group_details': [
            _learned('ruby-sapphire', 5, 'level-up', 29),
            _learned('scarlet-violet', 25, 'level-up', 0),
            _learned('red-green-japan', 28, 'level-up', 99),
            _learned('legends-za', 31, 'level-up', 38),
            _learned('champions', 32, 'train', 0),
          ],
        },
        {
          'move': _named('earthquake'),
          'version_group_details': [_learned('scarlet-violet', 25, 'machine', 0)],
        },
      ],
    });

    expect(pokemon.moveGames, ['legends-za', 'scarlet-violet', 'ruby-sapphire', 'red-green-japan']);
    expect(pokemon.defaultMoveGame, 'legends-za');
    final violet = pokemon.movesIn('scarlet-violet');
    expect(violet.map((m) => (m.name, m.method, m.onEvolution)), [
      ('leaf-blade', MoveLearnMethod.levelUp, true),
      ('earthquake', MoveLearnMethod.machine, false),
    ]);
    expect(pokemon.movesIn('legends-za').single.level, 38);
  });

  group('species', () {
    final json = <String, dynamic>{
      'id': 1,
      'genera': <dynamic>[],
      'names': <dynamic>[],
      'flavor_text_entries': [
        _entry('Old English text.', 'en', 'red'),
        _entry('Texto viejo.', 'es', 'x'),
        _entry('Texto nuevo.', 'es', 'scarlet'),
        _entry('Repeated.', 'es', 'scarlet'),
      ],
      'evolution_chain': {'url': 'https://pokeapi.co/api/v2/evolution-chain/1/'},
      'is_legendary': false,
      'is_mythical': false,
      'is_baby': false,
      'varieties': <dynamic>[],
      'capture_rate': 45,
      'base_happiness': 50,
      'growth_rate': _named('medium-slow'),
      'egg_groups': [_named('monster'), _named('plant')],
      'gender_rate': 1,
      'hatch_counter': 20,
      'habitat': _named('grassland'),
      'color': _named('green'),
      'shape': _named('quadruped'),
    };

    test('reads training and breeding data', () {
      final species = PokeApiParsers.species(json, 'es');
      expect(species.captureRate, 45);
      expect(species.baseHappiness, 50);
      expect(species.growthRate, 'medium-slow');
      expect(species.eggGroups, ['monster', 'plant']);
      expect(species.femaleRatio, 0.125);
      expect(species.isGenderless, isFalse);
      expect(species.hatchCounter, 20);
      expect(species.habitat, 'grassland');
      expect(species.color, 'green');
    });

    test('lists one Pokédex entry per game, newest first, in the right language', () {
      final es = PokeApiParsers.species(json, 'es').entries;
      expect(es.map((e) => e.version), ['scarlet', 'x']);
      expect(es.first.text, 'Repeated.');

      final en = PokeApiParsers.species(json, 'en').entries;
      expect(en.map((e) => e.version), ['red']);
    });

    test('treats a missing gender rate as genderless', () {
      final species = PokeApiParsers.species({...json, 'gender_rate': -1}, 'es');
      expect(species.isGenderless, isTrue);
      expect(species.femaleRatio, 0);
    });
  });
}
