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
  String get catalogSyncing => 'Preparando la Pokédex…';

  @override
  String get comingSoon => 'Esta sección llega pronto.';

  @override
  String get tabHome => 'Inicio';

  @override
  String get tabPokedex => 'Pokédex';

  @override
  String get tabCollection => 'Colección';

  @override
  String get tabTeams => 'Equipos';

  @override
  String get homeHeadline => '¿Qué Pokémon\nbuscas hoy?';

  @override
  String get homeDailyTitle => 'Pokémon del día';

  @override
  String get homeGallerySubtitle => 'Arte y variantes';

  @override
  String get homeTeamTitle => 'Mi equipo';

  @override
  String get homeTeamSubtitle => 'Arma tu equipo';

  @override
  String get quizEyebrow => 'Reto de hoy';

  @override
  String get quizTitle => '¿Quién es ese Pokémon?';

  @override
  String get quizTitleMultiline => '¿Quién es\nese Pokémon?';

  @override
  String get regionsTitle => 'Regiones';

  @override
  String get itemsTitle => 'Objetos';

  @override
  String pokemonCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString Pokémon';
  }

  @override
  String get searchHint => 'Nombre o número';

  @override
  String get filterAll => 'Todos';

  @override
  String get showAll => 'Ver todos';

  @override
  String get emptySearch => 'Ningún Pokémon coincide';

  @override
  String get favoritesTitle => 'Favoritos';

  @override
  String favoritesSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count guardados',
      one: '1 guardado',
      zero: 'Ninguno guardado',
    );
    return '$_temp0';
  }

  @override
  String get emptyFavorites =>
      'Aún no tienes favoritos. Toca el corazón de cualquier Pokémon para guardarlo aquí.';

  @override
  String get emptyFavoritesOfType => 'Ninguno de tus favoritos es de este tipo.';

  @override
  String get favoriteAdd => 'Agregar a favoritos';

  @override
  String get favoriteRemove => 'Quitar de favoritos';

  @override
  String favoriteRemoveNamed(String name) {
    return 'Quitar a $name de favoritos';
  }

  @override
  String favoriteAdded(String name) {
    return '$name se agregó a favoritos';
  }

  @override
  String favoriteRemoved(String name) {
    return 'Quitaste a $name de favoritos';
  }

  @override
  String get undo => 'Deshacer';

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
  String get tabAbout => 'Información';

  @override
  String get tabMoves => 'Movimientos';

  @override
  String get tabEvolution => 'Evolución';

  @override
  String get tabWhere => 'Dónde';

  @override
  String get compareWith => 'Comparar con otro Pokémon';

  @override
  String get galleryOpen => 'Ver galería';

  @override
  String get statTotal => 'Total';

  @override
  String statTotalValue(int total) {
    return 'Total $total';
  }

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
  String get abilitiesAndNatures => 'Habilidades y naturaleza';

  @override
  String get abilities => 'Habilidades';

  @override
  String abilitiesOnlyOne(String name) {
    return 'Cada $name tiene solo una de ellas';
  }

  @override
  String get mainAbility => 'Principal';

  @override
  String get hiddenAbility => 'Oculta';

  @override
  String get naturesTitle => 'Naturalezas que le van bien';

  @override
  String get naturesSubtitle => 'Suben una estadística y bajan otra';

  @override
  String natureRaises(String stat) {
    return '+10 % $stat';
  }

  @override
  String natureLowers(String stat) {
    return '−10 % $stat';
  }

  @override
  String get natureAdamant => 'Firme';

  @override
  String get natureBrave => 'Audaz';

  @override
  String get natureJolly => 'Alegre';

  @override
  String get natureModest => 'Modesta';

  @override
  String get natureQuiet => 'Mansa';

  @override
  String get natureTimid => 'Miedosa';

  @override
  String get natureFastPhysical => 'Para atacar con movimientos físicos';

  @override
  String get natureFastSpecial => 'Para atacar con movimientos especiales';

  @override
  String get natureStrongPhysical => 'Para ganar daño físico en vez de velocidad';

  @override
  String get natureStrongSpecial => 'Para ganar daño especial en vez de velocidad';

  @override
  String get natureSlowPhysical => 'Para equipos lentos que atacan con movimientos físicos';

  @override
  String get natureSlowSpecial => 'Para equipos lentos que atacan con movimientos especiales';

  @override
  String learnLevel(int level) {
    return 'Nv. $level';
  }

  @override
  String get learnByLevel => 'Por nivel';

  @override
  String get learnMachine => 'MT';

  @override
  String get learnEgg => 'Huevo';

  @override
  String get learnTutor => 'Tutor';

  @override
  String get learnOther => 'Otros';

  @override
  String get levelShort => 'NV';

  @override
  String moveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count movimientos',
      one: '1 movimiento',
    );
    return '$_temp0';
  }

  @override
  String get noMoves => 'No hay movimientos registrados para este Pokémon.';

  @override
  String get movePower => 'Potencia';

  @override
  String get moveAccuracy => 'Precisión';

  @override
  String get movePp => 'PP';

  @override
  String ppValue(String pp) {
    return '$pp PP';
  }

  @override
  String get damagePhysical => 'Físico';

  @override
  String get damageSpecial => 'Especial';

  @override
  String get damageStatus => 'Estado';

  @override
  String get moveOpenFull => 'Ver ficha completa';

  @override
  String get moveTitle => 'Movimiento';

  @override
  String moveLearnedBy(String method, String pokemon) {
    return '$pokemon · $method';
  }

  @override
  String get moveEffect => 'Efecto';

  @override
  String get moveEffectiveness => 'Eficacia';

  @override
  String get moveEffectivenessSubtitle => 'Según el tipo de quien lo recibe';

  @override
  String moveLearnedByCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Lo aprenden $count Pokémon',
      one: 'Lo aprende 1 Pokémon',
    );
    return '$_temp0';
  }

  @override
  String get noEvolutions => 'Este Pokémon no evoluciona.';

  @override
  String get regionalForms => 'Formas regionales';

  @override
  String regionalFormName(String name, String region) {
    return '$name de $region';
  }

  @override
  String get evoBaby => 'Bebé';

  @override
  String get evoBasic => 'Básico';

  @override
  String evoStage(int stage) {
    return 'Fase $stage';
  }

  @override
  String get evoCurrent => 'Actual';

  @override
  String get evoUseItem => 'Al usar el objeto';

  @override
  String get evoTrade => 'Intercambio';

  @override
  String get evoTradeSubtitle => 'Al intercambiarlo';

  @override
  String evoHolding(String item) {
    return 'Equipado con $item';
  }

  @override
  String get evoFriendship => 'Amistad alta';

  @override
  String get evoLevelUp => 'Al subir de nivel';

  @override
  String get evoLevelUpTitle => 'Subir de nivel';

  @override
  String evoKnowsMove(String move) {
    return 'Sabiendo $move';
  }

  @override
  String evoLevel(int level) {
    return 'Nivel $level';
  }

  @override
  String get evoSpecialPlace => 'En un lugar especial';

  @override
  String get evoSpecial => 'Condición especial';

  @override
  String get evoSpecialSubtitle => 'Consulta los detalles en el juego';

  @override
  String get evoDay => 'de día';

  @override
  String get evoNight => 'de noche';

  @override
  String get whereTitle => 'Dónde encontrarlo';

  @override
  String get whereNone => 'No aparece en estado salvaje en ningún juego.';

  @override
  String get whereBestLabel => 'Tu mejor opción:';

  @override
  String whereBest(String place, String game, int chance) {
    return '$place en $game, con un $chance %';
  }

  @override
  String get whereGift => 'Regalo';

  @override
  String get wherePlacesNote =>
      'Los nombres de lugares vienen de PokeAPI, que solo los tiene en inglés.';

  @override
  String levelValue(int level) {
    return 'Nivel $level';
  }

  @override
  String levelRange(int min, int max) {
    return 'Nivel $min a $max';
  }

  @override
  String percent(int value) {
    return '$value %';
  }

  @override
  String listJoin(String head, String last) {
    return '$head y $last';
  }

  @override
  String get galleryTitle => 'Galería';

  @override
  String galleryCount(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count imágenes',
      one: '1 imagen',
    );
    return '$name · $_temp0';
  }

  @override
  String get galleryEmpty => 'No hay imágenes disponibles.';

  @override
  String get galleryOfficial => 'Oficial';

  @override
  String get galleryHome => 'HOME';

  @override
  String get galleryDreamWorld => 'Dream World';

  @override
  String get galleryShiny => 'Variocolor';

  @override
  String get galleryFemale => 'Hembra';

  @override
  String get typeChartShort => 'Tipos';

  @override
  String get typeChartTitle => 'Tabla de tipos';

  @override
  String get typeChartSubtitle => 'Toca un tipo para ver sus ventajas';

  @override
  String typeChartSummary(int strong, int weak) {
    return 'Fuerte contra $strong tipos, débil a $weak';
  }

  @override
  String get typeAttacking => 'Al atacar';

  @override
  String typeAttackingSubtitle(String type) {
    return 'Daño que hace un ataque de $type';
  }

  @override
  String get typeDefending => 'Al defender';

  @override
  String typeDefendingSubtitle(String type) {
    return 'Daño que recibe un Pokémon de $type';
  }

  @override
  String get typeChartNeutral => 'Contra los demás tipos, el daño es normal.';

  @override
  String get effSuper => 'Muy eficaz';

  @override
  String get effNotVery => 'Poco eficaz';

  @override
  String get effNone => 'Sin efecto';

  @override
  String get defWeak => 'Débil';

  @override
  String get defResist => 'Resiste';

  @override
  String get defImmune => 'Inmune';

  @override
  String get compareTitle => 'Comparar';

  @override
  String get compareSubtitle => 'Frente a frente';

  @override
  String get comparePick => 'Elegir Pokémon';

  @override
  String get comparePickHint => 'Elige dos Pokémon para compararlos.';

  @override
  String compareChange(String name) {
    return 'Cambiar $name';
  }

  @override
  String compareTypeAdvantage(String name) {
    return '$name tiene la ventaja de tipo';
  }

  @override
  String get compareNoTypeAdvantage => 'Ninguno tiene ventaja de tipo';

  @override
  String get compareTypeSubtitle => 'Daño de los ataques de su propio tipo';

  @override
  String compareAttacks(String attacker, String defender) {
    return '$attacker ataca\na $defender';
  }

  @override
  String compareStatsWinner(String name) {
    return '$name gana en estadísticas';
  }

  @override
  String compareStatsWins(int count) {
    return 'Es superior en $count de las seis';
  }

  @override
  String get compareStatsTie => 'Empatan en estadísticas totales';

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
