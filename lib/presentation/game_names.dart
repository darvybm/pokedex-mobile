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

  /// A version group (the games that share move data), e.g.
  /// `scarlet-violet` -> "Escarlata/Púrpura".
  static String versionGroup(String slug, String languageCode) {
    final names = _versionGroups[slug];
    if (names == null) return Formatters.displayName(slug);
    return languageCode == 'es' ? names.$2 : names.$1;
  }

  static const _versionGroups = <String, (String, String)>{
    'red-green-japan': ('Red/Green (JP)', 'Rojo/Verde (JP)'),
    'red-blue': ('Red/Blue', 'Rojo/Azul'),
    'blue-japan': ('Blue (JP)', 'Azul (JP)'),
    'yellow': ('Yellow', 'Amarillo'),
    'gold-silver': ('Gold/Silver', 'Oro/Plata'),
    'crystal': ('Crystal', 'Cristal'),
    'ruby-sapphire': ('Ruby/Sapphire', 'Rubí/Zafiro'),
    'emerald': ('Emerald', 'Esmeralda'),
    'colosseum': ('Colosseum', 'Colosseum'),
    'firered-leafgreen': ('FireRed/LeafGreen', 'Rojo Fuego/Verde Hoja'),
    'xd': ('XD', 'XD'),
    'diamond-pearl': ('Diamond/Pearl', 'Diamante/Perla'),
    'platinum': ('Platinum', 'Platino'),
    'heartgold-soulsilver': ('HeartGold/SoulSilver', 'Oro HeartGold/Plata SoulSilver'),
    'black-white': ('Black/White', 'Negro/Blanco'),
    'black-2-white-2': ('Black 2/White 2', 'Negro 2/Blanco 2'),
    'x-y': ('X/Y', 'X/Y'),
    'omega-ruby-alpha-sapphire': ('Omega Ruby/Alpha Sapphire', 'Rubí Omega/Zafiro Alfa'),
    'sun-moon': ('Sun/Moon', 'Sol/Luna'),
    'ultra-sun-ultra-moon': ('Ultra Sun/Ultra Moon', 'Ultrasol/Ultraluna'),
    'lets-go-pikachu-lets-go-eevee': ("Let's Go", "Let's Go"),
    'sword-shield': ('Sword/Shield', 'Espada/Escudo'),
    'the-isle-of-armor': ('The Isle of Armor', 'La isla de la armadura'),
    'the-crown-tundra': ('The Crown Tundra', 'Las nieves de la corona'),
    'brilliant-diamond-shining-pearl': (
      'Brilliant Diamond/Shining Pearl',
      'Diamante Brillante/Perla Reluciente',
    ),
    'legends-arceus': ('Legends: Arceus', 'Leyendas: Arceus'),
    'scarlet-violet': ('Scarlet/Violet', 'Escarlata/Púrpura'),
    'the-teal-mask': ('The Teal Mask', 'La máscara turquesa'),
    'the-indigo-disk': ('The Indigo Disk', 'El disco índigo'),
    'legends-za': ('Legends: Z-A', 'Leyendas: Z-A'),
    'mega-dimension': ('Mega Dimension', 'Megadimensión'),
    'champions': ('Champions', 'Champions'),
  };

  /// `kanto-route-2-south-towards-viridian-city` -> `Route 2 South Towards Viridian City`.
  /// Generation a game belongs to, e.g. 1 for `red`; null if unknown.
  static int? generation(String slug) => _generations[slug];

  static const _generations = <String, int>{
    'red': 1,
    'blue': 1,
    'yellow': 1,
    'gold': 2,
    'silver': 2,
    'crystal': 2,
    'ruby': 3,
    'sapphire': 3,
    'emerald': 3,
    'firered': 3,
    'leafgreen': 3,
    'diamond': 4,
    'pearl': 4,
    'platinum': 4,
    'heartgold': 4,
    'soulsilver': 4,
    'black': 5,
    'white': 5,
    'black-2': 5,
    'white-2': 5,
    'x': 6,
    'y': 6,
    'omega-ruby': 6,
    'alpha-sapphire': 6,
    'sun': 7,
    'moon': 7,
    'ultra-sun': 7,
    'ultra-moon': 7,
    'lets-go-pikachu': 7,
    'lets-go-eevee': 7,
    'sword': 8,
    'shield': 8,
    'brilliant-diamond': 8,
    'shining-pearl': 8,
    'legends-arceus': 8,
    'scarlet': 9,
    'violet': 9,
  };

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
