import 'package:flutter/foundation.dart';

/// The item groups the Items screen lists, by PokeAPI item category id.
enum ItemGroup {
  /// Evolution stones and other items that trigger an evolution.
  evolution({10}),

  /// Berries that do something in battle (not the baking-only ones).
  berries({2, 3, 4, 5, 6, 7}),

  /// Items a Pokémon holds in battle.
  held({12, 13, 15, 19});

  const ItemGroup(this.categoryIds);

  final Set<int> categoryIds;

  static ItemGroup? ofCategory(int categoryId) {
    for (final group in values) {
      if (group.categoryIds.contains(categoryId)) return group;
    }
    return null;
  }

  static Set<int> get allCategoryIds => {for (final g in values) ...g.categoryIds};
}

/// A species an item makes evolve, and the one it evolves from.
typedef ItemEvolution = ({int fromId, int toId});

/// An item with its name and description in the app language.
@immutable
class GameItem {
  const GameItem({
    required this.id,
    required this.slug,
    required this.group,
    required this.name,
    required this.description,
    required this.spriteUrl,
    this.evolutions = const [],
  });

  final int id;

  /// API name, e.g. `thunder-stone`.
  final String slug;
  final ItemGroup group;
  final String name;
  final String? description;
  final String? spriteUrl;

  /// Evolutions the item triggers, used or held, without repeats.
  final List<ItemEvolution> evolutions;

  @override
  bool operator ==(Object other) => other is GameItem && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);
}
