import 'package:flutter/foundation.dart';

import 'package:pokedex/domain/pokemon_type.dart';

/// Filters for a paginated catalog listing. Value-equal, so it can key
/// a provider family.
@immutable
class PokemonQuery {
  const PokemonQuery({this.search = '', this.type, this.favoritesOnly = false});

  /// Free text: part of a name, or a Pokédex number (`25`, `#025`).
  final String search;
  final PokemonType? type;
  final bool favoritesOnly;

  PokemonQuery copyWith({String? search, PokemonType? Function()? type, bool? favoritesOnly}) =>
      PokemonQuery(
        search: search ?? this.search,
        type: type != null ? type() : this.type,
        favoritesOnly: favoritesOnly ?? this.favoritesOnly,
      );

  @override
  bool operator ==(Object other) =>
      other is PokemonQuery &&
      other.search == search &&
      other.type == type &&
      other.favoritesOnly == favoritesOnly;

  @override
  int get hashCode => Object.hash(search, type, favoritesOnly);
}
