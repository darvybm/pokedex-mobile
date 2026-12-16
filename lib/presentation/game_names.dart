import 'package:pokedex/presentation/formatters.dart';

/// Display names for game versions and places, which PokeAPI only partly
/// localizes. Versions are listed in English and Spanish; places stay in
/// English because PokeAPI has no Spanish names for them.
abstract final class GameNames {
  static String version(String slug, String languageCode) {
    final names = _versions[slug];
    if (names == null) return Formatters.displayName(slug);
    return languageCode == 'es' ? names.$2 : names.$1;
  }

  /// `kanto-route-2-south-towards-viridian-city` -> `Route 2 South Towards Viridian City`.
  static String area(String slug) {
    var name = slug;
    if (name.endsWith('-area')) name = name.substring(0, name.length - '-area'.length);
    for (final region in _regions) {
      if (name.startsWith('$region-')) {
        name = name.substring(region.length + 1);
        break;
      }
    }
    return Formatters.displayName(name);
  }

  static const _regions = [
    'kanto',
    'johto',
    'hoenn',
    'sinnoh',
    'unova',
    'kalos',
    'alola',
    'galar',
    'hisui',
    'paldea',
  ];

  static const _versions = <String, (String, String)>{
    'red': ('Red', 'Rojo'),
    'blue': ('Blue', 'Azul'),
    'yellow': ('Yellow', 'Amarillo'),
    'gold': ('Gold', 'Oro'),
    'silver': ('Silver', 'Plata'),
    'crystal': ('Crystal', 'Cristal'),
    'ruby': ('Ruby', 'Rubí'),
    'sapphire': ('Sapphire', 'Zafiro'),
    'emerald': ('Emerald', 'Esmeralda'),
    'firered': ('FireRed', 'Rojo Fuego'),
    'leafgreen': ('LeafGreen', 'Verde Hoja'),
    'diamond': ('Diamond', 'Diamante'),
    'pearl': ('Pearl', 'Perla'),
    'platinum': ('Platinum', 'Platino'),
    'heartgold': ('HeartGold', 'Oro HeartGold'),
    'soulsilver': ('SoulSilver', 'Plata SoulSilver'),
    'black': ('Black', 'Negro'),
    'white': ('White', 'Blanco'),
    'black-2': ('Black 2', 'Negro 2'),
    'white-2': ('White 2', 'Blanco 2'),
    'x': ('X', 'X'),
    'y': ('Y', 'Y'),
    'omega-ruby': ('Omega Ruby', 'Rubí Omega'),
    'alpha-sapphire': ('Alpha Sapphire', 'Zafiro Alfa'),
    'sun': ('Sun', 'Sol'),
    'moon': ('Moon', 'Luna'),
    'ultra-sun': ('Ultra Sun', 'Ultrasol'),
    'ultra-moon': ('Ultra Moon', 'Ultraluna'),
    'lets-go-pikachu': ("Let's Go, Pikachu!", "Let's Go, Pikachu!"),
    'lets-go-eevee': ("Let's Go, Eevee!", "Let's Go, Eevee!"),
    'sword': ('Sword', 'Espada'),
    'shield': ('Shield', 'Escudo'),
    'brilliant-diamond': ('Brilliant Diamond', 'Diamante Brillante'),
    'shining-pearl': ('Shining Pearl', 'Perla Reluciente'),
    'legends-arceus': ('Legends: Arceus', 'Leyendas: Arceus'),
    'scarlet': ('Scarlet', 'Escarlata'),
    'violet': ('Violet', 'Púrpura'),
  };
}
