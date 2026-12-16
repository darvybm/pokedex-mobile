import 'package:flutter_test/flutter_test.dart';

import 'package:pokedex/domain/pokemon.dart';
import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/domain/pokemon_type.dart';
import 'package:pokedex/domain/species_stats.dart';
import 'package:pokedex/domain/team_analysis.dart';

typedef _Stats = (int, int, int, int, int, int);

Pokemon _pokemon(int id, String name, List<PokemonType> types, _Stats stats) {
  final (hp, attack, defense, spAttack, spDefense, speed) = stats;
  final values = [hp, attack, defense, spAttack, spDefense, speed];
  return Pokemon(
    id: id,
    name: name,
    speciesId: id,
    types: types,
    heightDecimetres: 1,
    weightHectograms: 1,
    abilities: const [],
    stats: [
      for (final (i, kind) in StatKind.values.indexed)
        PokemonStat(kind: kind, baseValue: values[i]),
    ],
    moves: const [],
    gallery: const [],
  );
}

SpeciesStats _speciesStats(int id, int total, {bool legendary = false}) =>
    SpeciesStats(id: id, stats: {StatKind.hp: total}, isLegendary: legendary, isMythical: false);

void main() {
  // The team used in the design: Pikachu, Charizard, Bulbasaur, Heracross.
  final pikachu = _pokemon(25, 'pikachu', [PokemonType.electric], (35, 55, 40, 50, 50, 90));
  final charizard = _pokemon(
    6,
    'charizard',
    [PokemonType.fire, PokemonType.flying],
    (78, 84, 78, 109, 85, 100),
  );
  final bulbasaur = _pokemon(
    1,
    'bulbasaur',
    [PokemonType.grass, PokemonType.poison],
    (45, 49, 49, 65, 65, 45),
  );
  final heracross = _pokemon(
    214,
    'heracross',
    [PokemonType.bug, PokemonType.fighting],
    (80, 125, 75, 40, 95, 85),
  );

  final analysis = TeamAnalysis([pikachu, charizard, bulbasaur, heracross], freeSlots: 2);

  group('TeamAnalysis', () {
    test('summarises types, coverage and stats', () {
      expect(analysis.types, hasLength(7));
      expect(analysis.coverage, hasLength(13));
      expect(PokemonType.values.where((t) => !analysis.coverage.contains(t)), [
        PokemonType.fire,
        PokemonType.electric,
        PokemonType.poison,
        PokemonType.ghost,
        PokemonType.dragon,
      ]);
      expect(analysis.averageTotal, 418);
      expect(analysis.averageStat(StatKind.hp), 60);
      expect(analysis.leader(StatKind.attack), heracross);
      expect(analysis.leader(StatKind.speed), charizard);
    });

    test('says who hits each type and which type would close the gaps', () {
      expect(analysis.uncovered, hasLength(5));
      expect(TeamAnalysis.hittingType(charizard, PokemonType.grass), PokemonType.fire);
      expect(TeamAnalysis.hittingType(charizard, PokemonType.fighting), PokemonType.flying);
      expect(TeamAnalysis.hittingType(pikachu, PokemonType.fire), isNull);
      final suggestion = analysis.coverageSuggestion!;
      expect(suggestion.type, PokemonType.ground);
      expect(suggestion.covers, [PokemonType.fire, PokemonType.electric, PokemonType.poison]);
    });

    test('orders the defensive table from most to least dangerous', () {
      expect(analysis.dangers.map((e) => e.type), [
        PokemonType.psychic,
        PokemonType.flying,
        PokemonType.fire,
        PokemonType.rock,
        PokemonType.ice,
        PokemonType.water,
        PokemonType.electric,
        PokemonType.ground,
        PokemonType.fairy,
      ]);
      expect(analysis.safeTypes, hasLength(9));
      final flying = analysis.dangers[1];
      expect(flying.multipliers, [0.5, 1, 2, 4]);
      expect(flying.weakCount, 2);
      expect(flying.resistCount, 1);
    });

    test('threats are types more members are weak to than resist', () {
      expect(analysis.threats, [
        PokemonType.psychic,
        PokemonType.flying,
        PokemonType.fire,
        PokemonType.rock,
        PokemonType.ice,
      ]);
    });

    test('finds ×4 weaknesses and who resists them', () {
      final critical = analysis.criticalWeaknesses;
      expect(critical, hasLength(2));
      expect(critical[0].member, heracross);
      expect(critical[0].type, PokemonType.flying);
      expect(critical[0].resisters, [pikachu]);
      expect(critical[1].member, charizard);
      expect(critical[1].type, PokemonType.rock);
      expect(critical[1].resisters, isEmpty);
    });

    test('splits attackers and orders by speed', () {
      expect(analysis.physicalAttackers, [pikachu, heracross]);
      expect(analysis.specialAttackers, [charizard, bulbasaur]);
      expect(analysis.speedOrder, [charizard, pikachu, heracross, bulbasaur]);
    });

    test('suggests Steel and Water for the two free slots', () {
      final suggestions = analysis.suggestions;
      expect(suggestions.map((s) => s.type), [PokemonType.steel, PokemonType.water]);
      expect(suggestions.first.resists, [
        PokemonType.psychic,
        PokemonType.flying,
        PokemonType.rock,
        PokemonType.ice,
      ]);
      expect(analysis.threatsCoveredBySuggestions, 5);
    });

    test('suggests nothing when the team is full or has no threats', () {
      expect(TeamAnalysis([pikachu, charizard, bulbasaur, heracross]).suggestions, isEmpty);
      expect(TeamAnalysis(const []).threats, isEmpty);
      expect(TeamAnalysis(const []).averageTotal, 0);
    });

    test('recommends Pokémon that resist the threats, strongest first', () {
      const empoleon = PokemonSummary(
        id: 395,
        name: 'empoleon',
        types: [PokemonType.water, PokemonType.steel],
      );
      const metagross = PokemonSummary(
        id: 376,
        name: 'metagross',
        types: [PokemonType.steel, PokemonType.psychic],
      );
      const magnemite = PokemonSummary(
        id: 81,
        name: 'magnemite',
        types: [PokemonType.electric, PokemonType.steel],
      );
      const dialga = PokemonSummary(
        id: 483,
        name: 'dialga',
        types: [PokemonType.steel, PokemonType.dragon],
      );
      const caterpie = PokemonSummary(id: 10, name: 'caterpie', types: [PokemonType.bug]);

      final recs = analysis.recommend(
        [caterpie, magnemite, metagross, empoleon, dialga],
        stats: {
          10: _speciesStats(10, 195),
          81: _speciesStats(81, 325),
          376: _speciesStats(376, 600),
          395: _speciesStats(395, 530),
          483: _speciesStats(483, 680, legendary: true),
        },
      );

      // Dialga is legendary; Caterpie resists nothing relevant.
      expect(recs.map((r) => r.pokemon.name), ['empoleon', 'metagross', 'magnemite']);
      expect(recs.first.total, 530);
      expect(recs.first.resists, [
        PokemonType.psychic,
        PokemonType.flying,
        PokemonType.rock,
        PokemonType.ice,
      ]);
    });

    test('recommendations still work without stats', () {
      const empoleon = PokemonSummary(
        id: 395,
        name: 'empoleon',
        types: [PokemonType.water, PokemonType.steel],
      );
      final recs = analysis.recommend([
        empoleon,
        const PokemonSummary(id: 25, name: 'pikachu', types: [PokemonType.electric]),
      ]);
      // Pikachu is already in the team.
      expect(recs.map((r) => r.pokemon.id), [395]);
      expect(recs.single.total, isNull);
    });
  });
}
