import 'package:flutter/material.dart';

import 'package:pokedex/domain/pokemon_type.dart';

/// Colors of the "Pop" design: dark ink on white and soft greys, with a
/// coral accent and pastel tones derived from each type.
abstract final class PopColors {
  static const ink = Color(0xFF1C1B22);
  static const body = Color(0xFF3B3946);
  static const subtle = Color(0xFF4A4857);
  static const muted = Color(0xFF5E5C6B);
  static const surface = Color(0xFFF3F2F7);
  static const line = Color(0xFFE4E2EC);
  static const lineStrong = Color(0xFFDAD7E3);
  static const dashed = Color(0xFFD3D1DC);
  static const coral = Color(0xFFFF6A47);
  static const coralDark = Color(0xFFD7401C);
  static const white = Colors.white;

  /// Translucent white used for badges on colored cards.
  static const glass = Color(0xBFFFFFFF);

  static const goodBackground = Color(0xFFCDEBBB);
  static const goodForeground = Color(0xFF1F4A12);
  static const badBackground = Color(0xFFFFC9BB);
  static const badForeground = Color(0xFF7A1F0B);

  // Home navigation tiles.
  static const tilePokedex = coral;
  static const tileFavorites = Color(0xFFFFB3C7);
  static const tileGallery = Color(0xFF9DBBFF);
  static const tileTeam = Color(0xFF9BDB7A);
  static const collectionCard = Color(0xFFFFD66B);
  static const pillTypes = Color(0xFFFFE680);
  static const pillCompare = Color(0xFFE9E2FF);
  static const pillRegions = Color(0xFFFFD9C7);
  static const pillItems = Color(0xFFDDF3CF);
}

abstract final class AppTheme {
  static const fontFamily = 'PlusJakartaSans';

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: PopColors.coral,
      primary: PopColors.ink,
      onPrimary: PopColors.white,
      surface: PopColors.white,
      onSurface: PopColors.ink,
      error: PopColors.coralDark,
    );
    final base = ThemeData(colorScheme: scheme, useMaterial3: true, fontFamily: fontFamily);
    final text = base.textTheme.apply(bodyColor: PopColors.ink, displayColor: PopColors.ink);

    return base.copyWith(
      scaffoldBackgroundColor: PopColors.white,
      textTheme: text.copyWith(
        headlineLarge: text.headlineLarge?.copyWith(fontSize: 30, fontWeight: FontWeight.w800),
        headlineMedium: text.headlineMedium?.copyWith(fontSize: 28, fontWeight: FontWeight.w800),
        headlineSmall: text.headlineSmall?.copyWith(fontSize: 24, fontWeight: FontWeight.w800),
        titleLarge: text.titleLarge?.copyWith(fontSize: 18, fontWeight: FontWeight.w800),
        titleMedium: text.titleMedium?.copyWith(fontSize: 15, fontWeight: FontWeight.w700),
        bodyLarge: text.bodyLarge?.copyWith(fontSize: 15, fontWeight: FontWeight.w500, height: 1.5),
        bodyMedium: text.bodyMedium?.copyWith(fontSize: 14, fontWeight: FontWeight.w500),
        labelLarge: text.labelLarge?.copyWith(fontSize: 14, fontWeight: FontWeight.w700),
      ),
      splashFactory: InkSparkle.splashFactory,
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: PopColors.ink),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: PopColors.ink,
        contentTextStyle: const TextStyle(
          fontFamily: fontFamily,
          color: PopColors.white,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: PopColors.white,
        showDragHandle: true,
        dragHandleColor: PopColors.line,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
      ),
    );
  }
}

/// Type colors: the conventional color plus two lighter tones for card
/// backgrounds, so each Pokémon gets its own pastel.
extension PokemonTypeColor on PokemonType {
  Color get color => Color(_tones[this]!.$1);

  /// Mid tone for featured cards (daily Pokémon, team slots).
  Color get mediumColor => Color(_tones[this]!.$2);

  /// Light tone for list cards and chips.
  Color get softColor => Color(_tones[this]!.$3);

  /// Ink or white, whichever reads better on [color].
  Color get onColor => ThemeData.estimateBrightnessForColor(color) == Brightness.dark
      ? PopColors.white
      : PopColors.ink;

  static const _tones = <PokemonType, (int, int, int)>{
    PokemonType.normal: (0xFFA8A77A, 0xFFD9D8BE, 0xFFEEEEE2),
    PokemonType.fire: (0xFFEE8130, 0xFFFFC29A, 0xFFFFE1CC),
    PokemonType.water: (0xFF6390F0, 0xFFAFC8FF, 0xFFDCE7FF),
    PokemonType.grass: (0xFF7AC74C, 0xFFB9E59C, 0xFFDDF3CF),
    PokemonType.electric: (0xFFF7D02C, 0xFFFFE680, 0xFFFFF1B3),
    PokemonType.ice: (0xFF96D9D6, 0xFFC3ECEA, 0xFFDDF4F3),
    PokemonType.fighting: (0xFFC22E28, 0xFFF0A9A5, 0xFFF6D3D1),
    PokemonType.poison: (0xFFA33EA1, 0xFFDDA9DC, 0xFFF0D9EF),
    PokemonType.ground: (0xFFE2BF65, 0xFFF2DDA3, 0xFFF7EDD0),
    PokemonType.flying: (0xFFA98FF3, 0xFFD3C6FF, 0xFFE9E2FF),
    PokemonType.psychic: (0xFFF95587, 0xFFFFB3C9, 0xFFFFD9E4),
    PokemonType.bug: (0xFFA6B91A, 0xFFD6E07A, 0xFFEBF0BC),
    PokemonType.rock: (0xFFB6A136, 0xFFDCD08E, 0xFFEFE9C4),
    PokemonType.ghost: (0xFF735797, 0xFFC9B6E0, 0xFFE6DDF1),
    PokemonType.dragon: (0xFF6F35FC, 0xFFC2A9FF, 0xFFE3D8FF),
    PokemonType.dark: (0xFF705746, 0xFFC9B2A3, 0xFFE8DDD6),
    PokemonType.steel: (0xFF8E8EA8, 0xFFC9C9DA, 0xFFE4E4EE),
    PokemonType.fairy: (0xFFD685AD, 0xFFF0BCD6, 0xFFF8E0EC),
  };
}

/// Tones for a Pokémon with no type data yet.
abstract final class NeutralTones {
  static const color = Color(0xFFA7A4B3);
  static const medium = PopColors.line;
  static const soft = PopColors.surface;
}
