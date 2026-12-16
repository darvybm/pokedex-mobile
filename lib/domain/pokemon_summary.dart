import 'package:flutter/foundation.dart';

import 'package:pokedex/domain/pokemon_type.dart';
import 'package:pokedex/domain/sprites.dart';

/// The lightweight entry stored in the local catalog and shown in lists.
@immutable
class PokemonSummary {
  const PokemonSummary({required this.id, required this.name, required this.types});

  /// Ids from here on are alternate forms (megas, regional forms…), not
  /// National Pokédex entries.
  static const firstAlternateFormId = 10000;

  final int id;

  /// API slug, e.g. `mr-mime`. Use `displayName` from the presentation layer to show it.
  final String name;

  /// Primary type first. Empty only if the catalog has no type data for it.
  final List<PokemonType> types;

  String get artworkUrl => Sprites.officialArtwork(id);

  bool get isAlternateForm => id >= firstAlternateFormId;

  @override
  bool operator ==(Object other) =>
      other is PokemonSummary &&
      other.id == id &&
      other.name == name &&
      listEquals(other.types, types);

  @override
  int get hashCode => Object.hash(id, name, Object.hashAll(types));

  @override
  String toString() => 'PokemonSummary($id, $name, $types)';
}
