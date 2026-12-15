import 'package:flutter/material.dart';

import 'package:pokedex/domain/pokemon_query.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/widgets/pokemon_paged_grid.dart';
import 'package:pokedex/presentation/widgets/search_filter_bar.dart';

/// Searchable, filterable listing of the catalog. Also used for favorites.
class PokedexScreen extends StatefulWidget {
  const PokedexScreen({super.key, this.favoritesOnly = false});

  final bool favoritesOnly;

  @override
  State<PokedexScreen> createState() => _PokedexScreenState();
}

class _PokedexScreenState extends State<PokedexScreen> {
  late PokemonQuery _query = PokemonQuery(favoritesOnly: widget.favoritesOnly);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isFiltered = _query.search.isNotEmpty || _query.type != null;
    return Scaffold(
      appBar: AppBar(title: Text(widget.favoritesOnly ? l10n.favoritesTitle : l10n.appTitle)),
      body: Column(
        children: [
          SearchFilterBar(
            selectedType: _query.type,
            onSearchChanged: (search) => setState(() => _query = _query.copyWith(search: search)),
            onTypeChanged: (type) => setState(() => _query = _query.copyWith(type: () => type)),
          ),
          Expanded(
            child: PokemonPagedGrid(
              query: _query,
              emptyMessage: widget.favoritesOnly && !isFiltered
                  ? l10n.emptyFavorites
                  : l10n.emptySearch,
            ),
          ),
        ],
      ),
    );
  }
}
