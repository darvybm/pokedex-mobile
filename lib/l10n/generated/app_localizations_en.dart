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
  String get homeDailyTitle => 'Pokémon of the day';

  @override
  String get homePokedexTitle => 'Pokédex';

  @override
  String get homePokedexSubtitle => 'Browse every Pokémon';

  @override
  String get homeFavoritesTitle => 'Favorites';

  @override
  String get homeFavoritesSubtitle => 'Your saved Pokémon';

  @override
  String get favoritesTitle => 'Favorites';

  @override
  String get searchHint => 'Search by name or number';

  @override
  String get filterAllTypes => 'All types';

  @override
  String get catalogSyncing => 'Preparing the Pokédex…';

  @override
  String get emptySearch => 'No Pokémon match your search.';

  @override
  String get emptyFavorites => 'No favorites yet. Tap the heart on any Pokémon to save it here.';

  @override
  String get errorNetwork => 'Unable to connect. Check your internet connection and try again.';

  @override
  String get errorNotFound => 'The requested data could not be found.';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get retry => 'Try again';

  @override
  String get showMore => 'Show more';

  @override
  String get favoriteAdd => 'Add to favorites';

  @override
  String get favoriteRemove => 'Remove from favorites';

  @override
  String favoriteAdded(String name) {
    return '$name added to favorites';
  }

  @override
  String favoriteRemoved(String name) {
    return '$name removed from favorites';
  }

  @override
  String get tabAbout => 'About';

  @override
  String get tabMoves => 'Moves';

  @override
  String get tabEvolution => 'Evolution';

  @override
  String get height => 'Height';

  @override
  String get weight => 'Weight';

  @override
  String get abilities => 'Abilities';

  @override
  String get hiddenAbility => 'Hidden';

  @override
  String get baseStats => 'Base stats';

  @override
  String get statTotal => 'Total';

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
  String get sprites => 'Sprites';

  @override
  String get legendary => 'Legendary';

  @override
  String get mythical => 'Mythical';

  @override
  String learnLevel(int level) {
    return 'Lv. $level';
  }

  @override
  String get learnMachine => 'TM';

  @override
  String get learnEgg => 'Egg';

  @override
  String get learnTutor => 'Tutor';

  @override
  String get learnOther => 'Other';

  @override
  String get noMoves => 'No moves recorded for this Pokémon.';

  @override
  String get movePower => 'Power';

  @override
  String get moveAccuracy => 'Accuracy';

  @override
  String get movePp => 'PP';

  @override
  String get moveCategory => 'Category';

  @override
  String get damagePhysical => 'Physical';

  @override
  String get damageSpecial => 'Special';

  @override
  String get damageStatus => 'Status';

  @override
  String get noEvolutions => 'This Pokémon does not evolve.';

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
