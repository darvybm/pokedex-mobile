import 'package:flutter/foundation.dart';

import 'package:pokedex/domain/pokemon.dart';

/// Base stats and rarity of a species' default form. Loaded for the whole
/// Pokédex at once, to rank team recommendations.
@immutable
class SpeciesStats {
  const SpeciesStats({
    required this.id,
    required this.stats,
    required this.isLegendary,
    required this.isMythical,
  });

  final int id;
  final Map<StatKind, int> stats;
  final bool isLegendary;
  final bool isMythical;

  int get total => stats.values.fold(0, (sum, value) => sum + value);

  /// Legendary or mythical: left out of recommendations.
  bool get isSpecial => isLegendary || isMythical;
}
