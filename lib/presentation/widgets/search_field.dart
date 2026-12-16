import 'package:flutter/material.dart';

import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';

/// Rounded search input with a search icon.
class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.hint,
  });

  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;

  /// Placeholder; defaults to "Name or number".
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      height: 52,
      padding: const EdgeInsets.only(left: 18, right: 8),
      decoration: BoxDecoration(color: PopColors.surface, borderRadius: BorderRadius.circular(999)),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, color: PopColors.muted, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              textInputAction: TextInputAction.search,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              decoration: InputDecoration(
                hintText: hint ?? l10n.searchHint,
                hintStyle: const TextStyle(color: PopColors.muted),
                border: InputBorder.none,
                isCollapsed: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
