import 'dart:math' as math;

import 'package:flutter/foundation.dart';

/// A shiny hunt: how many times the user met a Pokémon while looking for
/// its shiny form, and when it finally showed up.
@immutable
class ShinyHunt {
  const ShinyHunt({
    required this.id,
    required this.pokemonId,
    required this.encounters,
    required this.startedAt,
    this.foundAt,
  });

  /// Base odds since Pokémon X and Y, without bonuses.
  static const currentOdds = 4096;

  /// Base odds in the games before X and Y.
  static const legacyOdds = 8192;

  final int id;
  final int pokemonId;
  final int encounters;
  final DateTime startedAt;

  /// Set once the shiny appeared.
  final DateTime? foundAt;

  bool get isFound => foundAt != null;

  /// Chance that a shiny would have appeared by now: 1 - (1 - 1/odds)^n.
  double chanceSoFar({int odds = currentOdds}) => 1 - math.pow(1 - 1 / odds, encounters).toDouble();

  ShinyHunt copyWith({int? encounters, DateTime? Function()? foundAt}) => ShinyHunt(
    id: id,
    pokemonId: pokemonId,
    encounters: encounters ?? this.encounters,
    startedAt: startedAt,
    foundAt: foundAt != null ? foundAt() : this.foundAt,
  );

  @override
  bool operator ==(Object other) =>
      other is ShinyHunt &&
      other.id == id &&
      other.pokemonId == pokemonId &&
      other.encounters == encounters &&
      other.startedAt == startedAt &&
      other.foundAt == foundAt;

  @override
  int get hashCode => Object.hash(id, pokemonId, encounters, startedAt, foundAt);
}
