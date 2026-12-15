import 'package:flutter/foundation.dart';

import 'package:pokedex/domain/pokemon_type.dart';
import 'package:pokedex/domain/sprites.dart';

/// Full data for one Pokémon, from the `/pokemon/{id}` endpoint.
@immutable
class Pokemon {
  const Pokemon({
    required this.id,
    required this.name,
    required this.speciesId,
    required this.types,
    required this.heightDecimetres,
    required this.weightHectograms,
    required this.abilities,
    required this.stats,
    required this.moves,
  });

  final int id;
  final String name;
  final int speciesId;
  final List<PokemonType> types;
  final int heightDecimetres;
  final int weightHectograms;
  final List<PokemonAbility> abilities;
  final List<PokemonStat> stats;

  /// Sorted: level-up moves by level, then machine, egg, tutor and other.
  final List<PokemonMoveEntry> moves;

  double get heightMetres => heightDecimetres / 10;

  double get weightKilograms => weightHectograms / 10;

  int get baseStatTotal => stats.fold(0, (sum, stat) => sum + stat.baseValue);

  List<String> get artworkUrls => [
    Sprites.officialArtwork(id),
    Sprites.officialArtworkShiny(id),
    Sprites.home(id),
    Sprites.homeShiny(id),
  ];
}

@immutable
class PokemonAbility {
  const PokemonAbility({required this.name, required this.isHidden});

  final String name;
  final bool isHidden;
}

enum StatKind {
  hp('hp'),
  attack('attack'),
  defense('defense'),
  specialAttack('special-attack'),
  specialDefense('special-defense'),
  speed('speed');

  const StatKind(this.apiName);

  final String apiName;

  static StatKind? fromApiName(String name) {
    for (final kind in values) {
      if (kind.apiName == name) return kind;
    }
    return null;
  }
}

@immutable
class PokemonStat {
  const PokemonStat({required this.kind, required this.baseValue});

  /// Highest possible base stat in the main series.
  static const maxBaseValue = 255;

  final StatKind kind;
  final int baseValue;
}

/// Learn methods in display order.
enum MoveLearnMethod { levelUp, machine, egg, tutor, other }

@immutable
class PokemonMoveEntry {
  const PokemonMoveEntry({required this.name, required this.method, required this.level});

  final String name;
  final MoveLearnMethod method;

  /// Level at which the move is learned; 0 when not learned by level-up.
  final int level;
}
