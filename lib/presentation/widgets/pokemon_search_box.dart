import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/domain/pokemon_query.dart';
import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/presentation/formatters.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/pokemon_list_provider.dart';
import 'package:pokedex/presentation/screens/teams/team_widgets.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/search_field.dart';

/// Search box that lists the first matches while typing. Tapping one calls
/// [onSelected]; submitting, or "see all", calls [onSeeAll] when given.
class PokemonSearchBox extends ConsumerStatefulWidget {
  const PokemonSearchBox({super.key, required this.onSelected, this.onSeeAll, this.hint});

  final ValueChanged<PokemonSummary> onSelected;

  /// Receives the search text. Without it, "see all" is hidden and
  /// submitting picks the first match.
  final ValueChanged<String>? onSeeAll;
  final String? hint;

  @override
  ConsumerState<PokemonSearchBox> createState() => _PokemonSearchBoxState();
}

class _PokemonSearchBoxState extends ConsumerState<PokemonSearchBox> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  String _search = '';
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 150), () {
      if (mounted) setState(() => _search = value.trim());
    });
  }

  void _clear() {
    _debounce?.cancel();
    _controller.clear();
    setState(() => _search = '');
  }

  void _seeAll() {
    final search = _controller.text.trim();
    _focus.unfocus();
    if (widget.onSeeAll case final onSeeAll?) {
      onSeeAll(search);
      _clear();
    } else if (ref.read(searchSuggestionsProvider(search)).value?.firstOrNull case final first?) {
      _pick(first);
    }
  }

  void _pick(PokemonSummary pokemon) {
    _focus.unfocus();
    widget.onSelected(pokemon);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final suggestions = _search.isEmpty ? null : ref.watch(searchSuggestionsProvider(_search));
    final total = _search.isEmpty
        ? null
        : ref.watch(pokemonCountProvider(PokemonQuery(search: _search))).value;
    final results = suggestions?.value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SearchField(
          controller: _controller,
          focusNode: _focus,
          onChanged: _onChanged,
          onSubmitted: (_) => _seeAll(),
          hint: widget.hint,
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: results == null
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Container(
                    decoration: BoxDecoration(
                      color: PopColors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: PopColors.line),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        if (results.isEmpty)
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(
                              l10n.homeSearchNone(_search),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: PopColors.muted,
                              ),
                            ),
                          ),
                        for (final pokemon in results)
                          _SuggestionRow(pokemon: pokemon, onTap: () => _pick(pokemon)),
                        if (widget.onSeeAll != null && total != null && total > results.length)
                          InkWell(
                            onTap: _seeAll,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      l10n.homeSearchSeeAll(total, context.formatInteger(total)),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: PopColors.coralDark,
                                      ),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 20,
                                    color: PopColors.coralDark,
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

class _SuggestionRow extends StatelessWidget {
  const _SuggestionRow({required this.pokemon, required this.onTap});

  final PokemonSummary pokemon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 6, 16, 6),
        child: Row(
          children: [
            PokemonAvatar(id: pokemon.id, types: pokemon.types, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                Formatters.displayName(pokemon.name),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
            ),
            Text(
              Formatters.pokedexNumber(pokemon.id),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: PopColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
