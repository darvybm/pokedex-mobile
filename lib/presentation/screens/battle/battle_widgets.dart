import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/domain/sprites.dart';
import 'package:pokedex/presentation/battle_names.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/artwork_cache.dart';

/// Localized move name for an engine (English) name, falling back to it
/// until PokeAPI answers.
class MoveName extends ConsumerWidget {
  const MoveName(this.english, {super.key, this.style, this.maxLines = 1});

  final String english;
  final TextStyle? style;
  final int maxLines;

  static String of(WidgetRef ref, BuildContext context, String english) =>
      ref
          .watch(moveProvider((BattleNames.slug(english), context.languageCode)))
          .value
          ?.localizedName ??
      english;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Text(
    of(ref, context, english),
    style: style,
    maxLines: maxLines,
    overflow: TextOverflow.ellipsis,
  );
}

class AbilityName extends ConsumerWidget {
  const AbilityName(this.english, {super.key, this.style});

  final String english;
  final TextStyle? style;

  static String of(WidgetRef ref, BuildContext context, String english) =>
      ref
          .watch(abilityProvider((BattleNames.slug(english), context.languageCode)))
          .value
          ?.localizedName ??
      english;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      Text(of(ref, context, english), style: style, maxLines: 1, overflow: TextOverflow.ellipsis);
}

class ItemName extends ConsumerWidget {
  const ItemName(this.english, {super.key, this.style});

  final String english;
  final TextStyle? style;

  static String of(WidgetRef ref, BuildContext context, String english) =>
      ref.watch(itemNameProvider((BattleNames.slug(english), context.languageCode))).value ??
      english;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      Text(of(ref, context, english), style: style, maxLines: 1, overflow: TextOverflow.ellipsis);
}

/// The item's in-game sprite, or a neutral bag icon.
class ItemSprite extends StatelessWidget {
  const ItemSprite(this.english, {super.key, this.size = 32});

  final String? english;
  final double size;

  @override
  Widget build(BuildContext context) {
    final name = english;
    final fallback = Icon(Icons.backpack_outlined, size: size * 0.7, color: PopColors.muted);
    return SizedBox.square(
      dimension: size,
      child: name == null || name.isEmpty
          ? fallback
          : CachedNetworkImage(
              imageUrl: Sprites.item(BattleNames.slug(name)),
              cacheManager: ArtworkCache.instance,
              filterQuality: FilterQuality.none,
              errorWidget: (_, _, _) => fallback,
              placeholder: (_, _) => const SizedBox.shrink(),
            ),
    );
  }
}
