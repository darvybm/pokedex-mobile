import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/domain/pokemon_query.dart';
import 'package:pokedex/domain/pokemon_type.dart';

/// Sections of the bottom navigation bar.
enum ShellTab { home, pokedex, collection, teams }

class ShellTabNotifier extends Notifier<ShellTab> {
  @override
  ShellTab build() => ShellTab.home;

  void select(ShellTab tab) => state = tab;
}

final shellTabProvider = NotifierProvider<ShellTabNotifier, ShellTab>(ShellTabNotifier.new);

/// Search and type filter of the Pokédex tab, shared so the home search
/// field can open the Pokédex with a query.
class PokedexQueryNotifier extends Notifier<PokemonQuery> {
  @override
  PokemonQuery build() => const PokemonQuery();

  void setSearch(String search) => state = state.copyWith(search: search);

  void setType(PokemonType? type) => state = state.copyWith(type: () => type);

  void clear() => state = const PokemonQuery();
}

final pokedexQueryProvider = NotifierProvider<PokedexQueryNotifier, PokemonQuery>(
  PokedexQueryNotifier.new,
);
