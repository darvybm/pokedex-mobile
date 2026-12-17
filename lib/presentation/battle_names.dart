import 'package:pokedex/domain/pokemon_type.dart';

/// Turns the battle engine's English names into PokeAPI slugs, so the app
/// can show the localized names it already loads from PokeAPI.
abstract final class BattleNames {
  /// `Will-O-Wisp` -> `will-o-wisp`, `King's Rock` -> `kings-rock`,
  /// `Heavy-Duty Boots` -> `heavy-duty-boots`.
  static String slug(String englishName) =>
      englishName.toLowerCase().replaceAll(RegExp(r"['’.:%,]"), '').replaceAll(RegExp(r'\s+'), '-');

  /// Engine type name (`Fire`) -> [PokemonType].
  static PokemonType? type(String name) => PokemonType.fromName(name.toLowerCase());
}
