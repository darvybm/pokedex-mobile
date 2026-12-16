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
  String teamOfSix(int count) {
    return '$count de 6';
  }

  @override
  String teamSubtitle(String name, int count) {
    return '$name · $count de 6';
  }

  @override
  String get teamsOpenList => 'Ver mis equipos';

  @override
  String get teamEdit => 'Editar equipo';

  @override
  String get teamAddSlot => 'Añadir';

  @override
  String teamMemberPoints(int points) {
    return '$points puntos';
  }

  @override
  String get teamUniqueTypesLabel => 'tipos, sin repetir';

  @override
  String teamCoverageValue(int covered, int total) {
    return '$covered de $total';
  }

  @override
  String get teamCoverageLabel => 'tipos cubiertos al atacar';

  @override
  String get teamAverageLabel => 'puntos base de media';

  @override
  String get teamNavDefense => 'Defensa';

  @override
  String get teamNavAttack => 'Ataque';

  @override
  String get teamNavStats => 'Estadísticas';

  @override
  String get teamNavGaps => 'Huecos';

  @override
  String get teamCriticalTitle => 'Puntos críticos';

  @override
  String teamCriticalSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ataques que hacen cuatro veces más daño',
      one: 'Un ataque que hace cuatro veces más daño',
    );
    return '$_temp0';
  }

  @override
  String teamCriticalRow(String name, String type) {
    return '$name contra $type';
  }

  @override
  String get teamResistNone => 'Nadie del equipo resiste este tipo';

  @override
  String teamResistOnly(String name) {
    return 'Solo $name resiste este tipo';
  }

  @override
  String teamResistMany(String names) {
    return '$names resisten este tipo';
  }

  @override
  String get teamDefenseTitle => 'Defensa por tipo';

  @override
  String get teamDefenseSubtitle =>
      'Cuánto daño recibe cada uno, de más a menos peligroso para el equipo';

  @override
  String get teamDefenseColumn => 'Te atacan con';

  @override
  String get teamDefenseNote => '1 es daño normal. No cuenta habilidades ni objetos.';

  @override
  String teamDefenseSafe(int count) {
    return 'Sin ningún miembro débil · $count';
  }

  @override
  String get teamAttackTitle => 'Cobertura de ataque';

  @override
  String get teamAttackSubtitle =>
      'Tipos a los que golpean fuerte con movimientos de su propio tipo';

  @override
  String teamAttackCovered(int count) {
    return 'Con ventaja · $count';
  }

  @override
  String teamAttackMissing(int count) {
    return 'Sin ventaja · $count';
  }

  @override
  String teamCoverageSemantics(int covered, int total) {
    return '$covered de $total tipos cubiertos';
  }

  @override
  String get teamStatsTitle => 'Estadísticas del equipo';

  @override
  String teamStatsSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Media de los $count y quién destaca en cada una',
      one: 'Estadísticas de tu único miembro',
    );
    return '$_temp0';
  }

  @override
  String get teamRolesTitle => 'Reparto de ataque';

  @override
  String get teamRolesSubtitle => 'Según su estadística de ataque más alta';

  @override
  String teamPhysical(int count) {
    return 'Físico · $count';
  }

  @override
  String teamSpecial(int count) {
    return 'Especial · $count';
  }

  @override
  String get teamSpeedTitle => 'Orden de velocidad';

  @override
  String get teamSpeedSubtitle => 'Quién suele moverse primero';

  @override
  String teamGapsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Para los $count huecos',
      one: 'Para el hueco libre',
    );
    return '$_temp0';
  }

  @override
  String teamGapsSubtitleAll(int count, String types) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Con $types resistirían los $count tipos que hoy les hacen más daño',
      one: 'Con $types resistirían el tipo que hoy les hace más daño',
    );
    return '$_temp0';
  }

  @override
  String teamGapsSubtitleSome(String types, int covered, int count) {
    return 'Con $types resistirían $covered de los $count tipos que hoy les hacen más daño';
  }

  @override
  String get teamGapsNone =>
      'Ningún tipo daña a la mayoría del equipo. Cualquier Pokémon que te guste encaja.';

  @override
  String get teamResists => 'Resiste';

  @override
  String get teamFindPokemon => 'Buscar Pokémon';

  @override
  String get teamShare => 'Compartir equipo';

  @override
  String get teamEmptyMembers => 'Añade Pokémon para ver cómo se complementan.';

  @override
  String get teamsEmpty => 'Aún no tienes equipos. Crea uno y añade hasta seis Pokémon.';

  @override
  String get teamCreate => 'Crear equipo';

  @override
  String get teamViewDetails => 'Ver ficha';

  @override
  String get teamRemoveMember => 'Quitar del equipo';

  @override
  String teamMemberRemoved(String name) {
    return '$name salió del equipo';
  }

  @override
  String get teamsTitle => 'Mis equipos';

  @override
  String teamsSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count equipos guardados',
      one: '1 equipo guardado',
      zero: 'Ningún equipo guardado',
    );
    return '$_temp0';
  }

  @override
  String teamMembersCount(int count) {
    return '$count de 6 Pokémon';
  }

  @override
  String get teamInUse => 'En uso';

  @override
  String teamEditNamed(String name) {
    return 'Editar $name';
  }

  @override
  String teamAverage(int points) {
    return 'Media $points';
  }

  @override
  String teamWeakSummary(String type, int count, int total) {
    return 'Débil a $type: $count de $total';
  }

  @override
  String get teamNew => 'Nuevo equipo';

  @override
  String get teamNameLabel => 'Nombre';

  @override
  String get teamNameHint => 'Ponle un nombre';

  @override
  String get teamColorLabel => 'Color';

  @override
  String get colorGreen => 'Verde';

  @override
  String get colorOrange => 'Naranja';

  @override
  String get colorYellow => 'Amarillo';

  @override
  String get colorBlue => 'Azul';

  @override
  String get colorPink => 'Rosa';

  @override
  String get colorBlack => 'Negro';

  @override
  String get teamStartWith => 'Empezar con';

  @override
  String get teamStartEmpty => 'Equipo vacío';

  @override
  String get teamStartEmptyHint => 'Eliges los 6 desde cero';

  @override
  String get teamStartCopy => 'Una copia';

  @override
  String teamStartCopyHint(String name) {
    return 'Partes de $name';
  }

  @override
  String get teamDuplicate => 'Duplicar';

  @override
  String get teamDelete => 'Eliminar';

  @override
  String get teamSave => 'Guardar cambios';

  @override
  String teamCopyName(String name) {
    return '$name (copia)';
  }

  @override
  String teamDuplicated(String name) {
    return 'Se creó $name';
  }

  @override
  String teamDeleteConfirmTitle(String name) {
    return '¿Eliminar $name?';
  }

  @override
  String get teamDeleteConfirmBody => 'Sus Pokémon siguen en tu Pokédex. No se puede deshacer.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get close => 'Cerrar';

  @override
  String teamDefaultName(int number) {
    return 'Equipo $number';
  }

  @override
  String get teamAddTitle => 'Añadir al equipo';

  @override
  String teamSlotsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'quedan $count huecos',
      one: 'queda 1 hueco',
      zero: 'equipo completo',
    );
    return '$_temp0';
  }

  @override
  String get teamRecsTitle => 'Recomendados para tu equipo';

  @override
  String teamRecsSubtitle(String types) {
    return '$types cubren tus puntos débiles';
  }

  @override
  String get teamAllPokemon => 'Todos los Pokémon';

  @override
  String get teamResults => 'Resultados';

  @override
  String get teamInTeam => 'En el equipo';

  @override
  String teamPick(String name) {
    return 'Elegir a $name';
  }

  @override
  String teamUnpick(String name) {
    return 'Quitar a $name';
  }

  @override
  String teamNoRoom(String name) {
    return 'No quedan huecos para $name';
  }

  @override
  String get teamFreeSlot => 'Hueco libre';

  @override
  String teamCovers(int covered, int total) {
    return 'Cubres $covered de $total debilidades';
  }

  @override
  String teamCovered(String type) {
    return '$type, cubierto';
  }

  @override
  String teamNotCovered(String type) {
    return '$type, sin cubrir';
  }

  @override
  String get teamPickPrompt => 'Elige un Pokémon';

  @override
  String teamAddNames(String names) {
    return 'Añadir a $names';
  }

  @override
  String teamAddedTitle(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$names entran al equipo',
      one: '$names entra al equipo',
    );
    return '$_temp0';
  }

  @override
  String teamAddedSize(int size) {
    return 'Ya son $size de 6.';
  }

  @override
  String get teamBackToTeam => 'Volver a Mi equipo';

  @override
  String get teamChangePick => 'Cambiar la selección';

  @override
  String teamAddedTo(String name, String team) {
    return '$name entró a $team';
  }

  @override
  String teamAlreadyIn(String name, String team) {
    return '$name ya está en $team';
  }

  @override
  String teamFull(String team) {
    return '$team está completo';
  }

  @override
  String get teamView => 'Ver equipo';

  @override
  String get shareSubtitle => 'Así se verá tu imagen';

  @override
  String get shareAverageLabel => 'de media';

  @override
  String get shareCoverageLabel => 'tipos cubiertos';

  @override
  String get shareCardColor => 'Color de la tarjeta';

  @override
  String get shareSave => 'Guardar';

  @override
  String get shareImage => 'Compartir imagen';

  @override
  String get shareSaved => 'Imagen guardada en tu galería';

  @override
  String get shareFailed => 'No se pudo crear la imagen. Inténtalo de nuevo.';

  @override
  String shareMessage(String name) {
    return '$name: mi equipo Pokémon';
  }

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
