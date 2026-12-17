import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/domain/pokemon_query.dart';
import 'package:pokedex/domain/pokemon_type.dart';
import 'package:pokedex/domain/region.dart';

/// Sections of the bottom navigation bar.
enum ShellTab { home, pokedex, collection, teams }

class ShellTabNotifier extends Notifier<ShellTab> {
  @override
  ShellTab build() => ShellTab.home;

  void select(ShellTab tab) => state = tab;
}

final shellTabProvider = NotifierProvider<ShellTabNotifier, ShellTab>(ShellTabNotifier.new);

/// Search and filters of the Pokédex tab, shared so the home search
/// field can open the Pokédex with a query.
class PokedexQueryNotifier extends Notifier<PokemonQuery> {
  @override
  PokemonQuery build() => const PokemonQuery();

  void setSearch(String search) => state = state.copyWith(search: search);

  void setType(PokemonType? type) => state = state.copyWith(type: () => type);

  /// Applies the type, region and collection filters of [filters], keeping
  /// the current search text.
  void setFilters(PokemonQuery filters) => state = state.copyWith(
    type: () => filters.type,
    region: () => filters.region,
    collection: filters.collection,
  );

  void clear() => state = const PokemonQuery();
}

final pokedexQueryProvider = NotifierProvider<PokedexQueryNotifier, PokemonQuery>(
  PokedexQueryNotifier.new,
);

/// Region shown in the Collection tab, shared so the Regions screen can
/// open the collection at a region.
class CollectionRegionNotifier extends Notifier<Region> {
  @override
  Region build() => Region.kanto;

  void select(Region region) => state = region;
}

final collectionRegionProvider = NotifierProvider<CollectionRegionNotifier, Region>(
  CollectionRegionNotifier.new,
);
