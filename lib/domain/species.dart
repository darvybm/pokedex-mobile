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

  /// Regional forms only (Alola, Galar, Hisui, Paldea).
  List<SpeciesVariety> get regionalForms =>
      varieties.where((v) => !v.isDefault && v.region != null).toList();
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
