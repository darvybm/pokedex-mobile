// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'DexLab';

  @override
  String get catalogSyncing => 'Preparando la Pokédex…';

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
  String homeSearchSeeAll(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ver los $formatted resultados',
      one: 'Ver 1 resultado',
      zero: 'Sin resultados',
    );
    return '$_temp0';
  }

  @override
  String homeSearchNone(String search) {
    return 'Ningún Pokémon coincide con «$search»';
  }

  @override
  String get homeToday => 'Hoy';

  @override
  String get homeTeamTitle => 'Mi equipo';

  @override
  String get homeYourTeam => 'Tu equipo';

  @override
  String get homeSeeTeams => 'Ver equipos';

  @override
  String get homeNoTeamTitle => 'Aún no tienes equipo';

  @override
  String get homeNoTeamBody => 'Arma uno de hasta seis Pokémon para combatir o retar a un amigo.';

  @override
  String get homeChallengeQr => 'Retar con QR';

  @override
  String homeAddMember(String team) {
    return 'Añadir un Pokémon a $team';
  }

  @override
  String get homeExplore => 'Explorar';

  @override
  String get homeYourCollection => 'Tu colección';

  @override
  String homeCollectionCount(String caught, String total) {
    return '$caught de $total';
  }

  @override
  String get quizEyebrow => 'Reto de hoy';

  @override
  String get quizTitle => '¿Quién es ese Pokémon?';

  @override
  String get splashCredit => 'Datos de PokeAPI';

  @override
  String get regionsTitle => 'Regiones';

  @override
  String get itemsTitle => 'Objetos';

  @override
  String pokemonCount(String count) {
    return '$count Pokémon';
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
  String get infoTraining => 'Entrenamiento';

  @override
  String get infoBreeding => 'Crianza';

  @override
  String get infoDexEntries => 'Entradas de la Pokédex';

  @override
  String get infoMore => 'Más datos';

  @override
  String get infoCaptureRate => 'Ratio de captura';

  @override
  String get infoBaseFriendship => 'Amistad base';

  @override
  String get infoBaseExperience => 'Experiencia base';

  @override
  String get infoGrowthRate => 'Crecimiento';

  @override
  String get infoEvYield => 'Puntos de esfuerzo (EV) que da';

  @override
  String get infoEggGroups => 'Grupos huevo';

  @override
  String get infoEggCycles => 'Ciclos de huevo';

  @override
  String get infoGender => 'Género';

  @override
  String get infoGenderless => 'Sin género';

  @override
  String infoMale(String percent) {
    return 'Macho $percent';
  }

  @override
  String infoFemale(String percent) {
    return 'Hembra $percent';
  }

  @override
  String get infoHabitat => 'Hábitat';

  @override
  String get infoColor => 'Color en la Pokédex';

  @override
  String infoEntryFrom(String game) {
    return 'Texto de la Pokédex en $game';
  }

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
  String get evoMega => 'Megaevolución';

  @override
  String get movesGame => 'Juego';

  @override
  String get learnOnEvolution => 'Al evolucionar';

  @override
  String get learnOnEvolutionShort => 'Evo.';

  @override
  String get setMegaStone => 'Megaevoluciona en combate · una por equipo';

  @override
  String get evoMegaSubtitle => 'Megaevoluciona en combate';

  @override
  String evoMegaHolding(String item) {
    return 'Equipado con $item';
  }

  @override
  String evoMegaKnowing(String move) {
    return 'Sabiendo $move';
  }

  @override
  String get evoSpecialSubtitle => 'Consulta los detalles en el juego';

  @override
  String get evoDay => 'de día';

  @override
  String get evoNight => 'de noche';

  @override
  String get whereTitle => 'Dónde encontrarlo';

  @override
  String get whereIntro =>
      'Lugares donde aparece en estado salvaje o como regalo, juego por juego.';

  @override
  String get whereNoneTitle => 'No aparece en estado salvaje';

  @override
  String whereNoneEvolves(String name) {
    return 'Se consigue haciendo evolucionar a $name.';
  }

  @override
  String get whereNoneSpecial => 'Suele obtenerse en un encuentro especial o un evento.';

  @override
  String get whereNoneOther => 'Puede venir de un regalo, un intercambio o un juego más reciente.';

  @override
  String whereAlsoEvolves(String name) {
    return 'También lo consigues haciendo evolucionar a $name.';
  }

  @override
  String get whereBestLabel => 'Tu mejor opción:';

  @override
  String whereBest(String place, String game, int chance) {
    return '$place en $game, con un $chance %';
  }

  @override
  String get whereOtherGames => 'Otros juegos';

  @override
  String get whereGift => 'Regalo';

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
  String get galleryHomeSubtitle => 'Ilustraciones, shinies y formas';

  @override
  String get gallerySearchHint => 'Busca un Pokémon para ver sus imágenes';

  @override
  String get galleryFeatured => 'Ilustración del día';

  @override
  String galleryImageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count imágenes',
      one: '1 imagen',
    );
    return '$_temp0';
  }

  @override
  String get galleryNormalOrShiny => 'Normal o shiny';

  @override
  String get galleryByType => 'Por tipo';

  @override
  String get galleryPickHint => 'Elige uno para ver sus imágenes';

  @override
  String get galleryEmpty => 'No hay imágenes disponibles.';

  @override
  String get galleryOfficial => 'Oficial';

  @override
  String get galleryHome => 'HOME';

  @override
  String get galleryDreamWorld => 'Dream World';

  @override
  String get galleryShiny => 'Shiny';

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
  String teamAttackSummary(int covered, int total) {
    return 'Golpeas fuerte a $covered de $total tipos';
  }

  @override
  String get teamAttackAll => 'Todos los tipos tienen a alguien que los golpea fuerte.';

  @override
  String get teamAttackGaps => 'Nadie golpea fuerte a:';

  @override
  String get teamAttackColumn => 'Contra';

  @override
  String get teamAttackNobody => 'nadie';

  @override
  String get teamAttackLegend => 'Cada casilla muestra el tipo del movimiento que golpea fuerte.';

  @override
  String teamAttackSuggestion(String type, String types) {
    return 'Un movimiento de tipo $type cubriría también $types.';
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
  String teamPickTitle(String name) {
    return '¿A qué equipo añades a $name?';
  }

  @override
  String get teamAlreadyInShort => 'Ya está';

  @override
  String get teamFullShort => 'Completo';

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
  String get shareFormatStory => 'Historia';

  @override
  String get shareFormatPost => 'Publicación';

  @override
  String get shareFormatLabel => 'Formato de la imagen';

  @override
  String get shareEyebrow => 'Mi equipo Pokémon';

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
  String get regionKanto => 'Kanto';

  @override
  String get regionJohto => 'Johto';

  @override
  String get regionHoenn => 'Hoenn';

  @override
  String get regionSinnoh => 'Sinnoh';

  @override
  String get regionUnova => 'Teselia';

  @override
  String get regionKalos => 'Kalos';

  @override
  String get regionAlola => 'Alola';

  @override
  String get regionGalar => 'Galar';

  @override
  String get regionPaldea => 'Paldea';

  @override
  String generationLabel(String number) {
    return 'Generación $number';
  }

  @override
  String regionsSubtitle(String regions, String count) {
    return '$regions regiones · $count Pokémon';
  }

  @override
  String get regionSeeAll => 'Ver Pokémones';

  @override
  String get regionInCollection => 'Ver en Colección';

  @override
  String regionCaughtSemantics(int caught, int total) {
    return '$caught de $total capturados';
  }

  @override
  String get collectionTitle => 'Mi colección';

  @override
  String get collectionSubtitle => 'Tu avance en la Pokédex';

  @override
  String collectionCaughtOf(String total, String percent) {
    return 'capturados de $total · $percent';
  }

  @override
  String collectionSeenCount(String count) {
    return '$count vistos';
  }

  @override
  String get collectionByRegion => 'Por región';

  @override
  String collectionMissing(String count) {
    return 'Faltan $count';
  }

  @override
  String get collectionHint => 'Toca un Pokémon para marcarlo como visto o capturado.';

  @override
  String get collectionEmptyFilter => 'Todavía no hay Pokémon en esta lista';

  @override
  String get collectionMark => 'Marcar en la colección';

  @override
  String get filterCaught => 'Capturados';

  @override
  String get filterSeen => 'Vistos';

  @override
  String get filterMissing => 'Faltan';

  @override
  String get statusCaught => 'Capturado';

  @override
  String get statusSeen => 'Visto';

  @override
  String get statusUnseen => 'Sin ver';

  @override
  String get statusCaughtHint => 'Lo tienes';

  @override
  String get statusSeenHint => 'Te lo has cruzado';

  @override
  String get statusUnseenHint => 'Aún no lo encuentras';

  @override
  String get shiniesTitle => 'Pokémon shiny';

  @override
  String shiniesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count conseguidos',
      one: '1 conseguido',
      zero: 'Ninguno conseguido',
    );
    return '$_temp0';
  }

  @override
  String shiniesHunting(int count) {
    return '$count en búsqueda';
  }

  @override
  String shinyFoundAfter(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Conseguido tras $formatted encuentros',
      one: 'Conseguido al primer encuentro',
    );
    return '$_temp0';
  }

  @override
  String get shinyHuntingTitle => 'En búsqueda';

  @override
  String get shinyHuntingSubtitle => 'Suma uno cada vez que te aparezca';

  @override
  String shinyEncounters(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted encuentros',
      one: '1 encuentro',
    );
    return '$_temp0';
  }

  @override
  String shinyChance(String percent) {
    return '$percent de que ya hubiera salido';
  }

  @override
  String shinyAddOne(String name) {
    return 'Sumar un encuentro con $name';
  }

  @override
  String get shinyOddsTitle => 'Probabilidad';

  @override
  String get shinyOddsSubtitle => 'Encuentro normal, sin bonificaciones';

  @override
  String shinyOddsValue(String odds) {
    return '1 de $odds';
  }

  @override
  String get shinyOddsCurrent => 'Desde X e Y';

  @override
  String get shinyOddsLegacy => 'Juegos anteriores';

  @override
  String get shinyNewHunt => 'Nueva búsqueda';

  @override
  String get shinyPickTitle => '¿Qué shiny buscas?';

  @override
  String shinyAlreadyHunting(String name) {
    return 'Ya estás buscando a $name';
  }

  @override
  String get shinyFoundAction => '¡Ya salió!';

  @override
  String get shinySubtractOne => 'Restar un encuentro';

  @override
  String get shinyDelete => 'Eliminar búsqueda';

  @override
  String shinyDeleteConfirm(String name) {
    return '¿Eliminar la búsqueda de $name? Se perderá el contador.';
  }

  @override
  String shinyFoundToast(String name) {
    return '¡Enhorabuena! $name ya figura como capturado';
  }

  @override
  String get shinyEmpty => 'Empieza una búsqueda y cuenta cada encuentro hasta que salga el shiny.';

  @override
  String get shinyFoundListTitle => 'Conseguidos';

  @override
  String get shinyNormalForm => 'Normal';

  @override
  String get quizPractice => 'Práctica';

  @override
  String quizStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Racha: $count días',
      one: 'Racha: 1 día',
    );
    return '$_temp0';
  }

  @override
  String quizAttempts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count intentos',
      one: '1 intento',
      zero: 'Sin intentos',
    );
    return '$_temp0';
  }

  @override
  String quizCorrect(String name) {
    return '¡Es $name!';
  }

  @override
  String get quizWrong => 'No es ese. Prueba otra vez.';

  @override
  String quizFailed(String name) {
    return 'Era $name';
  }

  @override
  String get quizComeBack => 'Vuelve mañana por otro reto.';

  @override
  String get quizPracticeAgain => 'Practicar con otro';

  @override
  String get quizSilhouette => 'Silueta de un Pokémon';

  @override
  String get quizSolvedToday => 'Resuelto hoy';

  @override
  String get itemsSubtitle => 'Piedras, bayas y equipables';

  @override
  String get itemsSearchHint => 'Buscar objeto';

  @override
  String get itemGroupEvolution => 'Evolutivos';

  @override
  String get itemGroupBerries => 'Bayas';

  @override
  String get itemGroupHeld => 'Equipables';

  @override
  String get itemSectionEvolution => 'Objetos evolutivos';

  @override
  String get itemFeatured => 'Objeto evolutivo';

  @override
  String itemEvolvesList(String names) {
    return '$names y otros';
  }

  @override
  String get itemEvolutions => 'Qué hace evolucionar';

  @override
  String get itemsEmpty => 'Ningún objeto coincide';

  @override
  String get itemNoDescription => 'Sin descripción por ahora.';

  @override
  String get filterTitle => 'Filtrar';

  @override
  String get filterOpen => 'Filtros';

  @override
  String filterActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filtros activos',
      one: '1 filtro activo',
      zero: 'Sin filtros',
    );
    return '$_temp0';
  }

  @override
  String get filterClear => 'Borrar';

  @override
  String get filterType => 'Tipo';

  @override
  String get filterGeneration => 'Generación';

  @override
  String get filterNotCaught => 'Me faltan';

  @override
  String filterShowResults(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ver $formatted Pokémon',
      one: 'Ver 1 Pokémon',
      zero: 'Ningún Pokémon coincide',
    );
    return '$_temp0';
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

  @override
  String get battleTitle => 'Combate';

  @override
  String get battleCardSubtitle =>
      'Ajusta cómo pelea cada miembro y combate contra tus otros equipos o los de un amigo.';

  @override
  String get battleSets => 'Sets de combate';

  @override
  String get battleSetsSubtitle =>
      'Movimientos, habilidad, objeto, naturaleza y EV de cada miembro';

  @override
  String get battlePickOpponent => 'Elige el equipo rival';

  @override
  String get battleNoOpponents => 'Crea otro equipo con Pokémon para enfrentarlo.';

  @override
  String get battlePreparing => 'Preparando combate…';

  @override
  String battleVersus(String a, String b) {
    return '$a vs. $b';
  }

  @override
  String battleIntroLabel(String mine, String rival) {
    return 'Comienza el combate: $mine contra $rival';
  }

  @override
  String get battleStartMessage => '¡Comienza el combate!';

  @override
  String get teamCreateTitle => 'Crear equipo';

  @override
  String get teamCreateManual => 'A mano';

  @override
  String get teamCreateManualHint => 'Le pones nombre y eliges cada Pokémon';

  @override
  String get teamCreateBring => 'Traer un equipo';

  @override
  String get teamCreateGenerate => 'Que la app lo arme';

  @override
  String get teamGenerateRandom => 'Equipo al azar';

  @override
  String get teamGenerateRandomHint => 'Seis Pokémon variados que se cubren entre sí';

  @override
  String get teamGenerateAround => 'Alrededor de un Pokémon';

  @override
  String get teamGenerateAroundHint => 'Eliges uno y la app cubre sus debilidades';

  @override
  String get teamGenerateType => 'Por tipo';

  @override
  String get teamGenerateTypeHint => 'Un equipo temático de un solo tipo';

  @override
  String get teamGenerateAroundPick => 'Armar alrededor de…';

  @override
  String get teamGenerateTypePick => 'Elige un tipo';

  @override
  String get teamGenerateRandomName => 'Equipo sorpresa';

  @override
  String teamGenerateAroundName(String name) {
    return 'Equipo de $name';
  }

  @override
  String teamGenerateTypeName(String type) {
    return 'Equipo $type';
  }

  @override
  String get teamGenerateSetsNote =>
      'Cada uno lleva un set de combate sugerido; puedes cambiarlo después.';

  @override
  String get teamGenerateAgain => 'Otra combinación';

  @override
  String get teamGenerateCreate => 'Crear equipo';

  @override
  String teamGenerateCreated(String name) {
    return '$name creado';
  }

  @override
  String get teamGenerateFailed =>
      'No se pudo armar el equipo. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get battleResultVictory => '¡VICTORIA!';

  @override
  String get battleResultDefeat => 'DERROTA';

  @override
  String battleResultWins(String team) {
    return 'Gana $team';
  }

  @override
  String battleResultStanding(int up, int total) {
    return '$up de $total en pie';
  }

  @override
  String battleResultTurns(int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: '$turns turnos',
      one: '1 turno',
    );
    return '$_temp0';
  }

  @override
  String get battleResultMvp => 'Pokémon del combate';

  @override
  String battleResultKnockedOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Debilitó a $count rivales',
      one: 'Debilitó a 1 rival',
      zero: 'Sin rivales debilitados',
    );
    return '$_temp0';
  }

  @override
  String battleResultSummaryWon(String team, int turns, String mvp) {
    return 'Victoria. Gana $team en $turns turnos. Pokémon del combate: $mvp.';
  }

  @override
  String battleResultSummaryLost(String team, int turns, String mvp) {
    return 'Derrota. Gana $team en $turns turnos. Pokémon del combate: $mvp.';
  }

  @override
  String get battleMegaTag => 'MEGA';

  @override
  String get battleIntroLevel => 'Nv.';

  @override
  String get battleLogShort => 'Registro';

  @override
  String get battleExportLog => 'Exportar registro';

  @override
  String get battleExportHeading => 'Registro de combate';

  @override
  String battleExportDate(String date) {
    return 'Fecha: $date';
  }

  @override
  String battleExportResult(String team, int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: 'Ganó $team en $turns turnos',
      one: 'Ganó $team en 1 turno',
    );
    return '$_temp0';
  }

  @override
  String battleExportDraw(int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: 'Empate tras $turns turnos',
      one: 'Empate tras 1 turno',
    );
    return '$_temp0';
  }

  @override
  String get battleExportTeams => 'Equipos';

  @override
  String get battleExportFailed => 'No se pudo exportar el registro. Inténtalo de nuevo.';

  @override
  String get teamLeadBadge => 'Sale primero';

  @override
  String get teamMakeLead => 'Que salga primero';

  @override
  String teamLeadSet(String name) {
    return '$name saldrá primero en tus combates';
  }

  @override
  String get teamReorderHint =>
      'Mantén pulsado un Pokémon para cambiar el orden. El primero abre el combate.';

  @override
  String battleWinner(String team) {
    return 'Gana $team';
  }

  @override
  String get battleDrawResult => 'Empate';

  @override
  String battleTurns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count turnos',
      one: '1 turno',
    );
    return '$_temp0';
  }

  @override
  String battleRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Le quedan $count Pokémon',
      one: 'Le queda 1 Pokémon',
    );
    return '$_temp0';
  }

  @override
  String get battleAgain => 'Otro combate';

  @override
  String get battleLogTitle => 'Qué pasó';

  @override
  String get battleFailed => 'No se pudo simular el combate. Inténtalo de nuevo.';

  @override
  String battleLogTurn(int turn) {
    return 'Turno $turn';
  }

  @override
  String battleLogSwitch(String team, String pokemon) {
    return '$team saca a $pokemon';
  }

  @override
  String battleLogMove(String pokemon, String move) {
    return '$pokemon usó $move';
  }

  @override
  String battleLogDamage(String pokemon, String percent) {
    return '$pokemon perdió un $percent de sus PS';
  }

  @override
  String battleLogHeal(String pokemon, String percent) {
    return '$pokemon recuperó un $percent de sus PS';
  }

  @override
  String get battleLogSuper => '¡Es muy eficaz!';

  @override
  String get battleLogResisted => 'No es muy eficaz…';

  @override
  String battleLogImmune(String pokemon) {
    return 'No afecta a $pokemon…';
  }

  @override
  String get battleLogCrit => '¡Un golpe crítico!';

  @override
  String battleLogMiss(String pokemon) {
    return '¡$pokemon esquivó el ataque!';
  }

  @override
  String battleLogFaint(String pokemon) {
    return '¡$pokemon se debilitó!';
  }

  @override
  String battleLogBurn(String pokemon) {
    return '¡$pokemon se quemó!';
  }

  @override
  String battleLogParalysis(String pokemon) {
    return '¡$pokemon está paralizado!';
  }

  @override
  String battleLogSleep(String pokemon) {
    return '¡$pokemon se durmió!';
  }

  @override
  String battleLogFreeze(String pokemon) {
    return '¡$pokemon se congeló!';
  }

  @override
  String battleLogPoison(String pokemon) {
    return '¡$pokemon fue envenenado!';
  }

  @override
  String battleLogToxic(String pokemon) {
    return '¡$pokemon fue gravemente envenenado!';
  }

  @override
  String battleLogStatUp(String pokemon, String stat) {
    return '¡Subió $stat de $pokemon!';
  }

  @override
  String battleLogStatDown(String pokemon, String stat) {
    return '¡Bajó $stat de $pokemon!';
  }

  @override
  String battleLogWin(String team) {
    return '¡$team gana el combate!';
  }

  @override
  String get battleLogDraw => 'El combate terminó en empate.';

  @override
  String get battleStatAccuracy => 'precisión';

  @override
  String get battleStatEvasion => 'evasión';

  @override
  String get battleTest => 'Combatir';

  @override
  String get battleQrTitle => 'Combate con un amigo';

  @override
  String get battleQrSubtitle =>
      'Intercambien códigos QR y los dos teléfonos verán el mismo combate.';

  @override
  String get battleQrShow => 'El código de tu equipo';

  @override
  String get battleQrHint =>
      'Escaneen la carta del otro. ¿Están lejos? Envía tu equipo y pega el código que te mande tu rival.';

  @override
  String get battleHomeSubtitle => 'Reta a un amigo con un QR o enfrenta tus propios equipos.';

  @override
  String get battleYourTeam => 'Tu equipo';

  @override
  String get battleChangeTeam => 'Cambiar equipo';

  @override
  String get battleNeedTeam => 'Arma un equipo con al menos un Pokémon para combatir.';

  @override
  String get battleGoToTeams => 'Ir a Equipos';

  @override
  String get battleEditSets => 'Ajustar sets';

  @override
  String get battleHistory => 'Historial';

  @override
  String get battleHistoryEmpty => 'Aquí aparecerán tus combates, listos para volver a verlos.';

  @override
  String battleHistoryVs(String rival) {
    return 'vs $rival';
  }

  @override
  String get battleReplay => 'Volver a ver';

  @override
  String get battleClearHistory => 'Borrar historial';

  @override
  String get battleClearHistoryConfirm =>
      '¿Borrar todos los combates del historial? Tus equipos y rivales se quedan.';

  @override
  String get battleClear => 'Borrar';

  @override
  String get battleWins => 'Victorias';

  @override
  String get battleLosses => 'Derrotas';

  @override
  String get battleDraws => 'Empates';

  @override
  String get battleWin => 'Victoria';

  @override
  String get teamImport => 'Importar';

  @override
  String get teamExport => 'Exportar equipo';

  @override
  String get teamExportAll => 'Exportar todos los equipos';

  @override
  String get teamImportTitle => 'Importar equipos';

  @override
  String get teamImportPaste => 'Pegar un código o texto';

  @override
  String get teamImportPasteHint =>
      'Un código de DexLab, un archivo de DexLab o un equipo de Showdown';

  @override
  String get teamImportScan => 'Escanear un QR';

  @override
  String get teamImportScanHint => 'Con la cámara o desde una imagen';

  @override
  String get teamImportFile => 'Abrir un archivo';

  @override
  String get teamImportFileHint => 'Un archivo de DexLab (.json) o texto de Showdown (.txt)';

  @override
  String get teamExportCode => 'Código corto';

  @override
  String get teamExportCodeHint => 'Para enviar por chat; se importa con Pegar';

  @override
  String get teamExportFile => 'Archivo de DexLab';

  @override
  String get teamExportFileHint => 'Todo exacto, con sus sets, para un respaldo u otro teléfono';

  @override
  String get teamExportShowdownCopy => 'Copiar texto de Showdown';

  @override
  String get teamExportShowdownShare => 'Compartir texto de Showdown';

  @override
  String get teamExportShowdownHint => 'Para Pokémon Showdown y otras herramientas de equipos';

  @override
  String get teamExportCopied => 'Copiado';

  @override
  String get teamExportEmpty => 'Todavía no tienes equipos con Pokémon para exportar.';

  @override
  String teamExportMessage(String team, String code) {
    return 'Mi equipo «$team» para DexLab. Para guardarlo: Equipos, Importar, Pegar un código o texto.\n\n$code';
  }

  @override
  String teamImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se importaron $count equipos',
      one: 'Se importó 1 equipo',
    );
    return '$_temp0';
  }

  @override
  String get teamImportNothing =>
      'Ahí no hay equipos. Copia el código, el archivo o el equipo de Showdown completo e inténtalo de nuevo.';

  @override
  String get teamImportFailed =>
      'No se puede leer ese archivo. Puede ser de una versión más nueva de la app.';

  @override
  String get teamImportedName => 'Equipo importado';

  @override
  String get battleShareTeam => 'Enviar equipo';

  @override
  String get battlePasteCode => 'Pegar código';

  @override
  String get battlePasteInvalid =>
      'Lo que copiaste no tiene un código de equipo. Copia el mensaje completo de tu rival e inténtalo de nuevo.';

  @override
  String battleShareMessage(String team, String code) {
    return 'Combate contra mi equipo «$team» en DexLab: abre Combate, entra en Combate con un amigo y escanea esta imagen, o copia este mensaje y toca Pegar código.\n\n$code';
  }

  @override
  String get battlePickImage => 'Elegir una imagen';

  @override
  String get battleImageNoCode =>
      'Esa imagen no tiene un código de equipo. Elige la carta que te envió tu rival.';

  @override
  String get battleScanRival => 'Escanear al rival';

  @override
  String get battleScanHint => 'Apunta la cámara al código del equipo rival';

  @override
  String get battleScanInvalid => 'Este código no es un equipo de DexLab.';

  @override
  String get battleCameraDenied =>
      'Permite el acceso a la cámara para escanear el código de tu rival.';

  @override
  String get battleSavedRivals => 'Rivales guardados';

  @override
  String get battleMyTeams => 'Tus equipos';

  @override
  String battleRivalScanned(String date) {
    return 'Escaneado el $date';
  }

  @override
  String get battleDeleteRival => 'Eliminar rival';

  @override
  String battleDeleteRivalConfirm(String team) {
    return '¿Eliminar a $team de tus rivales?';
  }

  @override
  String get battleDelete => 'Eliminar';

  @override
  String get battlePause => 'Pausa';

  @override
  String get battleResume => 'Reanudar';

  @override
  String get battleSkip => 'Saltar al resultado';

  @override
  String get battleSpeed => 'Velocidad';

  @override
  String get battlePreviousTurn => 'Turno anterior';

  @override
  String get battleNextTurn => 'Turno siguiente';

  @override
  String get battleSoundOn => 'Sonido activado';

  @override
  String get battleSoundOff => 'Sonido desactivado';

  @override
  String get battleFullLog => 'Registro completo';

  @override
  String get battleChangeRival => 'Cambiar rival';

  @override
  String get battleMegaBanner => '¡Megaevolución!';

  @override
  String battleLogMega(String pokemon) {
    return '¡$pokemon megaevolucionó!';
  }

  @override
  String battleLogCant(String pokemon) {
    return '¡$pokemon no se puede mover!';
  }

  @override
  String battleLogCantSleep(String pokemon) {
    return '$pokemon está profundamente dormido.';
  }

  @override
  String battleLogCantFreeze(String pokemon) {
    return '¡$pokemon está congelado!';
  }

  @override
  String battleLogCantParalysis(String pokemon) {
    return '¡$pokemon está paralizado! No se puede mover.';
  }

  @override
  String battleLogFlinch(String pokemon) {
    return '¡$pokemon retrocedió!';
  }

  @override
  String battleLogRecharge(String pokemon) {
    return '¡$pokemon necesita recuperarse!';
  }

  @override
  String get battleLogRain => '¡Empezó a llover!';

  @override
  String get battleLogSun => '¡El sol pega con fuerza!';

  @override
  String get battleLogSand => '¡Se desató una tormenta de arena!';

  @override
  String get battleLogSnow => '¡Empezó a nevar!';

  @override
  String get battleLogWeatherEnd => 'El tiempo volvió a la normalidad.';

  @override
  String battleLogDamageFrom(String pokemon, String percent, String cause) {
    return '$pokemon perdió un $percent de sus PS por $cause';
  }

  @override
  String battleLogHealFrom(String pokemon, String percent, String cause) {
    return '$pokemon recuperó un $percent de sus PS con $cause';
  }

  @override
  String get battleCauseRecoil => 'el retroceso';

  @override
  String get battleCausePoison => 'el veneno';

  @override
  String get battleCauseBurn => 'la quemadura';

  @override
  String get battleCauseConfusion => 'la confusión';

  @override
  String get battleCauseDrain => 'la energía absorbida';

  @override
  String battleLogDrowsy(String pokemon) {
    return '¡$pokemon se está adormeciendo!';
  }

  @override
  String battleLogCursed(String pokemon) {
    return '¡Una maldición cayó sobre $pokemon!';
  }

  @override
  String battleLogConfused(String pokemon) {
    return '¡$pokemon está confuso!';
  }

  @override
  String battleLogConfusionEnd(String pokemon) {
    return '¡$pokemon ya no está confuso!';
  }

  @override
  String battleLogSubstitute(String pokemon) {
    return '¡$pokemon creó un sustituto!';
  }

  @override
  String battleLogSubstituteEnd(String pokemon) {
    return '¡El sustituto de $pokemon desapareció!';
  }

  @override
  String battleLogSubstituteHit(String pokemon) {
    return '¡El sustituto recibió el golpe en lugar de $pokemon!';
  }

  @override
  String battleLogTaunt(String pokemon) {
    return '¡$pokemon cayó en la provocación!';
  }

  @override
  String battleLogTauntEnd(String pokemon) {
    return '¡$pokemon se libró de la provocación!';
  }

  @override
  String battleLogEncore(String pokemon) {
    return '¡$pokemon tiene que repetir su movimiento!';
  }

  @override
  String battleLogEncoreEnd(String pokemon) {
    return '¡$pokemon ya puede elegir otro movimiento!';
  }

  @override
  String battleLogSeeded(String pokemon) {
    return '¡Las drenadoras atraparon a $pokemon!';
  }

  @override
  String battleLogSeedEnd(String pokemon) {
    return '¡$pokemon se libró de las drenadoras!';
  }

  @override
  String battleLogSideStart(String condition, String team) {
    return '¡$condition afecta ahora al lado de $team!';
  }

  @override
  String battleLogSideEnd(String condition, String team) {
    return '¡$condition desapareció del lado de $team!';
  }

  @override
  String battleLogFieldStart(String condition) {
    return '¡$condition entró en acción!';
  }

  @override
  String battleLogFieldEnd(String condition) {
    return '¡$condition terminó!';
  }

  @override
  String battleLogCharge(String pokemon, String move) {
    return '¡$pokemon se prepara para usar $move!';
  }

  @override
  String battleLogItemUsed(String pokemon, String item) {
    return '¡$pokemon usó su $item!';
  }

  @override
  String battleLogItemEaten(String pokemon, String item) {
    return '¡$pokemon se comió su $item!';
  }

  @override
  String battleLogItemLost(String pokemon, String item) {
    return '¡$pokemon perdió su $item!';
  }

  @override
  String battleLogItemObtained(String pokemon, String item) {
    return '¡$pokemon obtuvo $item!';
  }

  @override
  String battleLogAbility(String pokemon, String ability) {
    return '¡$ability de $pokemon!';
  }

  @override
  String battleLogProtect(String pokemon) {
    return '¡$pokemon se está protegiendo!';
  }

  @override
  String battleLogProtected(String pokemon) {
    return '¡$pokemon se protegió del ataque!';
  }

  @override
  String get battleLogFail => '¡Pero falló!';

  @override
  String battleLogHitCount(int count) {
    return '¡Golpeó $count veces!';
  }

  @override
  String get battleLogClearBoosts => '¡Se eliminaron todos los cambios en las características!';

  @override
  String get battleStatusBrn => 'QUE';

  @override
  String get battleStatusPar => 'PAR';

  @override
  String get battleStatusPsn => 'ENV';

  @override
  String get battleStatusSlp => 'DOR';

  @override
  String get battleStatusFrz => 'CON';

  @override
  String get battleHp => 'PS';

  @override
  String get battleVictory => '¡Victoria!';

  @override
  String get battleDefeat => 'Derrota';

  @override
  String setEditorTitle(String pokemon) {
    return 'Cómo pelea $pokemon';
  }

  @override
  String get setSuggested => 'Set sugerido';

  @override
  String get setEdited => 'Set editado';

  @override
  String get setMoves => 'Movimientos';

  @override
  String get setAbility => 'Habilidad';

  @override
  String get setItem => 'Objeto';

  @override
  String get setNature => 'Naturaleza';

  @override
  String get setEvs => 'Puntos de esfuerzo (EV)';

  @override
  String setEvsLeft(int count) {
    return 'Quedan $count de 510';
  }

  @override
  String get setSave => 'Guardar set';

  @override
  String get setReset => 'Usar la sugerencia';

  @override
  String get setSaved => 'Set guardado';

  @override
  String get setNoItem => 'Sin objeto';

  @override
  String get setPickMove => 'Elige un movimiento';

  @override
  String get setSearchMoves => 'Busca un movimiento';

  @override
  String get setHidden => 'Habilidad oculta';

  @override
  String get setMegaAbility => 'Al megaevolucionar:';

  @override
  String get setNeutralNature => 'No cambia estadísticas';

  @override
  String get setMoveRequired => 'Elige al menos un movimiento';

  @override
  String get setRemoveMove => 'Quitar movimiento';

  @override
  String get natureHardy => 'Fuerte';

  @override
  String get natureLonely => 'Huraña';

  @override
  String get natureNaughty => 'Pícara';

  @override
  String get natureBold => 'Osada';

  @override
  String get natureDocile => 'Dócil';

  @override
  String get natureRelaxed => 'Plácida';

  @override
  String get natureImpish => 'Agitada';

  @override
  String get natureLax => 'Floja';

  @override
  String get natureHasty => 'Activa';

  @override
  String get natureSerious => 'Seria';

  @override
  String get natureNaive => 'Ingenua';

  @override
  String get natureMild => 'Afable';

  @override
  String get natureBashful => 'Tímida';

  @override
  String get natureRash => 'Alocada';

  @override
  String get natureCalm => 'Serena';

  @override
  String get natureGentle => 'Amable';

  @override
  String get natureSassy => 'Grosera';

  @override
  String get natureCareful => 'Cauta';

  @override
  String get natureQuirky => 'Rara';

  @override
  String get battleRivalTeam => 'Equipo rival';

  @override
  String get battleRivalSaved => 'Guardado en tus rivales';

  @override
  String get battleRivalSave => 'Guardar';

  @override
  String get battleRivalSavedShort => 'Guardado';

  @override
  String get battleRivalYours => 'Es tuyo';

  @override
  String get battleSend => 'Enviar';
}
