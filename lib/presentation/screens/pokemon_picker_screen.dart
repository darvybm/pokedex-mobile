import 'package:flutter/material.dart';

import 'package:pokedex/domain/pokemon_query.dart';
import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/widgets/pokemon_paged_grid.dart';
import 'package:pokedex/presentation/widgets/pop.dart';
import 'package:pokedex/presentation/widgets/search_field.dart';

/// Searchable grid that returns the Pokémon the user taps.
class PokemonPickerScreen extends StatefulWidget {
  const PokemonPickerScreen({super.key, required this.title});

  final String title;

  static Future<PokemonSummary?> pick(BuildContext context, {required String title}) =>
      Navigator.of(
        context,
      ).push<PokemonSummary>(MaterialPageRoute(builder: (_) => PokemonPickerScreen(title: title)));

  @override
  State<PokemonPickerScreen> createState() => _PokemonPickerScreenState();
}

class _PokemonPickerScreenState extends State<PokemonPickerScreen> {
  PokemonQuery _query = const PokemonQuery();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
              child: Column(
                children: [
                  ScreenHeader(title: widget.title),
                  const SizedBox(height: 14),
                  SearchField(
                    onChanged: (search) => setState(() => _query = _query.copyWith(search: search)),
                  ),
                ],
              ),
            ),
            TypeFilterBar(
              selected: _query.type,
              onChanged: (type) => setState(() => _query = _query.copyWith(type: () => type)),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: PokemonPagedGrid(
                query: _query,
                emptyMessage: l10n.emptySearch,
                onSelected: (pokemon) => Navigator.of(context).pop(pokemon),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
