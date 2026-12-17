import 'package:flutter/foundation.dart';

import 'package:pokedex/domain/collection.dart';
import 'package:pokedex/domain/pokemon_type.dart';
import 'package:pokedex/domain/region.dart';

/// Filters for a paginated catalog listing. Value-equal, so it can key
/// a provider family.
@immutable
class PokemonQuery {
  const PokemonQuery({
    this.search = '',
    this.type,
    this.region,
    this.collection = CollectionFilter.all,
    this.favoritesOnly = false,
  });

  /// Free text: part of a name, or a Pokédex number (`25`, `#025`).
  final String search;
  final PokemonType? type;

  /// Only Pokémon introduced in this region's generation.
  final Region? region;

  /// Narrows the list by what the user marked in their collection.
  final CollectionFilter collection;
  final bool favoritesOnly;

  /// Filters set on the filter screen (type, region, collection).
  int get activeFilterCount =>
      (type != null ? 1 : 0) +
      (region != null ? 1 : 0) +
      (collection != CollectionFilter.all ? 1 : 0);

  PokemonQuery copyWith({
    String? search,
    PokemonType? Function()? type,
    Region? Function()? region,
    CollectionFilter? collection,
    bool? favoritesOnly,
  }) => PokemonQuery(
    search: search ?? this.search,
    type: type != null ? type() : this.type,
    region: region != null ? region() : this.region,
    collection: collection ?? this.collection,
    favoritesOnly: favoritesOnly ?? this.favoritesOnly,
  );

  @override
  bool operator ==(Object other) =>
      other is PokemonQuery &&
      other.search == search &&
      other.type == type &&
      other.region == region &&
      other.collection == collection &&
      other.favoritesOnly == favoritesOnly;

  @override
  int get hashCode => Object.hash(search, type, region, collection, favoritesOnly);
}
