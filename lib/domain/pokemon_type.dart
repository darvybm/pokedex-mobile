/// The 18 elemental types. Declaration order follows the main-series games.
enum PokemonType {
  normal,
  fire,
  water,
  grass,
  electric,
  ice,
  fighting,
  poison,
  ground,
  flying,
  psychic,
  bug,
  rock,
  ghost,
  dragon,
  dark,
  steel,
  fairy;

  /// Resolves an API type name; returns `null` for non-standard types
  /// such as `unknown` or `stellar`.
  static PokemonType? fromName(String name) {
    for (final type in values) {
      if (type.name == name) return type;
    }
    return null;
  }
}
