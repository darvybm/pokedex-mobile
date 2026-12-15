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
  });

  final int id;
  final String? localizedName;

  /// E.g. "Mouse Pokémon" / "Pokémon Ratón".
  final String? genus;
  final String? description;
  final int? evolutionChainId;
  final bool isLegendary;
  final bool isMythical;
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
  });

  final String name;
  final String? localizedName;
  final PokemonType? type;
  final MoveDamageClass damageClass;
  final int? power;
  final int? accuracy;
  final int? pp;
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
