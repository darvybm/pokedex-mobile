import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/navigation_providers.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/presentation/screens/filter_screen.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/pokemon_paged_grid.dart';
import 'package:pokedex/presentation/widgets/pop.dart';
import 'package:pokedex/presentation/widgets/search_field.dart';

/// The Pokédex tab: search by name or number, filters, paged grid.
class PokedexScreen extends ConsumerStatefulWidget {
  const PokedexScreen({super.key});

  @override
  ConsumerState<PokedexScreen> createState() => _PokedexScreenState();
}

class _PokedexScreenState extends ConsumerState<PokedexScreen> {
  late final _search = TextEditingController(text: ref.read(pokedexQueryProvider).search);

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final query = ref.watch(pokedexQueryProvider);
    final notifier = ref.read(pokedexQueryProvider.notifier);
    final count = ref.watch(catalogCountProvider).value;

    // The home search field can change the query while this tab is hidden.
    ref.listen(pokedexQueryProvider.select((q) => q.search), (_, search) {
      if (_search.text != search) _search.text = search;
    });

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
            child: Column(
              children: [
                ScreenHeader(
                  title: l10n.tabPokedex,
                  showBack: false,
                  trailing: count == null
                      ? null
                      : Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: PopColors.surface,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            context.formatInteger(count),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: PopColors.muted,
                            ),
                          ),
                        ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: SearchField(controller: _search, onChanged: notifier.setSearch),
                    ),
                    const SizedBox(width: 8),
                    Badge(
                      isLabelVisible: query.activeFilterCount > 0,
                      label: Text('${query.activeFilterCount}'),
                      backgroundColor: PopColors.coralDark,
                      child: RoundButton(
                        icon: Icons.tune_rounded,
                        tooltip: l10n.filterOpen,
                        size: 52,
                        background: query.activeFilterCount > 0 ? PopColors.ink : PopColors.surface,
                        foreground: query.activeFilterCount > 0 ? PopColors.white : PopColors.ink,
                        onPressed: () => FilterScreen.open(context),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          TypeFilterBar(selected: query.type, onChanged: notifier.setType),
          const SizedBox(height: 14),
          Expanded(
            child: PokemonPagedGrid(
              query: query,
              emptyMessage: l10n.emptySearch,
              emptyActionLabel: l10n.showAll,
              onEmptyAction: () {
                _search.clear();
                notifier.clear();
              },
            ),
          ),
        ],
      ),
    );
  }
}
