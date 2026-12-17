import 'package:flutter/foundation.dart';

/// Where a Pokémon appears in one area of one or more games.
@immutable
class EncounterArea {
  const EncounterArea({
    required this.areaSlug,
    required this.minLevel,
    required this.maxLevel,
    required this.chance,
    required this.isGift,
  });

  /// PokeAPI location-area slug, e.g. `viridian-forest-area`.
  final String areaSlug;
  final int minLevel;
  final int maxLevel;

  /// Best encounter rate in the area, as a percentage.
  final int chance;

  /// Received from a character rather than found in the wild.
  final bool isGift;

  @override
  bool operator ==(Object other) =>
      other is EncounterArea &&
      other.areaSlug == areaSlug &&
      other.minLevel == minLevel &&
      other.maxLevel == maxLevel &&
      other.chance == chance &&
      other.isGift == isGift;

  @override
  int get hashCode => Object.hash(areaSlug, minLevel, maxLevel, chance, isGift);
}

/// Games that share exactly the same encounters, e.g. Red and Blue.
@immutable
class EncounterGroup {
  const EncounterGroup({required this.versions, required this.areas});

  /// Version slugs, oldest game first.
  final List<String> versions;

  /// Areas sorted by chance, highest first.
  final List<EncounterArea> areas;
}

extension EncounterGroups on List<EncounterGroup> {
  /// The wild area with the highest encounter rate, with the games it is in.
  ({EncounterArea area, List<String> versions})? get bestWildArea {
    ({EncounterArea area, List<String> versions})? best;
    for (final group in this) {
      for (final area in group.areas) {
        if (area.isGift) continue;
        if (best == null || area.chance > best.area.chance) {
          best = (area: area, versions: group.versions);
        }
      }
    }
    return best;
  }
}
