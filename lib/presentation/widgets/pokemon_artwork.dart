import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:pokedex/domain/pokemon_type.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/artwork_cache.dart';
import 'package:pokedex/presentation/widgets/pop.dart';

/// Network artwork cached on disk. While loading, and when an image does not
/// exist, it shows the Pokémon's main type icon instead.
class PokemonArtwork extends StatelessWidget {
  const PokemonArtwork({
    super.key,
    required this.url,
    this.size,
    this.fallbackType,
    this.semanticLabel,
    this.silhouette = false,
  });

  final String url;
  final double? size;
  final PokemonType? fallbackType;
  final String? semanticLabel;

  /// Paints the artwork solid black, for the "who's that Pokémon" quiz.
  final bool silhouette;

  @override
  Widget build(BuildContext context) {
    Widget fallback(BuildContext context) => LayoutBuilder(
      builder: (context, constraints) {
        final side = constraints.biggest.shortestSide.isFinite
            ? constraints.biggest.shortestSide * 0.78
            : 48.0;
        return Center(
          child: fallbackType == null
              ? Icon(Icons.catching_pokemon, color: PopColors.lineStrong, size: side * 0.6)
              : TypeIcon(type: fallbackType!, size: side),
        );
      },
    );

    Widget image = url.toLowerCase().endsWith('.svg')
        ? SvgPicture.network(url, placeholderBuilder: fallback)
        : LayoutBuilder(
            builder: (context, constraints) {
              // Decode at the size it is drawn, not the 475 px source.
              final side = size ?? constraints.biggest.shortestSide;
              final cacheSide = side.isFinite
                  ? (side * MediaQuery.devicePixelRatioOf(context)).round()
                  : null;
              return CachedNetworkImage(
                imageUrl: url,
                cacheManager: ArtworkCache.instance,
                memCacheWidth: cacheSide,
                fit: BoxFit.contain,
                fadeInDuration: const Duration(milliseconds: 200),
                placeholder: (context, _) => fallback(context),
                errorWidget: (context, _, _) => fallback(context),
              );
            },
          );
    if (silhouette) {
      image = ColorFiltered(
        colorFilter: const ColorFilter.mode(PopColors.ink, BlendMode.srcIn),
        child: image,
      );
    }

    return SizedBox.square(
      dimension: size,
      child: Semantics(
        image: semanticLabel != null,
        label: semanticLabel,
        excludeSemantics: true,
        child: image,
      ),
    );
  }
}
