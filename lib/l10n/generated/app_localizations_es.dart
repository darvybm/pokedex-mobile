// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Pokédex';

  @override
  String get homeDailyTitle => 'Pokémon del día';

  @override
  String get homePokedexTitle => 'Pokédex';

  @override
  String get homePokedexSubtitle => 'Explora todos los Pokémon';

  @override
  String get homeFavoritesTitle => 'Favoritos';

  @override
  String get homeFavoritesSubtitle => 'Tus Pokémon guardados';

  @override
  String get favoritesTitle => 'Favoritos';

  @override
  String get searchHint => 'Buscar por nombre o número';

  @override
  String get filterAllTypes => 'Todos los tipos';

  @override
  String get catalogSyncing => 'Preparando la Pokédex…';

  @override
  String get emptySearch => 'Ningún Pokémon coincide con tu búsqueda.';

  @override
  String get emptyFavorites =>
      'Aún no tienes favoritos. Toca el corazón de cualquier Pokémon para guardarlo aquí.';

  @override
  String get errorNetwork =>
      'No se pudo conectar. Revisa tu conexión a internet e inténtalo de nuevo.';

  @override
  String get errorNotFound => 'No se encontraron los datos solicitados.';

  @override
  String get errorGeneric => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get retry => 'Reintentar';

  @override
  String get showMore => 'Mostrar más';

  @override
  String get favoriteAdd => 'Agregar a favoritos';

  @override
  String get favoriteRemove => 'Quitar de favoritos';

  @override
  String favoriteAdded(String name) {
    return '$name se agregó a favoritos';
  }

  @override
  String favoriteRemoved(String name) {
    return '$name se quitó de favoritos';
  }

  @override
  String get tabAbout => 'Información';

  @override
  String get tabMoves => 'Movimientos';

  @override
  String get tabEvolution => 'Evolución';

  @override
  String get height => 'Altura';

  @override
  String get weight => 'Peso';

  @override
  String get abilities => 'Habilidades';

  @override
  String get hiddenAbility => 'Oculta';

  @override
  String get baseStats => 'Estadísticas base';

  @override
  String get statTotal => 'Total';

  @override
  String get statHp => 'PS';

  @override
  String get statAttack => 'Ataque';

  @override
  String get statDefense => 'Defensa';

  @override
  String get statSpecialAttack => 'At. Esp.';

  @override
  String get statSpecialDefense => 'Def. Esp.';

  @override
  String get statSpeed => 'Velocidad';

  @override
  String get sprites => 'Sprites';

  @override
  String get legendary => 'Legendario';

  @override
  String get mythical => 'Singular';

  @override
  String learnLevel(int level) {
    return 'Nv. $level';
  }

  @override
  String get learnMachine => 'MT';

  @override
  String get learnEgg => 'Huevo';

  @override
  String get learnTutor => 'Tutor';

  @override
  String get learnOther => 'Otro';

  @override
  String get noMoves => 'No hay movimientos registrados para este Pokémon.';

  @override
  String get movePower => 'Potencia';

  @override
  String get moveAccuracy => 'Precisión';

  @override
  String get movePp => 'PP';

  @override
  String get moveCategory => 'Categoría';

  @override
  String get damagePhysical => 'Físico';

  @override
  String get damageSpecial => 'Especial';

  @override
  String get damageStatus => 'Estado';

  @override
  String get noEvolutions => 'Este Pokémon no evoluciona.';

  @override
  String get typeNormal => 'Normal';

  @override
  String get typeFire => 'Fuego';

  @override
  String get typeWater => 'Agua';

  @override
  String get typeGrass => 'Planta';

  @override
  String get typeElectric => 'Eléctrico';

  @override
  String get typeIce => 'Hielo';

  @override
  String get typeFighting => 'Lucha';

  @override
  String get typePoison => 'Veneno';

  @override
  String get typeGround => 'Tierra';

  @override
  String get typeFlying => 'Volador';

  @override
  String get typePsychic => 'Psíquico';

  @override
  String get typeBug => 'Bicho';

  @override
  String get typeRock => 'Roca';

  @override
  String get typeGhost => 'Fantasma';

  @override
  String get typeDragon => 'Dragón';

  @override
  String get typeDark => 'Siniestro';

  @override
  String get typeSteel => 'Acero';

  @override
  String get typeFairy => 'Hada';
}
