// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Pokédex';

  @override
  String get catalogSyncing => 'Preparing the Pokédex…';

  @override
  String get comingSoon => 'This section is on its way.';

  @override
  String get tabHome => 'Home';

  @override
  String get tabPokedex => 'Pokédex';

  @override
  String get tabCollection => 'Collection';

  @override
  String get tabTeams => 'Teams';

  @override
  String get homeHeadline => 'Which Pokémon are you\nlooking for today?';

  @override
  String get homeDailyTitle => 'Pokémon of the day';

  @override
  String get homeGallerySubtitle => 'Art and variants';

  @override
  String get homeTeamTitle => 'My team';

  @override
  String get homeTeamSubtitle => 'Build your team';

  @override
  String get quizEyebrow => 'Today\'s challenge';

  @override
  String get quizTitle => 'Who\'s that Pokémon?';

  @override
  String get quizTitleMultiline => 'Who\'s that\nPokémon?';

  @override
  String get regionsTitle => 'Regions';

  @override
  String get itemsTitle => 'Items';

  @override
  String pokemonCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString Pokémon';
  }

  @override
  String get searchHint => 'Name or number';

  @override
  String get filterAll => 'All';

  @override
  String get showAll => 'See all';

  @override
  String get emptySearch => 'No Pokémon match';

  @override
  String get favoritesTitle => 'Favorites';

  @override
  String favoritesSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saved',
      one: '1 saved',
      zero: 'None saved yet',
    );
    return '$_temp0';
  }

  @override
  String get emptyFavorites => 'No favorites yet. Tap the heart on any Pokémon to save it here.';

  @override
  String get emptyFavoritesOfType => 'None of your favorites are of this type.';

  @override
  String get favoriteAdd => 'Add to favorites';

  @override
  String get favoriteRemove => 'Remove from favorites';

  @override
  String favoriteRemoveNamed(String name) {
    return 'Remove $name from favorites';
  }

  @override
  String favoriteAdded(String name) {
    return '$name added to favorites';
  }

  @override
  String favoriteRemoved(String name) {
    return '$name removed from favorites';
  }

  @override
  String get undo => 'Undo';

  @override
  String get errorNetwork => 'Unable to connect. Check your internet connection and try again.';

  @override
  String get errorNotFound => 'The requested data could not be found.';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get retry => 'Try again';

  @override
  String get tabAbout => 'About';

  @override
  String get tabMoves => 'Moves';

  @override
  String get tabEvolution => 'Evolution';

  @override
  String get tabWhere => 'Where';

  @override
  String get compareWith => 'Compare with another Pokémon';

  @override
  String get galleryOpen => 'Open gallery';

  @override
  String get statTotal => 'Total';

  @override
  String statTotalValue(int total) {
    return 'Total $total';
  }

  @override
  String get statHp => 'HP';

  @override
  String get statAttack => 'Attack';

  @override
  String get statDefense => 'Defense';

  @override
  String get statSpecialAttack => 'Sp. Atk';

  @override
  String get statSpecialDefense => 'Sp. Def';

  @override
  String get statSpeed => 'Speed';

  @override
  String get abilitiesAndNatures => 'Abilities and natures';

  @override
  String get abilities => 'Abilities';

  @override
  String abilitiesOnlyOne(String name) {
    return 'Each $name has only one of them';
  }

  @override
  String get mainAbility => 'Main';

  @override
  String get hiddenAbility => 'Hidden';

  @override
  String get naturesTitle => 'Natures that suit it';

  @override
  String get naturesSubtitle => 'They raise one stat and lower another';

  @override
  String natureRaises(String stat) {
    return '+10% $stat';
  }

  @override
  String natureLowers(String stat) {
    return '−10% $stat';
  }

  @override
  String get natureAdamant => 'Adamant';

  @override
  String get natureBrave => 'Brave';

  @override
  String get natureJolly => 'Jolly';

  @override
  String get natureModest => 'Modest';

  @override
  String get natureQuiet => 'Quiet';

  @override
  String get natureTimid => 'Timid';

  @override
  String get natureFastPhysical => 'For attacking with physical moves';

  @override
  String get natureFastSpecial => 'For attacking with special moves';

  @override
  String get natureStrongPhysical => 'More physical damage instead of speed';

  @override
  String get natureStrongSpecial => 'More special damage instead of speed';

  @override
  String get natureSlowPhysical => 'For slow teams that hit with physical moves';

  @override
  String get natureSlowSpecial => 'For slow teams that hit with special moves';

  @override
  String learnLevel(int level) {
    return 'Lv. $level';
  }

  @override
  String get learnByLevel => 'By level';

  @override
  String get learnMachine => 'TM';

  @override
  String get learnEgg => 'Egg';

  @override
  String get learnTutor => 'Tutor';

  @override
  String get learnOther => 'Other';

  @override
  String get levelShort => 'LV';

  @override
  String moveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count moves',
      one: '1 move',
    );
    return '$_temp0';
  }

  @override
  String get noMoves => 'No moves recorded for this Pokémon.';

  @override
  String get movePower => 'Power';

  @override
  String get moveAccuracy => 'Accuracy';

  @override
  String get movePp => 'PP';

  @override
  String ppValue(String pp) {
    return '$pp PP';
  }

  @override
  String get damagePhysical => 'Physical';

  @override
  String get damageSpecial => 'Special';

  @override
  String get damageStatus => 'Status';

  @override
  String get moveOpenFull => 'See full details';

  @override
  String get moveTitle => 'Move';

  @override
  String moveLearnedBy(String method, String pokemon) {
    return '$pokemon · $method';
  }

  @override
  String get moveEffect => 'Effect';

  @override
  String get moveEffectiveness => 'Effectiveness';

  @override
  String get moveEffectivenessSubtitle => 'Depending on the target\'s type';

  @override
  String moveLearnedByCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Pokémon learn it',
      one: '1 Pokémon learns it',
    );
    return '$_temp0';
  }

  @override
  String get noEvolutions => 'This Pokémon does not evolve.';

  @override
  String get regionalForms => 'Regional forms';

  @override
  String regionalFormName(String name, String region) {
    return '$region $name';
  }

  @override
  String get evoBaby => 'Baby';

  @override
  String get evoBasic => 'Basic';

  @override
  String evoStage(int stage) {
    return 'Stage $stage';
  }

  @override
  String get evoCurrent => 'Current';

  @override
  String get evoUseItem => 'Using the item';

  @override
  String get evoTrade => 'Trade';

  @override
  String get evoTradeSubtitle => 'When traded';

  @override
  String evoHolding(String item) {
    return 'Holding $item';
  }

  @override
  String get evoFriendship => 'High friendship';

  @override
  String get evoLevelUp => 'On level up';

  @override
  String get evoLevelUpTitle => 'Level up';

  @override
  String evoKnowsMove(String move) {
    return 'Knowing $move';
  }

  @override
  String evoLevel(int level) {
    return 'Level $level';
  }

  @override
  String get evoSpecialPlace => 'In a special place';

  @override
  String get evoSpecial => 'Special condition';

  @override
  String get evoSpecialSubtitle => 'Check the game for details';

  @override
  String get evoDay => 'during the day';

  @override
  String get evoNight => 'at night';

  @override
  String get whereTitle => 'Where to find it';

  @override
  String get whereNone => 'It can\'t be found in the wild in any game.';

  @override
  String get whereBestLabel => 'Best option:';

  @override
  String whereBest(String place, String game, int chance) {
    return '$place in $game, at $chance%';
  }

  @override
  String get whereGift => 'Gift';

  @override
  String get wherePlacesNote => 'Place names come from PokeAPI.';

  @override
  String levelValue(int level) {
    return 'Level $level';
  }

  @override
  String levelRange(int min, int max) {
    return 'Level $min to $max';
  }

  @override
  String percent(int value) {
    return '$value%';
  }

  @override
  String listJoin(String head, String last) {
    return '$head and $last';
  }

  @override
  String get galleryTitle => 'Gallery';

  @override
  String galleryCount(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count images',
      one: '1 image',
    );
    return '$name · $_temp0';
  }

  @override
  String get galleryEmpty => 'No artwork available.';

  @override
  String get galleryOfficial => 'Official';

  @override
  String get galleryHome => 'HOME';

  @override
  String get galleryDreamWorld => 'Dream World';

  @override
  String get galleryShiny => 'Shiny';

  @override
  String get galleryFemale => 'Female';

  @override
  String get typeChartShort => 'Types';

  @override
  String get typeChartTitle => 'Type chart';

  @override
  String get typeChartSubtitle => 'Tap a type to see its matchups';

  @override
  String typeChartSummary(int strong, int weak) {
    return 'Strong against $strong types, weak to $weak';
  }

  @override
  String get typeAttacking => 'Attacking';

  @override
  String typeAttackingSubtitle(String type) {
    return 'Damage dealt by a $type move';
  }

  @override
  String get typeDefending => 'Defending';

  @override
  String typeDefendingSubtitle(String type) {
    return 'Damage taken by a $type Pokémon';
  }

  @override
  String get typeChartNeutral => 'Against every other type, damage is normal.';

  @override
  String get effSuper => 'Super effective';

  @override
  String get effNotVery => 'Not very effective';

  @override
  String get effNone => 'No effect';

  @override
  String get defWeak => 'Weak';

  @override
  String get defResist => 'Resists';

  @override
  String get defImmune => 'Immune';

  @override
  String get compareTitle => 'Compare';

  @override
  String get compareSubtitle => 'Head to head';

  @override
  String get comparePick => 'Choose a Pokémon';

  @override
  String get comparePickHint => 'Choose two Pokémon to compare them.';

  @override
  String compareChange(String name) {
    return 'Change $name';
  }

  @override
  String compareTypeAdvantage(String name) {
    return '$name has the type advantage';
  }

  @override
  String get compareNoTypeAdvantage => 'Neither has a type advantage';

  @override
  String get compareTypeSubtitle => 'Best damage with moves of its own types';

  @override
  String compareAttacks(String attacker, String defender) {
    return '$attacker attacks\n$defender';
  }

  @override
  String compareStatsWinner(String name) {
    return '$name wins on stats';
  }

  @override
  String compareStatsWins(int count) {
    return 'Higher in $count of the six';
  }

  @override
  String get compareStatsTie => 'Same base stat total';

  @override
  String get typeNormal => 'Normal';

  @override
  String get typeFire => 'Fire';

  @override
  String get typeWater => 'Water';

  @override
  String get typeGrass => 'Grass';

  @override
  String get typeElectric => 'Electric';

  @override
  String get typeIce => 'Ice';

  @override
  String get typeFighting => 'Fighting';

  @override
  String get typePoison => 'Poison';

  @override
  String get typeGround => 'Ground';

  @override
  String get typeFlying => 'Flying';

  @override
  String get typePsychic => 'Psychic';

  @override
  String get typeBug => 'Bug';

  @override
  String get typeRock => 'Rock';

  @override
  String get typeGhost => 'Ghost';

  @override
  String get typeDragon => 'Dragon';

  @override
  String get typeDark => 'Dark';

  @override
  String get typeSteel => 'Steel';

  @override
  String get typeFairy => 'Fairy';
}
