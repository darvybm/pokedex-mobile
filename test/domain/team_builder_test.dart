import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/domain/pokemon.dart';
import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/domain/pokemon_type.dart';
import 'package:pokedex/domain/species_stats.dart';
import 'package:pokedex/domain/team_builder.dart';

void main() {
  // Every single type and every pair, two of each, with fictitious ids.
  final catalog = <PokemonSummary>[];
  final stats = <int, SpeciesStats>{};
  var id = 1;
  void add(List<PokemonType> types, {int total = 520, bool legendary = false}) {
    catalog.add(PokemonSummary(id: id, name: 'mon-$id', types: types));
    stats[id] = SpeciesStats(
      id: id,
      stats: {StatKind.hp: total},
      isLegendary: legendary,
      isMythical: false,
    );
    id++;
  }

  for (final a in PokemonType.values) {
    add([a]);
    add([a], total: 300); // Not fully grown.
    for (final b in PokemonType.values) {
      if (b.index > a.index) add([a, b]);
    }
  }
  add([PokemonType.dragon, PokemonType.psychic], total: 680, legendary: true);
  final legendary = id - 1;

  TeamBuilder builder(int seed) => TeamBuilder(catalog, stats: stats, random: math.Random(seed));

  test('a random team has six different, fully grown, non-legendary Pokémon', () {
    for (var seed = 0; seed < 20; seed++) {
      final team = builder(seed).random();
      expect(team, hasLength(6));
      expect({for (final p in team) p.id}, hasLength(6));
      for (final p in team) {
        expect(p.id, isNot(legendary));
        expect(stats[p.id]!.total, greaterThanOrEqualTo(TeamBuilder.strongTotal));
      }
      // Varied: no main type twice.
      expect({for (final p in team) p.types.first}, hasLength(6));
    }
  });

  test('a team around a Pokémon starts with it and covers its weak spots', () {
    final charizard = catalog.firstWhere(
      (p) =>
          p.types.length == 2 &&
          p.types.contains(PokemonType.fire) &&
          p.types.contains(PokemonType.flying),
    );
    final team = builder(3).around(charizard);
    expect(team.first, charizard);
    expect(team, hasLength(6));
    // Rock hits it four times as hard: someone resists rock.
    expect(
      team
          .skip(1)
          .any(
            (p) => p.types.any(
              (t) => {PokemonType.fighting, PokemonType.ground, PokemonType.steel}.contains(t),
            ),
          ),
      isTrue,
    );
  });

  test('a team of a type has that type in every member', () {
    for (final type in PokemonType.values) {
      final team = builder(type.index).ofType(type);
      expect(team, hasLength(6));
      expect(team.every((p) => p.types.contains(type)), isTrue);
    }
  });

  test('without stats it still builds from the whole Pokédex', () {
    final team = TeamBuilder(catalog, random: math.Random(1)).random();
    expect(team, hasLength(6));
  });
}
