import 'package:flutter/material.dart';

import 'package:pokedex/domain/pokemon_type.dart';

/// Baseline Material 3 theme. The full visual redesign builds on this.
abstract final class AppTheme {
  static const _seed = Color(0xFFE3350D);

  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(seedColor: _seed, brightness: brightness);
    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
      cardTheme: const CardThemeData(clipBehavior: Clip.antiAlias),
    );
  }
}

/// Conventional colors for each type.
extension PokemonTypeColor on PokemonType {
  Color get color => switch (this) {
    PokemonType.normal => const Color(0xFFA8A77A),
    PokemonType.fire => const Color(0xFFEE8130),
    PokemonType.water => const Color(0xFF6390F0),
    PokemonType.grass => const Color(0xFF7AC74C),
    PokemonType.electric => const Color(0xFFF7D02C),
    PokemonType.ice => const Color(0xFF96D9D6),
    PokemonType.fighting => const Color(0xFFC22E28),
    PokemonType.poison => const Color(0xFFA33EA1),
    PokemonType.ground => const Color(0xFFE2BF65),
    PokemonType.flying => const Color(0xFFA98FF3),
    PokemonType.psychic => const Color(0xFFF95587),
    PokemonType.bug => const Color(0xFFA6B91A),
    PokemonType.rock => const Color(0xFFB6A136),
    PokemonType.ghost => const Color(0xFF735797),
    PokemonType.dragon => const Color(0xFF6F35FC),
    PokemonType.dark => const Color(0xFF705746),
    PokemonType.steel => const Color(0xFFB7B7CE),
    PokemonType.fairy => const Color(0xFFD685AD),
  };

  /// Black or white, whichever reads better on [color].
  Color get onColor => ThemeData.estimateBrightnessForColor(color) == Brightness.dark
      ? Colors.white
      : Colors.black87;
}
