import 'package:flutter/foundation.dart';

import 'package:pokedex/domain/pokemon_type.dart';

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
    required this.gallery,
    this.baseExperience,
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

  /// Every artwork variant PokeAPI has for this Pokémon, in display order.
  final List<GalleryImage> gallery;

  /// Experience given for defeating it; `null` for some newer forms.
  final int? baseExperience;

  double get heightMetres => heightDecimetres / 10;

  double get weightKilograms => weightHectograms / 10;

  int get baseStatTotal => stats.fold(0, (sum, stat) => sum + stat.baseValue);

  /// Highest base stat of the six, used to scale stat bars.
  int get highestBaseStat =>
      stats.fold(0, (max, stat) => stat.baseValue > max ? stat.baseValue : max);

  int baseStat(StatKind kind) => stats
      .firstWhere((s) => s.kind == kind, orElse: () => PokemonStat(kind: kind, baseValue: 0))
      .baseValue;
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
  const PokemonStat({required this.kind, required this.baseValue, this.effort = 0});

  /// Highest possible base stat in the main series.
  static const maxBaseValue = 255;

  final StatKind kind;
  final int baseValue;

  /// Effort values a trainer's Pokémon gains for defeating this one.
  final int effort;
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

/// Artwork families shown as filters in the gallery.
enum GallerySource { officialArtwork, home, dreamWorld }

/// One artwork variant, e.g. the shiny HOME render.
@immutable
class GalleryImage {
  const GalleryImage({
    required this.source,
    required this.url,
    this.shiny = false,
    this.female = false,
  });

  final GallerySource source;
  final String url;
  final bool shiny;
  final bool female;

  /// Dream World artwork is vector.
  bool get isSvg => url.toLowerCase().endsWith('.svg');
}
