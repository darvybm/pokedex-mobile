import 'dart:async';

import 'package:flutter/material.dart';

import 'package:pokedex/domain/pokemon_type.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';

/// Search field (debounced) plus a horizontal row of type filters.
class SearchFilterBar extends StatefulWidget {
  const SearchFilterBar({
    super.key,
    required this.selectedType,
    required this.onSearchChanged,
    required this.onTypeChanged,
  });

  final PokemonType? selectedType;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<PokemonType?> onTypeChanged;

  @override
  State<SearchFilterBar> createState() => _SearchFilterBarState();
}

class _SearchFilterBarState extends State<SearchFilterBar> {
  static const _debounce = Duration(milliseconds: 300);

  final _controller = TextEditingController();
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    setState(() {}); // Refresh the clear button.
    _timer?.cancel();
    _timer = Timer(_debounce, () => widget.onSearchChanged(value));
  }

  void _clear() {
    _timer?.cancel();
    _controller.clear();
    setState(() {});
    widget.onSearchChanged('');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          child: TextField(
            controller: _controller,
            onChanged: _onChanged,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: l10n.searchHint,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _controller.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close),
                      tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
                      onPressed: _clear,
                    ),
            ),
          ),
        ),
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(l10n.filterAllTypes),
                  selected: widget.selectedType == null,
                  onSelected: (_) => widget.onTypeChanged(null),
                ),
              ),
              for (final type in PokemonType.values)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(l10n.typeName(type)),
                    selected: widget.selectedType == type,
                    selectedColor: type.color,
                    labelStyle: widget.selectedType == type ? TextStyle(color: type.onColor) : null,
                    onSelected: (selected) => widget.onTypeChanged(selected ? type : null),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
