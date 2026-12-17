import 'package:flutter/foundation.dart';

import 'package:pokedex/domain/pokemon_type.dart';

/// Localized species information from `/pokemon-species/{id}`.
@immutable
class PokemonSpecies {
  const PokemonSpecies({
    required this.id,
    required this.localizedName,
    required this.genus,
    required this.description,
    required this.evolutionChainId,
    required this.isLegendary,
    required this.isMythical,
    required this.isBaby,
    required this.varieties,
    this.captureRate,
    this.baseHappiness,
    this.growthRate,
    this.eggGroups = const [],
    this.genderRate = -1,
    this.hatchCounter,
    this.habitat,
    this.color,
    this.shape,
    this.entries = const [],
  });

  final int id;
  final String? localizedName;

  /// E.g. "Mouse Pokémon" / "Pokémon Ratón".
  final String? genus;
  final String? description;
  final int? evolutionChainId;
  final bool isLegendary;
  final bool isMythical;
  final bool isBaby;

  /// Alternate forms with their own Pokémon entry, e.g. `raichu-alola`.
  final List<SpeciesVariety> varieties;

  /// 3 (hardest) to 255 (easiest).
  final int? captureRate;
  final int? baseHappiness;

  /// API slugs, e.g. `medium-slow`, `monster`, `grassland`, `yellow`, `quadruped`.
  final String? growthRate;
  final List<String> eggGroups;
  final String? habitat;
  final String? color;
  final String? shape;

  /// Chance of being female in eighths; -1 when genderless.
  final int genderRate;

  /// Egg cycles; each takes about 257 steps (255 before Gen 8, 128 in Gen 9).
  final int? hatchCounter;

  /// Pokédex text per game, newest first, in the user's language when
  /// available and in English otherwise.
  final List<DexEntry> entries;

  bool get isGenderless => genderRate < 0;

  /// 0 to 1.
  double get femaleRatio => isGenderless ? 0 : genderRate / 8;

  /// Regional forms only (Alola, Galar, Hisui, Paldea).
  List<SpeciesVariety> get regionalForms =>
      varieties.where((v) => !v.isDefault && v.region != null).toList();
}

/// The Pokédex text one game shows for a species.
@immutable
class DexEntry {
  const DexEntry({required this.version, required this.text});

  /// Version slug, e.g. `scarlet`.
  final String version;
  final String text;
}

/// A form of a species, backed by its own `/pokemon/{id}` entry.
@immutable
class SpeciesVariety {
  const SpeciesVariety({required this.pokemonId, required this.name, required this.isDefault});

  static const regions = ['alola', 'galar', 'hisui', 'paldea'];

  final int pokemonId;

  /// API slug, e.g. `raichu-alola`.
  final String name;
  final bool isDefault;

  /// Mega Evolutions, e.g. `charizard-mega-x`.
  bool get isMega => name.contains('-mega');

  /// The region in the slug for regional forms, otherwise `null`.
  String? get region {
    for (final region in regions) {
      if (name.endsWith('-$region') || name.contains('-$region-')) return region;
    }
    return null;
  }
}

/// Localized move information from `/move/{name}`.
@immutable
class MoveDetails {
  const MoveDetails({
    required this.name,
    required this.localizedName,
    required this.type,
    required this.damageClass,
    required this.power,
    required this.accuracy,
    required this.pp,
    required this.description,
    required this.learnedBy,
  });

  final String name;
  final String? localizedName;
  final PokemonType? type;
  final MoveDamageClass damageClass;
  final int? power;
  final int? accuracy;
  final int? pp;
  final String? description;

  /// National Pokédex numbers of the Pokémon that can learn it.
  final List<int> learnedBy;
}

/// Localized ability information from `/ability/{name}`.
@immutable
class AbilityDetails {
  const AbilityDetails({
    required this.name,
    required this.localizedName,
    required this.description,
  });

  final String name;
  final String? localizedName;
  final String? description;
}

enum MoveDamageClass {
  physical,
  special,
  status,
  unknown;

  static MoveDamageClass fromName(String? name) => switch (name) {
    'physical' => physical,
    'special' => special,
    'status' => status,
    _ => unknown,
  };
}
