import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Network artwork with placeholder and error fallback, cached on disk.
class PokemonArtwork extends StatelessWidget {
  const PokemonArtwork({super.key, required this.url, this.size, this.semanticLabel});

  final String url;
  final double? size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final outline = Theme.of(context).colorScheme.outlineVariant;
    return SizedBox.square(
      dimension: size,
      child: Semantics(
        image: semanticLabel != null,
        label: semanticLabel,
        excludeSemantics: true,
        child: CachedNetworkImage(
          imageUrl: url,
          fit: BoxFit.contain,
          fadeInDuration: const Duration(milliseconds: 200),
          placeholder: (_, _) => Icon(Icons.catching_pokemon, color: outline),
          errorWidget: (_, _, _) => Icon(Icons.image_not_supported_outlined, color: outline),
        ),
      ),
    );
  }
}
