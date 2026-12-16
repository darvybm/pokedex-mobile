import 'package:flutter/material.dart';

import 'package:pokedex/presentation/formatters.dart';

/// English and Spanish names for species data that PokeAPI only returns as
/// slugs (growth rates, egg groups, habitats and colors).
abstract final class SpeciesTerms {
  static String growthRate(String slug, String languageCode) =>
      _pick(_growthRates, slug, languageCode);

  static String eggGroup(String slug, String languageCode) => _pick(_eggGroups, slug, languageCode);

  static String habitat(String slug, String languageCode) => _pick(_habitats, slug, languageCode);

  static String color(String slug, String languageCode) => _pick(_colors, slug, languageCode);

  /// Swatch for the Pokédex color, `null` when unknown.
  static Color? swatch(String slug) => _swatches[slug];

  static String _pick(Map<String, (String, String)> names, String slug, String languageCode) {
    final name = names[slug];
    if (name == null) return Formatters.displayName(slug);
    return languageCode == 'es' ? name.$2 : name.$1;
  }

  static const _growthRates = <String, (String, String)>{
    'slow': ('Slow', 'Lento'),
    'medium': ('Medium Fast', 'Medio'),
    'fast': ('Fast', 'Rápido'),
    'medium-slow': ('Medium Slow', 'Parabólico'),
    'slow-then-very-fast': ('Erratic', 'Errático'),
    'fast-then-very-slow': ('Fluctuating', 'Fluctuante'),
  };

  static const _eggGroups = <String, (String, String)>{
    'monster': ('Monster', 'Monstruo'),
    'water1': ('Water 1', 'Agua 1'),
    'water2': ('Water 2', 'Agua 2'),
    'water3': ('Water 3', 'Agua 3'),
    'bug': ('Bug', 'Bicho'),
    'flying': ('Flying', 'Volador'),
    'ground': ('Field', 'Campo'),
    'fairy': ('Fairy', 'Hada'),
    'plant': ('Grass', 'Planta'),
    'humanshape': ('Human-Like', 'Humanoide'),
    'mineral': ('Mineral', 'Mineral'),
    'indeterminate': ('Amorphous', 'Amorfo'),
    'ditto': ('Ditto', 'Ditto'),
    'dragon': ('Dragon', 'Dragón'),
    'no-eggs': ('Undiscovered', 'Desconocido'),
  };

  static const _habitats = <String, (String, String)>{
    'cave': ('Cave', 'Cueva'),
    'forest': ('Forest', 'Bosque'),
    'grassland': ('Grassland', 'Pradera'),
    'mountain': ('Mountain', 'Montaña'),
    'rare': ('Rare', 'Raro'),
    'rough-terrain': ('Rough terrain', 'Terreno agreste'),
    'sea': ('Sea', 'Mar'),
    'urban': ('Urban', 'Ciudad'),
    'waters-edge': ("Water's edge", 'Orilla del agua'),
  };

  static const _colors = <String, (String, String)>{
    'black': ('Black', 'Negro'),
    'blue': ('Blue', 'Azul'),
    'brown': ('Brown', 'Marrón'),
    'gray': ('Gray', 'Gris'),
    'green': ('Green', 'Verde'),
    'pink': ('Pink', 'Rosa'),
    'purple': ('Purple', 'Morado'),
    'red': ('Red', 'Rojo'),
    'white': ('White', 'Blanco'),
    'yellow': ('Yellow', 'Amarillo'),
  };

  static const _swatches = <String, Color>{
    'black': Color(0xFF2E2D35),
    'blue': Color(0xFF5B8DEF),
    'brown': Color(0xFFA0703F),
    'gray': Color(0xFFA3A1AE),
    'green': Color(0xFF5DBB63),
    'pink': Color(0xFFF59AC0),
    'purple': Color(0xFF9B6BD3),
    'red': Color(0xFFE5533D),
    'white': Color(0xFFFFFFFF),
    'yellow': Color(0xFFF5CF3A),
  };
}
