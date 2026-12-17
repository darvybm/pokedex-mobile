/// Image URLs served by the PokeAPI sprites repository. They are derived from
/// the Pokémon id, so lists can show artwork without fetching each Pokémon.
abstract final class Sprites {
  static const _base = 'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon';

  /// Bag icon of an item, by its API slug, e.g. `thunder-stone`.
  static String item(String slug) =>
      'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/items/$slug.png';

  static String officialArtwork(int id) => '$_base/other/official-artwork/$id.png';

  static String officialArtworkShiny(int id) => '$_base/other/official-artwork/shiny/$id.png';

  static String home(int id) => '$_base/other/home/$id.png';

  static String homeShiny(int id) => '$_base/other/home/shiny/$id.png';

  /// Animated battle sprite (Pokémon Showdown style), from the front or the
  /// back. Missing for a few of the newest Pokémon.
  static String battle(int id, {bool back = false}) =>
      '$_base/other/showdown/${back ? 'back/' : ''}$id.gif';

  /// The Pokémon's cry (Ogg Vorbis).
  static String cry(int id) =>
      'https://raw.githubusercontent.com/PokeAPI/cries/main/cries/pokemon/latest/$id.ogg';
}
