import 'package:flutter/material.dart';

import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/presentation/formatters.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/pokemon_artwork.dart';
import 'package:pokedex/presentation/widgets/pop.dart';

/// Grid card: number, name and types over a pastel of the main type, with the
/// artwork in the corner.
class PokemonCard extends StatelessWidget {
  const PokemonCard({
    super.key,
    required this.pokemon,
    required this.onTap,
    this.iconTypes = false,
    this.action,
  });

  static const height = 176.0;

  final PokemonSummary pokemon;
  final VoidCallback onTap;

  /// Shows types as stacked icons instead of named badges, leaving room for [action].
  final bool iconTypes;

  /// Optional button in the top-right corner, e.g. remove from favorites.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final mainType = pokemon.types.firstOrNull;
    final name = Formatters.displayName(pokemon.name);
    final types = pokemon.types.map(l10n.typeName).join(', ');
    final artworkSize = iconTypes ? 108.0 : 100.0;

    return Material(
      color: mainType?.softColor ?? NeutralTones.soft,
      borderRadius: BorderRadius.circular(28),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: Semantics(
              button: true,
              label: '$name, ${Formatters.pokedexNumber(pokemon.id)}, $types',
              excludeSemantics: true,
              child: InkWell(
                onTap: onTap,
                child: Stack(
                  children: [
                    const Positioned(
                      right: -26,
                      bottom: -26,
                      child: DecorCircle(size: 124, opacity: 0.45),
                    ),
                    Positioned(
                      right: iconTypes ? 0 : -4,
                      bottom: iconTypes ? 0 : -4,
                      child: PokemonArtwork(
                        url: pokemon.artworkUrl,
                        size: artworkSize,
                        fallbackType: mainType,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            Formatters.pokedexNumber(pokemon.id),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: PopColors.subtle,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                          ),
                          if (iconTypes) const Spacer() else const SizedBox(height: 8),
                          for (final type in pokemon.types) ...[
                            if (iconTypes)
                              TypeIcon(type: type, size: 26, ring: PopColors.white)
                            else
                              TypeBadge(type: type, iconSize: 20, fontSize: 12),
                            const SizedBox(height: 5),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (action != null) Positioned(right: 6, top: 6, child: action!),
        ],
      ),
    );
  }
}
