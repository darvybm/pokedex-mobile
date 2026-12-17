import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/domain/collection.dart';
import 'package:pokedex/domain/pokemon_query.dart';
import 'package:pokedex/domain/pokemon_type.dart';
import 'package:pokedex/domain/region.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/navigation_providers.dart';
import 'package:pokedex/presentation/providers/pokemon_list_provider.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/pop.dart';

/// Pokédex filters: type, generation and collection status. The button
/// shows how many Pokémon match before applying them.
class FilterScreen extends ConsumerStatefulWidget {
  const FilterScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const FilterScreen()));

  @override
  ConsumerState<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends ConsumerState<FilterScreen> {
  late PokemonQuery _draft = ref.read(pokedexQueryProvider);

  void _update(PokemonQuery next) => setState(() => _draft = next);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final count = ref.watch(pokemonCountProvider(_draft)).value;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                children: [
                  ScreenHeader(
                    title: l10n.filterTitle,
                    subtitle: l10n.filterActive(_draft.activeFilterCount),
                    trailing: TextButton(
                      onPressed: _draft.activeFilterCount == 0
                          ? null
                          : () => _update(PokemonQuery(search: _draft.search)),
                      style: TextButton.styleFrom(
                        foregroundColor: PopColors.ink,
                        minimumSize: const Size(48, 44),
                        textStyle: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                      child: Text(l10n.filterClear),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _Section(
                    title: l10n.filterType,
                    value: _draft.type == null ? null : l10n.typeName(_draft.type!),
                    child: GridView.count(
                      crossAxisCount: 6,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 6,
                      crossAxisSpacing: 6,
                      mainAxisExtent: 52,
                      children: [
                        for (final type in PokemonType.values)
                          _TypeButton(
                            type: type,
                            selected: _draft.type == type,
                            onTap: () => _update(
                              _draft.copyWith(type: () => _draft.type == type ? null : type),
                            ),
                          ),
                      ],
                    ),
                  ),
                  _Section(
                    title: l10n.filterGeneration,
                    value: _draft.region == null ? null : l10n.regionName(_draft.region!),
                    child: _ChipGrid(
                      columns: 5,
                      children: [
                        for (final region in Region.values)
                          PopChip(
                            label: LocalizedLabels.romanNumeral(region.generation),
                            selected: _draft.region == region,
                            dense: true,
                            onTap: () => _update(
                              _draft.copyWith(
                                region: () => _draft.region == region ? null : region,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  _Section(
                    title: l10n.collectionTitle,
                    child: _ChipGrid(
                      columns: 3,
                      children: [
                        for (final (filter, label) in [
                          (CollectionFilter.all, l10n.filterAll),
                          (CollectionFilter.caught, l10n.filterCaught),
                          (CollectionFilter.missing, l10n.filterNotCaught),
                        ])
                          PopChip(
                            label: label,
                            selected: _draft.collection == filter,
                            dense: true,
                            onTap: () => _update(_draft.copyWith(collection: filter)),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: PopButton(
                label: count == null
                    ? l10n.filterTitle
                    : l10n.filterShowResults(count, context.formatInteger(count)),
                onPressed: count == 0
                    ? null
                    : () {
                        ref.read(pokedexQueryProvider.notifier).setFilters(_draft);
                        Navigator.of(context).pop();
                      },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, this.value, required this.child});

  final String title;

  /// The current choice, shown on the right of the title.
  final String? value;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 22),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
              ),
            ),
            if (value != null)
              Text(value!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
          ],
        ),
        const SizedBox(height: 10),
        child,
      ],
    ),
  );
}

class _ChipGrid extends StatelessWidget {
  const _ChipGrid({required this.columns, required this.children});

  final int columns;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => GridView.count(
    crossAxisCount: columns,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    mainAxisSpacing: 6,
    crossAxisSpacing: 6,
    mainAxisExtent: 44,
    children: children,
  );
}

class _TypeButton extends StatelessWidget {
  const _TypeButton({required this.type, required this.selected, required this.onTap});

  final PokemonType type;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: context.l10n.typeName(type),
    excludeSemantics: true,
    child: Material(
      color: selected ? PopColors.ink : PopColors.surface,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Center(child: TypeIcon(type: type, size: 34)),
      ),
    ),
  );
}
