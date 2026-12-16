import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/data/remote/parsers.dart';

Map<String, dynamic> _entry(String text, String language, String version) => {
  'flavor_text': text,
  'language': {'name': language, 'url': ''},
  'version': {'name': version, 'url': ''},
};

Map<String, dynamic> _named(String name) => {'name': name, 'url': ''};

void main() {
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
