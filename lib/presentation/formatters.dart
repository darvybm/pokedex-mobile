/// Display helpers shared by every screen.
abstract final class Formatters {
  /// `mr-mime` -> `Mr Mime`, `ho-oh` -> `Ho Oh`.
  static String displayName(String slug) => slug
      .split('-')
      .where((part) => part.isNotEmpty)
      .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
      .join(' ');

  /// `25` -> `#0025`.
  static String pokedexNumber(int id) => '#${id.toString().padLeft(4, '0')}';
}
