import 'package:flutter/material.dart';

import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/presentation/formatters.dart';
import 'package:pokedex/presentation/widgets/pokemon_artwork.dart';
import 'package:pokedex/presentation/widgets/type_chip.dart';

class PokemonTile extends StatelessWidget {
  const PokemonTile({super.key, required this.pokemon, required this.onTap});

  final PokemonSummary pokemon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = Formatters.displayName(pokemon.name);
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                Formatters.pokedexNumber(pokemon.id),
                style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.outline),
              ),
              Expanded(
                child: Center(child: PokemonArtwork(url: pokemon.artworkUrl)),
              ),
              Text(
                name,
                style: theme.textTheme.titleMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [for (final type in pokemon.types) TypeChip(type: type)],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
