import 'package:flutter/material.dart';

import 'package:pokedex/domain/pokemon_type.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';

class TypeChip extends StatelessWidget {
  const TypeChip({super.key, required this.type});

  final PokemonType type;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: type.color, borderRadius: BorderRadius.circular(999)),
      child: Text(
        context.l10n.typeName(type),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(color: type.onColor),
      ),
    );
  }
}
