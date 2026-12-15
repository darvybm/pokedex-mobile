/// Image URLs served by the PokeAPI sprites repository. They are derived from
/// the Pokémon id, so lists can show artwork without fetching each Pokémon.
abstract final class Sprites {
  static const _base = 'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon';

  static String officialArtwork(int id) => '$_base/other/official-artwork/$id.png';

  static String officialArtworkShiny(int id) => '$_base/other/official-artwork/shiny/$id.png';

  static String home(int id) => '$_base/other/home/$id.png';

  static String homeShiny(int id) => '$_base/other/home/shiny/$id.png';
}
