import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en'), Locale('es')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'DexLab'**
  String get appTitle;

  /// No description provided for @catalogSyncing.
  ///
  /// In en, this message translates to:
  /// **'Preparing the Pokédex…'**
  String get catalogSyncing;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabPokedex.
  ///
  /// In en, this message translates to:
  /// **'Pokédex'**
  String get tabPokedex;

  /// No description provided for @tabCollection.
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get tabCollection;

  /// No description provided for @tabTeams.
  ///
  /// In en, this message translates to:
  /// **'Teams'**
  String get tabTeams;

  /// No description provided for @homeHeadline.
  ///
  /// In en, this message translates to:
  /// **'Which Pokémon are you\nlooking for today?'**
  String get homeHeadline;

  /// No description provided for @homeDailyTitle.
  ///
  /// In en, this message translates to:
  /// **'Pokémon of the day'**
  String get homeDailyTitle;

  /// No description provided for @homeSearchSeeAll.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No results} =1{See 1 result} other{See all {formatted} results}}'**
  String homeSearchSeeAll(int count, String formatted);

  /// No description provided for @homeSearchNone.
  ///
  /// In en, this message translates to:
  /// **'No Pokémon match “{search}”'**
  String homeSearchNone(String search);

  /// No description provided for @homeToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get homeToday;

  /// No description provided for @homeTeamTitle.
  ///
  /// In en, this message translates to:
  /// **'My team'**
  String get homeTeamTitle;

  /// No description provided for @homeYourTeam.
  ///
  /// In en, this message translates to:
  /// **'Your team'**
  String get homeYourTeam;

  /// No description provided for @homeSeeTeams.
  ///
  /// In en, this message translates to:
  /// **'See teams'**
  String get homeSeeTeams;

  /// No description provided for @homeNoTeamTitle.
  ///
  /// In en, this message translates to:
  /// **'No team yet'**
  String get homeNoTeamTitle;

  /// No description provided for @homeNoTeamBody.
  ///
  /// In en, this message translates to:
  /// **'Build one of up to six Pokémon to battle or challenge a friend.'**
  String get homeNoTeamBody;

  /// No description provided for @homeChallengeQr.
  ///
  /// In en, this message translates to:
  /// **'Challenge by QR'**
  String get homeChallengeQr;

  /// No description provided for @homeAddMember.
  ///
  /// In en, this message translates to:
  /// **'Add a Pokémon to {team}'**
  String homeAddMember(String team);

  /// No description provided for @homeExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get homeExplore;

  /// No description provided for @homeYourCollection.
  ///
  /// In en, this message translates to:
  /// **'Your collection'**
  String get homeYourCollection;

  /// No description provided for @homeCollectionCount.
  ///
  /// In en, this message translates to:
  /// **'{caught} of {total}'**
  String homeCollectionCount(String caught, String total);

  /// No description provided for @quizEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Today\'s challenge'**
  String get quizEyebrow;

  /// No description provided for @quizTitle.
  ///
  /// In en, this message translates to:
  /// **'Who\'s that Pokémon?'**
  String get quizTitle;

  /// No description provided for @splashCredit.
  ///
  /// In en, this message translates to:
  /// **'Data from PokeAPI'**
  String get splashCredit;

  /// No description provided for @regionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Regions'**
  String get regionsTitle;

  /// No description provided for @itemsTitle.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get itemsTitle;

  /// No description provided for @pokemonCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Pokémon'**
  String pokemonCount(String count);

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Name or number'**
  String get searchHint;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @showAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get showAll;

  /// No description provided for @emptySearch.
  ///
  /// In en, this message translates to:
  /// **'No Pokémon match'**
  String get emptySearch;

  /// No description provided for @favoritesTitle.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favoritesTitle;

  /// No description provided for @favoritesSaved.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{None saved yet} =1{1 saved} other{{count} saved}}'**
  String favoritesSaved(int count);

  /// No description provided for @emptyFavorites.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet. Tap the heart on any Pokémon to save it here.'**
  String get emptyFavorites;

  /// No description provided for @emptyFavoritesOfType.
  ///
  /// In en, this message translates to:
  /// **'None of your favorites are of this type.'**
  String get emptyFavoritesOfType;

  /// No description provided for @favoriteAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get favoriteAdd;

  /// No description provided for @favoriteRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get favoriteRemove;

  /// No description provided for @favoriteRemoveNamed.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from favorites'**
  String favoriteRemoveNamed(String name);

  /// No description provided for @favoriteAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} added to favorites'**
  String favoriteAdded(String name);

  /// No description provided for @favoriteRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} removed from favorites'**
  String favoriteRemoved(String name);

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Unable to connect. Check your internet connection and try again.'**
  String get errorNetwork;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'The requested data could not be found.'**
  String get errorNotFound;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @tabAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get tabAbout;

  /// No description provided for @tabMoves.
  ///
  /// In en, this message translates to:
  /// **'Moves'**
  String get tabMoves;

  /// No description provided for @tabEvolution.
  ///
  /// In en, this message translates to:
  /// **'Evolution'**
  String get tabEvolution;

  /// No description provided for @tabWhere.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get tabWhere;

  /// No description provided for @compareWith.
  ///
  /// In en, this message translates to:
  /// **'Compare with another Pokémon'**
  String get compareWith;

  /// No description provided for @galleryOpen.
  ///
  /// In en, this message translates to:
  /// **'Open gallery'**
  String get galleryOpen;

  /// No description provided for @infoTraining.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get infoTraining;

  /// No description provided for @infoBreeding.
  ///
  /// In en, this message translates to:
  /// **'Breeding'**
  String get infoBreeding;

  /// No description provided for @infoDexEntries.
  ///
  /// In en, this message translates to:
  /// **'Pokédex entries'**
  String get infoDexEntries;

  /// No description provided for @infoMore.
  ///
  /// In en, this message translates to:
  /// **'More data'**
  String get infoMore;

  /// No description provided for @infoCaptureRate.
  ///
  /// In en, this message translates to:
  /// **'Catch rate'**
  String get infoCaptureRate;

  /// No description provided for @infoBaseFriendship.
  ///
  /// In en, this message translates to:
  /// **'Base friendship'**
  String get infoBaseFriendship;

  /// No description provided for @infoBaseExperience.
  ///
  /// In en, this message translates to:
  /// **'Base experience'**
  String get infoBaseExperience;

  /// No description provided for @infoGrowthRate.
  ///
  /// In en, this message translates to:
  /// **'Growth rate'**
  String get infoGrowthRate;

  /// No description provided for @infoEvYield.
  ///
  /// In en, this message translates to:
  /// **'Effort values (EVs) it gives'**
  String get infoEvYield;

  /// No description provided for @infoEggGroups.
  ///
  /// In en, this message translates to:
  /// **'Egg groups'**
  String get infoEggGroups;

  /// No description provided for @infoEggCycles.
  ///
  /// In en, this message translates to:
  /// **'Egg cycles'**
  String get infoEggCycles;

  /// No description provided for @infoGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get infoGender;

  /// No description provided for @infoGenderless.
  ///
  /// In en, this message translates to:
  /// **'Genderless'**
  String get infoGenderless;

  /// No description provided for @infoMale.
  ///
  /// In en, this message translates to:
  /// **'Male {percent}'**
  String infoMale(String percent);

  /// No description provided for @infoFemale.
  ///
  /// In en, this message translates to:
  /// **'Female {percent}'**
  String infoFemale(String percent);

  /// No description provided for @infoHabitat.
  ///
  /// In en, this message translates to:
  /// **'Habitat'**
  String get infoHabitat;

  /// No description provided for @infoColor.
  ///
  /// In en, this message translates to:
  /// **'Pokédex color'**
  String get infoColor;

  /// No description provided for @infoEntryFrom.
  ///
  /// In en, this message translates to:
  /// **'Pokédex text in {game}'**
  String infoEntryFrom(String game);

  /// No description provided for @statTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get statTotal;

  /// No description provided for @statTotalValue.
  ///
  /// In en, this message translates to:
  /// **'Total {total}'**
  String statTotalValue(int total);

  /// No description provided for @statHp.
  ///
  /// In en, this message translates to:
  /// **'HP'**
  String get statHp;

  /// No description provided for @statAttack.
  ///
  /// In en, this message translates to:
  /// **'Attack'**
  String get statAttack;

  /// No description provided for @statDefense.
  ///
  /// In en, this message translates to:
  /// **'Defense'**
  String get statDefense;

  /// No description provided for @statSpecialAttack.
  ///
  /// In en, this message translates to:
  /// **'Sp. Atk'**
  String get statSpecialAttack;

  /// No description provided for @statSpecialDefense.
  ///
  /// In en, this message translates to:
  /// **'Sp. Def'**
  String get statSpecialDefense;

  /// No description provided for @statSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get statSpeed;

  /// No description provided for @abilitiesAndNatures.
  ///
  /// In en, this message translates to:
  /// **'Abilities and natures'**
  String get abilitiesAndNatures;

  /// No description provided for @abilities.
  ///
  /// In en, this message translates to:
  /// **'Abilities'**
  String get abilities;

  /// No description provided for @abilitiesOnlyOne.
  ///
  /// In en, this message translates to:
  /// **'Each {name} has only one of them'**
  String abilitiesOnlyOne(String name);

  /// No description provided for @mainAbility.
  ///
  /// In en, this message translates to:
  /// **'Main'**
  String get mainAbility;

  /// No description provided for @hiddenAbility.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get hiddenAbility;

  /// No description provided for @naturesTitle.
  ///
  /// In en, this message translates to:
  /// **'Natures that suit it'**
  String get naturesTitle;

  /// No description provided for @naturesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'They raise one stat and lower another'**
  String get naturesSubtitle;

  /// No description provided for @natureRaises.
  ///
  /// In en, this message translates to:
  /// **'+10% {stat}'**
  String natureRaises(String stat);

  /// No description provided for @natureLowers.
  ///
  /// In en, this message translates to:
  /// **'−10% {stat}'**
  String natureLowers(String stat);

  /// No description provided for @natureAdamant.
  ///
  /// In en, this message translates to:
  /// **'Adamant'**
  String get natureAdamant;

  /// No description provided for @natureBrave.
  ///
  /// In en, this message translates to:
  /// **'Brave'**
  String get natureBrave;

  /// No description provided for @natureJolly.
  ///
  /// In en, this message translates to:
  /// **'Jolly'**
  String get natureJolly;

  /// No description provided for @natureModest.
  ///
  /// In en, this message translates to:
  /// **'Modest'**
  String get natureModest;

  /// No description provided for @natureQuiet.
  ///
  /// In en, this message translates to:
  /// **'Quiet'**
  String get natureQuiet;

  /// No description provided for @natureTimid.
  ///
  /// In en, this message translates to:
  /// **'Timid'**
  String get natureTimid;

  /// No description provided for @natureFastPhysical.
  ///
  /// In en, this message translates to:
  /// **'For attacking with physical moves'**
  String get natureFastPhysical;

  /// No description provided for @natureFastSpecial.
  ///
  /// In en, this message translates to:
  /// **'For attacking with special moves'**
  String get natureFastSpecial;

  /// No description provided for @natureStrongPhysical.
  ///
  /// In en, this message translates to:
  /// **'More physical damage instead of speed'**
  String get natureStrongPhysical;

  /// No description provided for @natureStrongSpecial.
  ///
  /// In en, this message translates to:
  /// **'More special damage instead of speed'**
  String get natureStrongSpecial;

  /// No description provided for @natureSlowPhysical.
  ///
  /// In en, this message translates to:
  /// **'For slow teams that hit with physical moves'**
  String get natureSlowPhysical;

  /// No description provided for @natureSlowSpecial.
  ///
  /// In en, this message translates to:
  /// **'For slow teams that hit with special moves'**
  String get natureSlowSpecial;

  /// No description provided for @learnLevel.
  ///
  /// In en, this message translates to:
  /// **'Lv. {level}'**
  String learnLevel(int level);

  /// No description provided for @learnByLevel.
  ///
  /// In en, this message translates to:
  /// **'By level'**
  String get learnByLevel;

  /// No description provided for @learnMachine.
  ///
  /// In en, this message translates to:
  /// **'TM'**
  String get learnMachine;

  /// No description provided for @learnEgg.
  ///
  /// In en, this message translates to:
  /// **'Egg'**
  String get learnEgg;

  /// No description provided for @learnTutor.
  ///
  /// In en, this message translates to:
  /// **'Tutor'**
  String get learnTutor;

  /// No description provided for @learnOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get learnOther;

  /// No description provided for @levelShort.
  ///
  /// In en, this message translates to:
  /// **'LV'**
  String get levelShort;

  /// No description provided for @moveCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 move} other{{count} moves}}'**
  String moveCount(int count);

  /// No description provided for @noMoves.
  ///
  /// In en, this message translates to:
  /// **'No moves recorded for this Pokémon.'**
  String get noMoves;

  /// No description provided for @movePower.
  ///
  /// In en, this message translates to:
  /// **'Power'**
  String get movePower;

  /// No description provided for @moveAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get moveAccuracy;

  /// No description provided for @movePp.
  ///
  /// In en, this message translates to:
  /// **'PP'**
  String get movePp;

  /// No description provided for @ppValue.
  ///
  /// In en, this message translates to:
  /// **'{pp} PP'**
  String ppValue(String pp);

  /// No description provided for @damagePhysical.
  ///
  /// In en, this message translates to:
  /// **'Physical'**
  String get damagePhysical;

  /// No description provided for @damageSpecial.
  ///
  /// In en, this message translates to:
  /// **'Special'**
  String get damageSpecial;

  /// No description provided for @damageStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get damageStatus;

  /// No description provided for @moveOpenFull.
  ///
  /// In en, this message translates to:
  /// **'See full details'**
  String get moveOpenFull;

  /// No description provided for @moveTitle.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get moveTitle;

  /// No description provided for @moveLearnedBy.
  ///
  /// In en, this message translates to:
  /// **'{pokemon} · {method}'**
  String moveLearnedBy(String method, String pokemon);

  /// No description provided for @moveEffect.
  ///
  /// In en, this message translates to:
  /// **'Effect'**
  String get moveEffect;

  /// No description provided for @moveEffectiveness.
  ///
  /// In en, this message translates to:
  /// **'Effectiveness'**
  String get moveEffectiveness;

  /// No description provided for @moveEffectivenessSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Depending on the target\'s type'**
  String get moveEffectivenessSubtitle;

  /// No description provided for @moveLearnedByCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Pokémon learns it} other{{count} Pokémon learn it}}'**
  String moveLearnedByCount(int count);

  /// No description provided for @noEvolutions.
  ///
  /// In en, this message translates to:
  /// **'This Pokémon does not evolve.'**
  String get noEvolutions;

  /// No description provided for @regionalForms.
  ///
  /// In en, this message translates to:
  /// **'Regional forms'**
  String get regionalForms;

  /// No description provided for @regionalFormName.
  ///
  /// In en, this message translates to:
  /// **'{region} {name}'**
  String regionalFormName(String name, String region);

  /// No description provided for @evoBaby.
  ///
  /// In en, this message translates to:
  /// **'Baby'**
  String get evoBaby;

  /// No description provided for @evoBasic.
  ///
  /// In en, this message translates to:
  /// **'Basic'**
  String get evoBasic;

  /// No description provided for @evoStage.
  ///
  /// In en, this message translates to:
  /// **'Stage {stage}'**
  String evoStage(int stage);

  /// No description provided for @evoCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get evoCurrent;

  /// No description provided for @evoUseItem.
  ///
  /// In en, this message translates to:
  /// **'Using the item'**
  String get evoUseItem;

  /// No description provided for @evoTrade.
  ///
  /// In en, this message translates to:
  /// **'Trade'**
  String get evoTrade;

  /// No description provided for @evoTradeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'When traded'**
  String get evoTradeSubtitle;

  /// No description provided for @evoHolding.
  ///
  /// In en, this message translates to:
  /// **'Holding {item}'**
  String evoHolding(String item);

  /// No description provided for @evoFriendship.
  ///
  /// In en, this message translates to:
  /// **'High friendship'**
  String get evoFriendship;

  /// No description provided for @evoLevelUp.
  ///
  /// In en, this message translates to:
  /// **'On level up'**
  String get evoLevelUp;

  /// No description provided for @evoLevelUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Level up'**
  String get evoLevelUpTitle;

  /// No description provided for @evoKnowsMove.
  ///
  /// In en, this message translates to:
  /// **'Knowing {move}'**
  String evoKnowsMove(String move);

  /// No description provided for @evoLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String evoLevel(int level);

  /// No description provided for @evoSpecialPlace.
  ///
  /// In en, this message translates to:
  /// **'In a special place'**
  String get evoSpecialPlace;

  /// No description provided for @evoSpecial.
  ///
  /// In en, this message translates to:
  /// **'Special condition'**
  String get evoSpecial;

  /// No description provided for @evoMega.
  ///
  /// In en, this message translates to:
  /// **'Mega Evolution'**
  String get evoMega;

  /// No description provided for @movesGame.
  ///
  /// In en, this message translates to:
  /// **'Game'**
  String get movesGame;

  /// No description provided for @learnOnEvolution.
  ///
  /// In en, this message translates to:
  /// **'On evolution'**
  String get learnOnEvolution;

  /// No description provided for @learnOnEvolutionShort.
  ///
  /// In en, this message translates to:
  /// **'Evo.'**
  String get learnOnEvolutionShort;

  /// No description provided for @setMegaStone.
  ///
  /// In en, this message translates to:
  /// **'Mega Evolves in battle · one per team'**
  String get setMegaStone;

  /// No description provided for @evoMegaSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Mega Evolves in battle'**
  String get evoMegaSubtitle;

  /// No description provided for @evoMegaHolding.
  ///
  /// In en, this message translates to:
  /// **'Holding {item}'**
  String evoMegaHolding(String item);

  /// No description provided for @evoMegaKnowing.
  ///
  /// In en, this message translates to:
  /// **'Knowing {move}'**
  String evoMegaKnowing(String move);

  /// No description provided for @evoSpecialSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Check the game for details'**
  String get evoSpecialSubtitle;

  /// No description provided for @evoDay.
  ///
  /// In en, this message translates to:
  /// **'during the day'**
  String get evoDay;

  /// No description provided for @evoNight.
  ///
  /// In en, this message translates to:
  /// **'at night'**
  String get evoNight;

  /// No description provided for @whereTitle.
  ///
  /// In en, this message translates to:
  /// **'Where to find it'**
  String get whereTitle;

  /// No description provided for @whereIntro.
  ///
  /// In en, this message translates to:
  /// **'Places where it appears in the wild or as a gift, game by game.'**
  String get whereIntro;

  /// No description provided for @whereNoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Not found in the wild'**
  String get whereNoneTitle;

  /// No description provided for @whereNoneEvolves.
  ///
  /// In en, this message translates to:
  /// **'You get it by evolving {name}.'**
  String whereNoneEvolves(String name);

  /// No description provided for @whereNoneSpecial.
  ///
  /// In en, this message translates to:
  /// **'It is usually obtained in a special encounter or an event.'**
  String get whereNoneSpecial;

  /// No description provided for @whereNoneOther.
  ///
  /// In en, this message translates to:
  /// **'It may come from a gift, a trade or a newer game.'**
  String get whereNoneOther;

  /// No description provided for @whereAlsoEvolves.
  ///
  /// In en, this message translates to:
  /// **'You can also get it by evolving {name}.'**
  String whereAlsoEvolves(String name);

  /// No description provided for @whereBestLabel.
  ///
  /// In en, this message translates to:
  /// **'Best option:'**
  String get whereBestLabel;

  /// No description provided for @whereBest.
  ///
  /// In en, this message translates to:
  /// **'{place} in {game}, at {chance}%'**
  String whereBest(String place, String game, int chance);

  /// No description provided for @whereOtherGames.
  ///
  /// In en, this message translates to:
  /// **'Other games'**
  String get whereOtherGames;

  /// No description provided for @whereGift.
  ///
  /// In en, this message translates to:
  /// **'Gift'**
  String get whereGift;

  /// No description provided for @levelValue.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String levelValue(int level);

  /// No description provided for @levelRange.
  ///
  /// In en, this message translates to:
  /// **'Level {min} to {max}'**
  String levelRange(int min, int max);

  /// No description provided for @percent.
  ///
  /// In en, this message translates to:
  /// **'{value}%'**
  String percent(int value);

  /// No description provided for @listJoin.
  ///
  /// In en, this message translates to:
  /// **'{head} and {last}'**
  String listJoin(String head, String last);

  /// No description provided for @galleryTitle.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get galleryTitle;

  /// No description provided for @galleryCount.
  ///
  /// In en, this message translates to:
  /// **'{name} · {count, plural, =1{1 image} other{{count} images}}'**
  String galleryCount(String name, int count);

  /// No description provided for @galleryHomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Artwork, shinies and forms'**
  String get galleryHomeSubtitle;

  /// No description provided for @gallerySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Find a Pokémon to see its images'**
  String get gallerySearchHint;

  /// No description provided for @galleryFeatured.
  ///
  /// In en, this message translates to:
  /// **'Artwork of the day'**
  String get galleryFeatured;

  /// No description provided for @galleryImageCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 image} other{{count} images}}'**
  String galleryImageCount(int count);

  /// No description provided for @galleryNormalOrShiny.
  ///
  /// In en, this message translates to:
  /// **'Normal or shiny'**
  String get galleryNormalOrShiny;

  /// No description provided for @galleryByType.
  ///
  /// In en, this message translates to:
  /// **'By type'**
  String get galleryByType;

  /// No description provided for @galleryPickHint.
  ///
  /// In en, this message translates to:
  /// **'Pick one to see its images'**
  String get galleryPickHint;

  /// No description provided for @galleryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No artwork available.'**
  String get galleryEmpty;

  /// No description provided for @galleryOfficial.
  ///
  /// In en, this message translates to:
  /// **'Official'**
  String get galleryOfficial;

  /// No description provided for @galleryHome.
  ///
  /// In en, this message translates to:
  /// **'HOME'**
  String get galleryHome;

  /// No description provided for @galleryDreamWorld.
  ///
  /// In en, this message translates to:
  /// **'Dream World'**
  String get galleryDreamWorld;

  /// No description provided for @galleryShiny.
  ///
  /// In en, this message translates to:
  /// **'Shiny'**
  String get galleryShiny;

  /// No description provided for @galleryFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get galleryFemale;

  /// No description provided for @typeChartShort.
  ///
  /// In en, this message translates to:
  /// **'Types'**
  String get typeChartShort;

  /// No description provided for @typeChartTitle.
  ///
  /// In en, this message translates to:
  /// **'Type chart'**
  String get typeChartTitle;

  /// No description provided for @typeChartSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap a type to see its matchups'**
  String get typeChartSubtitle;

  /// No description provided for @typeChartSummary.
  ///
  /// In en, this message translates to:
  /// **'Strong against {strong} types, weak to {weak}'**
  String typeChartSummary(int strong, int weak);

  /// No description provided for @typeAttacking.
  ///
  /// In en, this message translates to:
  /// **'Attacking'**
  String get typeAttacking;

  /// No description provided for @typeAttackingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Damage dealt by a {type} move'**
  String typeAttackingSubtitle(String type);

  /// No description provided for @typeDefending.
  ///
  /// In en, this message translates to:
  /// **'Defending'**
  String get typeDefending;

  /// No description provided for @typeDefendingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Damage taken by a {type} Pokémon'**
  String typeDefendingSubtitle(String type);

  /// No description provided for @typeChartNeutral.
  ///
  /// In en, this message translates to:
  /// **'Against every other type, damage is normal.'**
  String get typeChartNeutral;

  /// No description provided for @effSuper.
  ///
  /// In en, this message translates to:
  /// **'Super effective'**
  String get effSuper;

  /// No description provided for @effNotVery.
  ///
  /// In en, this message translates to:
  /// **'Not very effective'**
  String get effNotVery;

  /// No description provided for @effNone.
  ///
  /// In en, this message translates to:
  /// **'No effect'**
  String get effNone;

  /// No description provided for @defWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get defWeak;

  /// No description provided for @defResist.
  ///
  /// In en, this message translates to:
  /// **'Resists'**
  String get defResist;

  /// No description provided for @defImmune.
  ///
  /// In en, this message translates to:
  /// **'Immune'**
  String get defImmune;

  /// No description provided for @compareTitle.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get compareTitle;

  /// No description provided for @compareSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Head to head'**
  String get compareSubtitle;

  /// No description provided for @comparePick.
  ///
  /// In en, this message translates to:
  /// **'Choose a Pokémon'**
  String get comparePick;

  /// No description provided for @comparePickHint.
  ///
  /// In en, this message translates to:
  /// **'Choose two Pokémon to compare them.'**
  String get comparePickHint;

  /// No description provided for @compareChange.
  ///
  /// In en, this message translates to:
  /// **'Change {name}'**
  String compareChange(String name);

  /// No description provided for @compareTypeAdvantage.
  ///
  /// In en, this message translates to:
  /// **'{name} has the type advantage'**
  String compareTypeAdvantage(String name);

  /// No description provided for @compareNoTypeAdvantage.
  ///
  /// In en, this message translates to:
  /// **'Neither has a type advantage'**
  String get compareNoTypeAdvantage;

  /// No description provided for @compareTypeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Best damage with moves of its own types'**
  String get compareTypeSubtitle;

  /// No description provided for @compareAttacks.
  ///
  /// In en, this message translates to:
  /// **'{attacker} attacks\n{defender}'**
  String compareAttacks(String attacker, String defender);

  /// No description provided for @compareStatsWinner.
  ///
  /// In en, this message translates to:
  /// **'{name} wins on stats'**
  String compareStatsWinner(String name);

  /// No description provided for @compareStatsWins.
  ///
  /// In en, this message translates to:
  /// **'Higher in {count} of the six'**
  String compareStatsWins(int count);

  /// No description provided for @compareStatsTie.
  ///
  /// In en, this message translates to:
  /// **'Same base stat total'**
  String get compareStatsTie;

  /// No description provided for @teamOfSix.
  ///
  /// In en, this message translates to:
  /// **'{count} of 6'**
  String teamOfSix(int count);

  /// No description provided for @teamSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{name} · {count} of 6'**
  String teamSubtitle(String name, int count);

  /// No description provided for @teamsOpenList.
  ///
  /// In en, this message translates to:
  /// **'See my teams'**
  String get teamsOpenList;

  /// No description provided for @teamEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit team'**
  String get teamEdit;

  /// No description provided for @teamAddSlot.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get teamAddSlot;

  /// No description provided for @teamMemberPoints.
  ///
  /// In en, this message translates to:
  /// **'{points} points'**
  String teamMemberPoints(int points);

  /// No description provided for @teamUniqueTypesLabel.
  ///
  /// In en, this message translates to:
  /// **'types, no repeats'**
  String get teamUniqueTypesLabel;

  /// No description provided for @teamCoverageValue.
  ///
  /// In en, this message translates to:
  /// **'{covered} of {total}'**
  String teamCoverageValue(int covered, int total);

  /// No description provided for @teamCoverageLabel.
  ///
  /// In en, this message translates to:
  /// **'types covered when attacking'**
  String get teamCoverageLabel;

  /// No description provided for @teamAverageLabel.
  ///
  /// In en, this message translates to:
  /// **'average base points'**
  String get teamAverageLabel;

  /// No description provided for @teamNavDefense.
  ///
  /// In en, this message translates to:
  /// **'Defense'**
  String get teamNavDefense;

  /// No description provided for @teamNavAttack.
  ///
  /// In en, this message translates to:
  /// **'Attack'**
  String get teamNavAttack;

  /// No description provided for @teamNavStats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get teamNavStats;

  /// No description provided for @teamNavGaps.
  ///
  /// In en, this message translates to:
  /// **'Gaps'**
  String get teamNavGaps;

  /// No description provided for @teamCriticalTitle.
  ///
  /// In en, this message translates to:
  /// **'Critical points'**
  String get teamCriticalTitle;

  /// No description provided for @teamCriticalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One attack that deals four times the damage} other{{count} attacks that deal four times the damage}}'**
  String teamCriticalSubtitle(int count);

  /// No description provided for @teamCriticalRow.
  ///
  /// In en, this message translates to:
  /// **'{name} vs {type}'**
  String teamCriticalRow(String name, String type);

  /// No description provided for @teamResistNone.
  ///
  /// In en, this message translates to:
  /// **'Nobody on the team resists this type'**
  String get teamResistNone;

  /// No description provided for @teamResistOnly.
  ///
  /// In en, this message translates to:
  /// **'Only {name} resists this type'**
  String teamResistOnly(String name);

  /// No description provided for @teamResistMany.
  ///
  /// In en, this message translates to:
  /// **'{names} resist this type'**
  String teamResistMany(String names);

  /// No description provided for @teamDefenseTitle.
  ///
  /// In en, this message translates to:
  /// **'Defense by type'**
  String get teamDefenseTitle;

  /// No description provided for @teamDefenseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Damage each member takes, from most to least dangerous for the team'**
  String get teamDefenseSubtitle;

  /// No description provided for @teamDefenseColumn.
  ///
  /// In en, this message translates to:
  /// **'Attacked with'**
  String get teamDefenseColumn;

  /// No description provided for @teamDefenseNote.
  ///
  /// In en, this message translates to:
  /// **'1 is normal damage. Abilities and items are not counted.'**
  String get teamDefenseNote;

  /// No description provided for @teamDefenseSafe.
  ///
  /// In en, this message translates to:
  /// **'No member weak · {count}'**
  String teamDefenseSafe(int count);

  /// No description provided for @teamAttackTitle.
  ///
  /// In en, this message translates to:
  /// **'Attack coverage'**
  String get teamAttackTitle;

  /// No description provided for @teamAttackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Types they hit hard with moves of their own type'**
  String get teamAttackSubtitle;

  /// No description provided for @teamAttackSummary.
  ///
  /// In en, this message translates to:
  /// **'You hit {covered} of {total} types hard'**
  String teamAttackSummary(int covered, int total);

  /// No description provided for @teamAttackAll.
  ///
  /// In en, this message translates to:
  /// **'Every type has someone who hits it hard.'**
  String get teamAttackAll;

  /// No description provided for @teamAttackGaps.
  ///
  /// In en, this message translates to:
  /// **'Nobody hits these hard:'**
  String get teamAttackGaps;

  /// No description provided for @teamAttackColumn.
  ///
  /// In en, this message translates to:
  /// **'Against'**
  String get teamAttackColumn;

  /// No description provided for @teamAttackNobody.
  ///
  /// In en, this message translates to:
  /// **'nobody'**
  String get teamAttackNobody;

  /// No description provided for @teamAttackLegend.
  ///
  /// In en, this message translates to:
  /// **'Each cell shows the type of the move that hits hard.'**
  String get teamAttackLegend;

  /// No description provided for @teamAttackSuggestion.
  ///
  /// In en, this message translates to:
  /// **'A {type} move would also cover {types}.'**
  String teamAttackSuggestion(String type, String types);

  /// No description provided for @teamCoverageSemantics.
  ///
  /// In en, this message translates to:
  /// **'{covered} of {total} types covered'**
  String teamCoverageSemantics(int covered, int total);

  /// No description provided for @teamStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Team stats'**
  String get teamStatsTitle;

  /// No description provided for @teamStatsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Base stats of your only member} other{Average of the {count} and who stands out in each}}'**
  String teamStatsSubtitle(int count);

  /// No description provided for @teamRolesTitle.
  ///
  /// In en, this message translates to:
  /// **'Attack split'**
  String get teamRolesTitle;

  /// No description provided for @teamRolesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'By their highest attacking stat'**
  String get teamRolesSubtitle;

  /// No description provided for @teamPhysical.
  ///
  /// In en, this message translates to:
  /// **'Physical · {count}'**
  String teamPhysical(int count);

  /// No description provided for @teamSpecial.
  ///
  /// In en, this message translates to:
  /// **'Special · {count}'**
  String teamSpecial(int count);

  /// No description provided for @teamSpeedTitle.
  ///
  /// In en, this message translates to:
  /// **'Speed order'**
  String get teamSpeedTitle;

  /// No description provided for @teamSpeedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Who usually moves first'**
  String get teamSpeedSubtitle;

  /// No description provided for @teamGapsTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{For the free slot} other{For the {count} free slots}}'**
  String teamGapsTitle(int count);

  /// No description provided for @teamGapsSubtitleAll.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{With {types} they would resist the type that hurts them most today} other{With {types} they would resist the {count} types that hurt them most today}}'**
  String teamGapsSubtitleAll(int count, String types);

  /// No description provided for @teamGapsSubtitleSome.
  ///
  /// In en, this message translates to:
  /// **'With {types} they would resist {covered} of the {count} types that hurt them most today'**
  String teamGapsSubtitleSome(String types, int covered, int count);

  /// No description provided for @teamGapsNone.
  ///
  /// In en, this message translates to:
  /// **'No type hurts most of the team. Any Pokémon you like will fit.'**
  String get teamGapsNone;

  /// No description provided for @teamResists.
  ///
  /// In en, this message translates to:
  /// **'Resists'**
  String get teamResists;

  /// No description provided for @teamFindPokemon.
  ///
  /// In en, this message translates to:
  /// **'Find Pokémon'**
  String get teamFindPokemon;

  /// No description provided for @teamShare.
  ///
  /// In en, this message translates to:
  /// **'Share team'**
  String get teamShare;

  /// No description provided for @teamEmptyMembers.
  ///
  /// In en, this message translates to:
  /// **'Add Pokémon to see how they work together.'**
  String get teamEmptyMembers;

  /// No description provided for @teamsEmpty.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have any teams yet. Create one and add up to six Pokémon.'**
  String get teamsEmpty;

  /// No description provided for @teamCreate.
  ///
  /// In en, this message translates to:
  /// **'Create team'**
  String get teamCreate;

  /// No description provided for @teamViewDetails.
  ///
  /// In en, this message translates to:
  /// **'See details'**
  String get teamViewDetails;

  /// No description provided for @teamRemoveMember.
  ///
  /// In en, this message translates to:
  /// **'Remove from team'**
  String get teamRemoveMember;

  /// No description provided for @teamMemberRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} left the team'**
  String teamMemberRemoved(String name);

  /// No description provided for @teamsTitle.
  ///
  /// In en, this message translates to:
  /// **'My teams'**
  String get teamsTitle;

  /// No description provided for @teamsSaved.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No saved teams} =1{1 saved team} other{{count} saved teams}}'**
  String teamsSaved(int count);

  /// No description provided for @teamMembersCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of 6 Pokémon'**
  String teamMembersCount(int count);

  /// No description provided for @teamInUse.
  ///
  /// In en, this message translates to:
  /// **'In use'**
  String get teamInUse;

  /// No description provided for @teamPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Add {name} to which team?'**
  String teamPickTitle(String name);

  /// No description provided for @teamAlreadyInShort.
  ///
  /// In en, this message translates to:
  /// **'Already in'**
  String get teamAlreadyInShort;

  /// No description provided for @teamFullShort.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get teamFullShort;

  /// No description provided for @teamEditNamed.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String teamEditNamed(String name);

  /// No description provided for @teamAverage.
  ///
  /// In en, this message translates to:
  /// **'Average {points}'**
  String teamAverage(int points);

  /// No description provided for @teamWeakSummary.
  ///
  /// In en, this message translates to:
  /// **'Weak to {type}: {count} of {total}'**
  String teamWeakSummary(String type, int count, int total);

  /// No description provided for @teamNew.
  ///
  /// In en, this message translates to:
  /// **'New team'**
  String get teamNew;

  /// No description provided for @teamNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get teamNameLabel;

  /// No description provided for @teamNameHint.
  ///
  /// In en, this message translates to:
  /// **'Give it a name'**
  String get teamNameHint;

  /// No description provided for @teamColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get teamColorLabel;

  /// No description provided for @colorGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get colorGreen;

  /// No description provided for @colorOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get colorOrange;

  /// No description provided for @colorYellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get colorYellow;

  /// No description provided for @colorBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get colorBlue;

  /// No description provided for @colorPink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get colorPink;

  /// No description provided for @colorBlack.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get colorBlack;

  /// No description provided for @teamStartWith.
  ///
  /// In en, this message translates to:
  /// **'Start with'**
  String get teamStartWith;

  /// No description provided for @teamStartEmpty.
  ///
  /// In en, this message translates to:
  /// **'Empty team'**
  String get teamStartEmpty;

  /// No description provided for @teamStartEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Pick all 6 from scratch'**
  String get teamStartEmptyHint;

  /// No description provided for @teamStartCopy.
  ///
  /// In en, this message translates to:
  /// **'A copy'**
  String get teamStartCopy;

  /// No description provided for @teamStartCopyHint.
  ///
  /// In en, this message translates to:
  /// **'Starts from {name}'**
  String teamStartCopyHint(String name);

  /// No description provided for @teamDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get teamDuplicate;

  /// No description provided for @teamDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get teamDelete;

  /// No description provided for @teamSave.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get teamSave;

  /// No description provided for @teamCopyName.
  ///
  /// In en, this message translates to:
  /// **'{name} (copy)'**
  String teamCopyName(String name);

  /// No description provided for @teamDuplicated.
  ///
  /// In en, this message translates to:
  /// **'Created {name}'**
  String teamDuplicated(String name);

  /// No description provided for @teamDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String teamDeleteConfirmTitle(String name);

  /// No description provided for @teamDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Its Pokémon stay in your Pokédex. This can\'t be undone.'**
  String get teamDeleteConfirmBody;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @teamDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Team {number}'**
  String teamDefaultName(int number);

  /// No description provided for @teamAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add to team'**
  String get teamAddTitle;

  /// No description provided for @teamSlotsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{team complete} =1{1 slot left} other{{count} slots left}}'**
  String teamSlotsLeft(int count);

  /// No description provided for @teamRecsTitle.
  ///
  /// In en, this message translates to:
  /// **'Recommended for your team'**
  String get teamRecsTitle;

  /// No description provided for @teamRecsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{types} cover your weak spots'**
  String teamRecsSubtitle(String types);

  /// No description provided for @teamAllPokemon.
  ///
  /// In en, this message translates to:
  /// **'All Pokémon'**
  String get teamAllPokemon;

  /// No description provided for @teamResults.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get teamResults;

  /// No description provided for @teamInTeam.
  ///
  /// In en, this message translates to:
  /// **'In the team'**
  String get teamInTeam;

  /// No description provided for @teamPick.
  ///
  /// In en, this message translates to:
  /// **'Pick {name}'**
  String teamPick(String name);

  /// No description provided for @teamUnpick.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String teamUnpick(String name);

  /// No description provided for @teamNoRoom.
  ///
  /// In en, this message translates to:
  /// **'No slots left for {name}'**
  String teamNoRoom(String name);

  /// No description provided for @teamFreeSlot.
  ///
  /// In en, this message translates to:
  /// **'Free slot'**
  String get teamFreeSlot;

  /// No description provided for @teamCovers.
  ///
  /// In en, this message translates to:
  /// **'You cover {covered} of {total} weak spots'**
  String teamCovers(int covered, int total);

  /// No description provided for @teamCovered.
  ///
  /// In en, this message translates to:
  /// **'{type}, covered'**
  String teamCovered(String type);

  /// No description provided for @teamNotCovered.
  ///
  /// In en, this message translates to:
  /// **'{type}, not covered'**
  String teamNotCovered(String type);

  /// No description provided for @teamPickPrompt.
  ///
  /// In en, this message translates to:
  /// **'Pick a Pokémon'**
  String get teamPickPrompt;

  /// No description provided for @teamAddNames.
  ///
  /// In en, this message translates to:
  /// **'Add {names}'**
  String teamAddNames(String names);

  /// No description provided for @teamAddedTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{names} joins the team} other{{names} join the team}}'**
  String teamAddedTitle(int count, String names);

  /// No description provided for @teamAddedSize.
  ///
  /// In en, this message translates to:
  /// **'Now {size} of 6.'**
  String teamAddedSize(int size);

  /// No description provided for @teamBackToTeam.
  ///
  /// In en, this message translates to:
  /// **'Back to My team'**
  String get teamBackToTeam;

  /// No description provided for @teamChangePick.
  ///
  /// In en, this message translates to:
  /// **'Change selection'**
  String get teamChangePick;

  /// No description provided for @teamAddedTo.
  ///
  /// In en, this message translates to:
  /// **'{name} joined {team}'**
  String teamAddedTo(String name, String team);

  /// No description provided for @teamAlreadyIn.
  ///
  /// In en, this message translates to:
  /// **'{name} is already in {team}'**
  String teamAlreadyIn(String name, String team);

  /// No description provided for @teamFull.
  ///
  /// In en, this message translates to:
  /// **'{team} is full'**
  String teamFull(String team);

  /// No description provided for @teamView.
  ///
  /// In en, this message translates to:
  /// **'See team'**
  String get teamView;

  /// No description provided for @shareSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This is how your image will look'**
  String get shareSubtitle;

  /// No description provided for @shareAverageLabel.
  ///
  /// In en, this message translates to:
  /// **'average'**
  String get shareAverageLabel;

  /// No description provided for @shareCoverageLabel.
  ///
  /// In en, this message translates to:
  /// **'types covered'**
  String get shareCoverageLabel;

  /// No description provided for @shareFormatStory.
  ///
  /// In en, this message translates to:
  /// **'Story'**
  String get shareFormatStory;

  /// No description provided for @shareFormatPost.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get shareFormatPost;

  /// No description provided for @shareFormatLabel.
  ///
  /// In en, this message translates to:
  /// **'Image format'**
  String get shareFormatLabel;

  /// No description provided for @shareEyebrow.
  ///
  /// In en, this message translates to:
  /// **'My Pokémon team'**
  String get shareEyebrow;

  /// No description provided for @shareCardColor.
  ///
  /// In en, this message translates to:
  /// **'Card color'**
  String get shareCardColor;

  /// No description provided for @shareSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get shareSave;

  /// No description provided for @shareImage.
  ///
  /// In en, this message translates to:
  /// **'Share image'**
  String get shareImage;

  /// No description provided for @shareSaved.
  ///
  /// In en, this message translates to:
  /// **'Image saved to your gallery'**
  String get shareSaved;

  /// No description provided for @shareFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the image. Try again.'**
  String get shareFailed;

  /// No description provided for @shareMessage.
  ///
  /// In en, this message translates to:
  /// **'{name}: my Pokémon team'**
  String shareMessage(String name);

  /// No description provided for @regionKanto.
  ///
  /// In en, this message translates to:
  /// **'Kanto'**
  String get regionKanto;

  /// No description provided for @regionJohto.
  ///
  /// In en, this message translates to:
  /// **'Johto'**
  String get regionJohto;

  /// No description provided for @regionHoenn.
  ///
  /// In en, this message translates to:
  /// **'Hoenn'**
  String get regionHoenn;

  /// No description provided for @regionSinnoh.
  ///
  /// In en, this message translates to:
  /// **'Sinnoh'**
  String get regionSinnoh;

  /// No description provided for @regionUnova.
  ///
  /// In en, this message translates to:
  /// **'Unova'**
  String get regionUnova;

  /// No description provided for @regionKalos.
  ///
  /// In en, this message translates to:
  /// **'Kalos'**
  String get regionKalos;

  /// No description provided for @regionAlola.
  ///
  /// In en, this message translates to:
  /// **'Alola'**
  String get regionAlola;

  /// No description provided for @regionGalar.
  ///
  /// In en, this message translates to:
  /// **'Galar'**
  String get regionGalar;

  /// No description provided for @regionPaldea.
  ///
  /// In en, this message translates to:
  /// **'Paldea'**
  String get regionPaldea;

  /// No description provided for @generationLabel.
  ///
  /// In en, this message translates to:
  /// **'Generation {number}'**
  String generationLabel(String number);

  /// No description provided for @regionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{regions} regions · {count} Pokémon'**
  String regionsSubtitle(String regions, String count);

  /// No description provided for @regionSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See the Pokémon'**
  String get regionSeeAll;

  /// No description provided for @regionInCollection.
  ///
  /// In en, this message translates to:
  /// **'See in Collection'**
  String get regionInCollection;

  /// No description provided for @regionCaughtSemantics.
  ///
  /// In en, this message translates to:
  /// **'{caught} of {total} caught'**
  String regionCaughtSemantics(int caught, int total);

  /// No description provided for @collectionTitle.
  ///
  /// In en, this message translates to:
  /// **'My collection'**
  String get collectionTitle;

  /// No description provided for @collectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your Pokédex progress'**
  String get collectionSubtitle;

  /// No description provided for @collectionCaughtOf.
  ///
  /// In en, this message translates to:
  /// **'caught of {total} · {percent}'**
  String collectionCaughtOf(String total, String percent);

  /// No description provided for @collectionSeenCount.
  ///
  /// In en, this message translates to:
  /// **'{count} seen'**
  String collectionSeenCount(String count);

  /// No description provided for @collectionByRegion.
  ///
  /// In en, this message translates to:
  /// **'By region'**
  String get collectionByRegion;

  /// No description provided for @collectionMissing.
  ///
  /// In en, this message translates to:
  /// **'{count} to go'**
  String collectionMissing(String count);

  /// No description provided for @collectionHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a Pokémon to mark it as seen or caught.'**
  String get collectionHint;

  /// No description provided for @collectionEmptyFilter.
  ///
  /// In en, this message translates to:
  /// **'No Pokémon in this list yet'**
  String get collectionEmptyFilter;

  /// No description provided for @collectionMark.
  ///
  /// In en, this message translates to:
  /// **'Mark in collection'**
  String get collectionMark;

  /// No description provided for @filterCaught.
  ///
  /// In en, this message translates to:
  /// **'Caught'**
  String get filterCaught;

  /// No description provided for @filterSeen.
  ///
  /// In en, this message translates to:
  /// **'Seen'**
  String get filterSeen;

  /// No description provided for @filterMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get filterMissing;

  /// No description provided for @statusCaught.
  ///
  /// In en, this message translates to:
  /// **'Caught'**
  String get statusCaught;

  /// No description provided for @statusSeen.
  ///
  /// In en, this message translates to:
  /// **'Seen'**
  String get statusSeen;

  /// No description provided for @statusUnseen.
  ///
  /// In en, this message translates to:
  /// **'Not seen'**
  String get statusUnseen;

  /// No description provided for @statusCaughtHint.
  ///
  /// In en, this message translates to:
  /// **'You have it'**
  String get statusCaughtHint;

  /// No description provided for @statusSeenHint.
  ///
  /// In en, this message translates to:
  /// **'You came across it'**
  String get statusSeenHint;

  /// No description provided for @statusUnseenHint.
  ///
  /// In en, this message translates to:
  /// **'Not found yet'**
  String get statusUnseenHint;

  /// No description provided for @shiniesTitle.
  ///
  /// In en, this message translates to:
  /// **'Shiny Pokémon'**
  String get shiniesTitle;

  /// No description provided for @shiniesFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{None found} =1{1 found} other{{count} found}}'**
  String shiniesFound(int count);

  /// No description provided for @shiniesHunting.
  ///
  /// In en, this message translates to:
  /// **'{count} hunting'**
  String shiniesHunting(int count);

  /// No description provided for @shinyFoundAfter.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Found on the first encounter} other{Found after {formatted} encounters}}'**
  String shinyFoundAfter(int count, String formatted);

  /// No description provided for @shinyHuntingTitle.
  ///
  /// In en, this message translates to:
  /// **'Hunting'**
  String get shinyHuntingTitle;

  /// No description provided for @shinyHuntingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add one each time it appears'**
  String get shinyHuntingSubtitle;

  /// No description provided for @shinyEncounters.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 encounter} other{{formatted} encounters}}'**
  String shinyEncounters(int count, String formatted);

  /// No description provided for @shinyChance.
  ///
  /// In en, this message translates to:
  /// **'{percent} chance it would have appeared'**
  String shinyChance(String percent);

  /// No description provided for @shinyAddOne.
  ///
  /// In en, this message translates to:
  /// **'Add an encounter with {name}'**
  String shinyAddOne(String name);

  /// No description provided for @shinyOddsTitle.
  ///
  /// In en, this message translates to:
  /// **'Odds'**
  String get shinyOddsTitle;

  /// No description provided for @shinyOddsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Normal encounter, no bonuses'**
  String get shinyOddsSubtitle;

  /// No description provided for @shinyOddsValue.
  ///
  /// In en, this message translates to:
  /// **'1 in {odds}'**
  String shinyOddsValue(String odds);

  /// No description provided for @shinyOddsCurrent.
  ///
  /// In en, this message translates to:
  /// **'Since X and Y'**
  String get shinyOddsCurrent;

  /// No description provided for @shinyOddsLegacy.
  ///
  /// In en, this message translates to:
  /// **'Earlier games'**
  String get shinyOddsLegacy;

  /// No description provided for @shinyNewHunt.
  ///
  /// In en, this message translates to:
  /// **'New hunt'**
  String get shinyNewHunt;

  /// No description provided for @shinyPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Which shiny are you after?'**
  String get shinyPickTitle;

  /// No description provided for @shinyAlreadyHunting.
  ///
  /// In en, this message translates to:
  /// **'You\'re already hunting {name}'**
  String shinyAlreadyHunting(String name);

  /// No description provided for @shinyFoundAction.
  ///
  /// In en, this message translates to:
  /// **'It appeared!'**
  String get shinyFoundAction;

  /// No description provided for @shinySubtractOne.
  ///
  /// In en, this message translates to:
  /// **'Remove one encounter'**
  String get shinySubtractOne;

  /// No description provided for @shinyDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete hunt'**
  String get shinyDelete;

  /// No description provided for @shinyDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete the hunt for {name}? Its counter will be lost.'**
  String shinyDeleteConfirm(String name);

  /// No description provided for @shinyFoundToast.
  ///
  /// In en, this message translates to:
  /// **'Congratulations! {name} is now caught in your collection'**
  String shinyFoundToast(String name);

  /// No description provided for @shinyEmpty.
  ///
  /// In en, this message translates to:
  /// **'Start a hunt and count every encounter until the shiny shows up.'**
  String get shinyEmpty;

  /// No description provided for @shinyFoundListTitle.
  ///
  /// In en, this message translates to:
  /// **'Found'**
  String get shinyFoundListTitle;

  /// No description provided for @shinyNormalForm.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get shinyNormalForm;

  /// No description provided for @quizPractice.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get quizPractice;

  /// No description provided for @quizStreak.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Streak: 1 day} other{Streak: {count} days}}'**
  String quizStreak(int count);

  /// No description provided for @quizAttempts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No attempts left} =1{1 attempt left} other{{count} attempts left}}'**
  String quizAttempts(int count);

  /// No description provided for @quizCorrect.
  ///
  /// In en, this message translates to:
  /// **'It\'s {name}!'**
  String quizCorrect(String name);

  /// No description provided for @quizWrong.
  ///
  /// In en, this message translates to:
  /// **'Not that one. Try again.'**
  String get quizWrong;

  /// No description provided for @quizFailed.
  ///
  /// In en, this message translates to:
  /// **'It was {name}'**
  String quizFailed(String name);

  /// No description provided for @quizComeBack.
  ///
  /// In en, this message translates to:
  /// **'Come back tomorrow for a new one.'**
  String get quizComeBack;

  /// No description provided for @quizPracticeAgain.
  ///
  /// In en, this message translates to:
  /// **'Practice with another'**
  String get quizPracticeAgain;

  /// No description provided for @quizSilhouette.
  ///
  /// In en, this message translates to:
  /// **'Silhouette of a Pokémon'**
  String get quizSilhouette;

  /// No description provided for @quizSolvedToday.
  ///
  /// In en, this message translates to:
  /// **'Solved today'**
  String get quizSolvedToday;

  /// No description provided for @itemsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Stones, berries and held items'**
  String get itemsSubtitle;

  /// No description provided for @itemsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search item'**
  String get itemsSearchHint;

  /// No description provided for @itemGroupEvolution.
  ///
  /// In en, this message translates to:
  /// **'Evolution'**
  String get itemGroupEvolution;

  /// No description provided for @itemGroupBerries.
  ///
  /// In en, this message translates to:
  /// **'Berries'**
  String get itemGroupBerries;

  /// No description provided for @itemGroupHeld.
  ///
  /// In en, this message translates to:
  /// **'Held items'**
  String get itemGroupHeld;

  /// No description provided for @itemSectionEvolution.
  ///
  /// In en, this message translates to:
  /// **'Evolution items'**
  String get itemSectionEvolution;

  /// No description provided for @itemFeatured.
  ///
  /// In en, this message translates to:
  /// **'Evolution item'**
  String get itemFeatured;

  /// No description provided for @itemEvolvesList.
  ///
  /// In en, this message translates to:
  /// **'{names} and more'**
  String itemEvolvesList(String names);

  /// No description provided for @itemEvolutions.
  ///
  /// In en, this message translates to:
  /// **'What it evolves'**
  String get itemEvolutions;

  /// No description provided for @itemsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No items match'**
  String get itemsEmpty;

  /// No description provided for @itemNoDescription.
  ///
  /// In en, this message translates to:
  /// **'No description yet.'**
  String get itemNoDescription;

  /// No description provided for @filterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filterTitle;

  /// No description provided for @filterOpen.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filterOpen;

  /// No description provided for @filterActive.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No filters} =1{1 active filter} other{{count} active filters}}'**
  String filterActive(int count);

  /// No description provided for @filterClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get filterClear;

  /// No description provided for @filterType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get filterType;

  /// No description provided for @filterGeneration.
  ///
  /// In en, this message translates to:
  /// **'Generation'**
  String get filterGeneration;

  /// No description provided for @filterNotCaught.
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get filterNotCaught;

  /// No description provided for @filterShowResults.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No Pokémon match} =1{See 1 Pokémon} other{See {formatted} Pokémon}}'**
  String filterShowResults(int count, String formatted);

  /// No description provided for @typeNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get typeNormal;

  /// No description provided for @typeFire.
  ///
  /// In en, this message translates to:
  /// **'Fire'**
  String get typeFire;

  /// No description provided for @typeWater.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get typeWater;

  /// No description provided for @typeGrass.
  ///
  /// In en, this message translates to:
  /// **'Grass'**
  String get typeGrass;

  /// No description provided for @typeElectric.
  ///
  /// In en, this message translates to:
  /// **'Electric'**
  String get typeElectric;

  /// No description provided for @typeIce.
  ///
  /// In en, this message translates to:
  /// **'Ice'**
  String get typeIce;

  /// No description provided for @typeFighting.
  ///
  /// In en, this message translates to:
  /// **'Fighting'**
  String get typeFighting;

  /// No description provided for @typePoison.
  ///
  /// In en, this message translates to:
  /// **'Poison'**
  String get typePoison;

  /// No description provided for @typeGround.
  ///
  /// In en, this message translates to:
  /// **'Ground'**
  String get typeGround;

  /// No description provided for @typeFlying.
  ///
  /// In en, this message translates to:
  /// **'Flying'**
  String get typeFlying;

  /// No description provided for @typePsychic.
  ///
  /// In en, this message translates to:
  /// **'Psychic'**
  String get typePsychic;

  /// No description provided for @typeBug.
  ///
  /// In en, this message translates to:
  /// **'Bug'**
  String get typeBug;

  /// No description provided for @typeRock.
  ///
  /// In en, this message translates to:
  /// **'Rock'**
  String get typeRock;

  /// No description provided for @typeGhost.
  ///
  /// In en, this message translates to:
  /// **'Ghost'**
  String get typeGhost;

  /// No description provided for @typeDragon.
  ///
  /// In en, this message translates to:
  /// **'Dragon'**
  String get typeDragon;

  /// No description provided for @typeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get typeDark;

  /// No description provided for @typeSteel.
  ///
  /// In en, this message translates to:
  /// **'Steel'**
  String get typeSteel;

  /// No description provided for @typeFairy.
  ///
  /// In en, this message translates to:
  /// **'Fairy'**
  String get typeFairy;

  /// No description provided for @battleTitle.
  ///
  /// In en, this message translates to:
  /// **'Battle'**
  String get battleTitle;

  /// No description provided for @battleCardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tune how each member fights and battle your other teams or a friend\'s.'**
  String get battleCardSubtitle;

  /// No description provided for @battleSets.
  ///
  /// In en, this message translates to:
  /// **'Battle sets'**
  String get battleSets;

  /// No description provided for @battleSetsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Moves, ability, item, nature and EVs of each member'**
  String get battleSetsSubtitle;

  /// No description provided for @battlePickOpponent.
  ///
  /// In en, this message translates to:
  /// **'Choose the rival team'**
  String get battlePickOpponent;

  /// No description provided for @battleNoOpponents.
  ///
  /// In en, this message translates to:
  /// **'Create another team with Pokémon to battle against it.'**
  String get battleNoOpponents;

  /// No description provided for @battlePreparing.
  ///
  /// In en, this message translates to:
  /// **'Getting the battle ready…'**
  String get battlePreparing;

  /// No description provided for @battleVersus.
  ///
  /// In en, this message translates to:
  /// **'{a} vs {b}'**
  String battleVersus(String a, String b);

  /// No description provided for @battleIntroLabel.
  ///
  /// In en, this message translates to:
  /// **'The battle begins: {mine} against {rival}'**
  String battleIntroLabel(String mine, String rival);

  /// No description provided for @battleStartMessage.
  ///
  /// In en, this message translates to:
  /// **'The battle begins!'**
  String get battleStartMessage;

  /// No description provided for @teamCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a team'**
  String get teamCreateTitle;

  /// No description provided for @teamCreateManual.
  ///
  /// In en, this message translates to:
  /// **'By hand'**
  String get teamCreateManual;

  /// No description provided for @teamCreateManualHint.
  ///
  /// In en, this message translates to:
  /// **'Name it and pick each Pokémon yourself'**
  String get teamCreateManualHint;

  /// No description provided for @teamCreateBring.
  ///
  /// In en, this message translates to:
  /// **'Bring a team'**
  String get teamCreateBring;

  /// No description provided for @teamCreateGenerate.
  ///
  /// In en, this message translates to:
  /// **'Let the app build it'**
  String get teamCreateGenerate;

  /// No description provided for @teamGenerateRandom.
  ///
  /// In en, this message translates to:
  /// **'Random team'**
  String get teamGenerateRandom;

  /// No description provided for @teamGenerateRandomHint.
  ///
  /// In en, this message translates to:
  /// **'Six varied Pokémon that cover each other'**
  String get teamGenerateRandomHint;

  /// No description provided for @teamGenerateAround.
  ///
  /// In en, this message translates to:
  /// **'Around a Pokémon'**
  String get teamGenerateAround;

  /// No description provided for @teamGenerateAroundHint.
  ///
  /// In en, this message translates to:
  /// **'Pick one and the app covers its weak spots'**
  String get teamGenerateAroundHint;

  /// No description provided for @teamGenerateType.
  ///
  /// In en, this message translates to:
  /// **'By type'**
  String get teamGenerateType;

  /// No description provided for @teamGenerateTypeHint.
  ///
  /// In en, this message translates to:
  /// **'A themed team of a single type'**
  String get teamGenerateTypeHint;

  /// No description provided for @teamGenerateAroundPick.
  ///
  /// In en, this message translates to:
  /// **'Build around…'**
  String get teamGenerateAroundPick;

  /// No description provided for @teamGenerateTypePick.
  ///
  /// In en, this message translates to:
  /// **'Pick a type'**
  String get teamGenerateTypePick;

  /// No description provided for @teamGenerateRandomName.
  ///
  /// In en, this message translates to:
  /// **'Surprise team'**
  String get teamGenerateRandomName;

  /// No description provided for @teamGenerateAroundName.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s team'**
  String teamGenerateAroundName(String name);

  /// No description provided for @teamGenerateTypeName.
  ///
  /// In en, this message translates to:
  /// **'{type} team'**
  String teamGenerateTypeName(String type);

  /// No description provided for @teamGenerateSetsNote.
  ///
  /// In en, this message translates to:
  /// **'Each one gets a suggested battle set; you can change it later.'**
  String get teamGenerateSetsNote;

  /// No description provided for @teamGenerateAgain.
  ///
  /// In en, this message translates to:
  /// **'Another mix'**
  String get teamGenerateAgain;

  /// No description provided for @teamGenerateCreate.
  ///
  /// In en, this message translates to:
  /// **'Create team'**
  String get teamGenerateCreate;

  /// No description provided for @teamGenerateCreated.
  ///
  /// In en, this message translates to:
  /// **'{name} created'**
  String teamGenerateCreated(String name);

  /// No description provided for @teamGenerateFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t build a team. Check your connection and try again.'**
  String get teamGenerateFailed;

  /// No description provided for @battleResultVictory.
  ///
  /// In en, this message translates to:
  /// **'VICTORY!'**
  String get battleResultVictory;

  /// No description provided for @battleResultDefeat.
  ///
  /// In en, this message translates to:
  /// **'DEFEAT'**
  String get battleResultDefeat;

  /// No description provided for @battleResultWins.
  ///
  /// In en, this message translates to:
  /// **'{team} wins'**
  String battleResultWins(String team);

  /// No description provided for @battleResultStanding.
  ///
  /// In en, this message translates to:
  /// **'{up} of {total} still standing'**
  String battleResultStanding(int up, int total);

  /// No description provided for @battleResultTurns.
  ///
  /// In en, this message translates to:
  /// **'{turns, plural, =1{1 turn} other{{turns} turns}}'**
  String battleResultTurns(int turns);

  /// No description provided for @battleResultMvp.
  ///
  /// In en, this message translates to:
  /// **'Pokémon of the battle'**
  String get battleResultMvp;

  /// No description provided for @battleResultKnockedOut.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No knockouts} =1{Knocked out 1 rival} other{Knocked out {count} rivals}}'**
  String battleResultKnockedOut(int count);

  /// No description provided for @battleResultSummaryWon.
  ///
  /// In en, this message translates to:
  /// **'Victory. {team} wins in {turns} turns. Pokémon of the battle: {mvp}.'**
  String battleResultSummaryWon(String team, int turns, String mvp);

  /// No description provided for @battleResultSummaryLost.
  ///
  /// In en, this message translates to:
  /// **'Defeat. {team} wins in {turns} turns. Pokémon of the battle: {mvp}.'**
  String battleResultSummaryLost(String team, int turns, String mvp);

  /// No description provided for @battleMegaTag.
  ///
  /// In en, this message translates to:
  /// **'MEGA'**
  String get battleMegaTag;

  /// No description provided for @battleIntroLevel.
  ///
  /// In en, this message translates to:
  /// **'Lv.'**
  String get battleIntroLevel;

  /// No description provided for @battleLogShort.
  ///
  /// In en, this message translates to:
  /// **'Log'**
  String get battleLogShort;

  /// No description provided for @battleExportLog.
  ///
  /// In en, this message translates to:
  /// **'Export log'**
  String get battleExportLog;

  /// No description provided for @battleExportHeading.
  ///
  /// In en, this message translates to:
  /// **'Battle log'**
  String get battleExportHeading;

  /// No description provided for @battleExportDate.
  ///
  /// In en, this message translates to:
  /// **'Date: {date}'**
  String battleExportDate(String date);

  /// No description provided for @battleExportResult.
  ///
  /// In en, this message translates to:
  /// **'{turns, plural, =1{{team} won in 1 turn} other{{team} won in {turns} turns}}'**
  String battleExportResult(String team, int turns);

  /// No description provided for @battleExportDraw.
  ///
  /// In en, this message translates to:
  /// **'{turns, plural, =1{Draw after 1 turn} other{Draw after {turns} turns}}'**
  String battleExportDraw(int turns);

  /// No description provided for @battleExportTeams.
  ///
  /// In en, this message translates to:
  /// **'Teams'**
  String get battleExportTeams;

  /// No description provided for @battleExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t export the log. Try again.'**
  String get battleExportFailed;

  /// No description provided for @teamLeadBadge.
  ///
  /// In en, this message translates to:
  /// **'Leads'**
  String get teamLeadBadge;

  /// No description provided for @teamMakeLead.
  ///
  /// In en, this message translates to:
  /// **'Send out first'**
  String get teamMakeLead;

  /// No description provided for @teamLeadSet.
  ///
  /// In en, this message translates to:
  /// **'{name} now leads your battles'**
  String teamLeadSet(String name);

  /// No description provided for @teamReorderHint.
  ///
  /// In en, this message translates to:
  /// **'Touch and hold a Pokémon to change the order. The first one starts the battle.'**
  String get teamReorderHint;

  /// No description provided for @battleWinner.
  ///
  /// In en, this message translates to:
  /// **'{team} wins'**
  String battleWinner(String team);

  /// No description provided for @battleDrawResult.
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get battleDrawResult;

  /// No description provided for @battleTurns.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 turn} other{{count} turns}}'**
  String battleTurns(int count);

  /// No description provided for @battleRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Pokémon left} other{{count} Pokémon left}}'**
  String battleRemaining(int count);

  /// No description provided for @battleAgain.
  ///
  /// In en, this message translates to:
  /// **'Another battle'**
  String get battleAgain;

  /// No description provided for @battleLogTitle.
  ///
  /// In en, this message translates to:
  /// **'What happened'**
  String get battleLogTitle;

  /// No description provided for @battleFailed.
  ///
  /// In en, this message translates to:
  /// **'The battle couldn\'t be simulated. Try again.'**
  String get battleFailed;

  /// No description provided for @battleLogTurn.
  ///
  /// In en, this message translates to:
  /// **'Turn {turn}'**
  String battleLogTurn(int turn);

  /// No description provided for @battleLogSwitch.
  ///
  /// In en, this message translates to:
  /// **'{team} sends out {pokemon}'**
  String battleLogSwitch(String team, String pokemon);

  /// No description provided for @battleLogMove.
  ///
  /// In en, this message translates to:
  /// **'{pokemon} used {move}'**
  String battleLogMove(String pokemon, String move);

  /// No description provided for @battleLogDamage.
  ///
  /// In en, this message translates to:
  /// **'{pokemon} lost {percent} of its HP'**
  String battleLogDamage(String pokemon, String percent);

  /// No description provided for @battleLogHeal.
  ///
  /// In en, this message translates to:
  /// **'{pokemon} recovered {percent} of its HP'**
  String battleLogHeal(String pokemon, String percent);

  /// No description provided for @battleLogSuper.
  ///
  /// In en, this message translates to:
  /// **'It\'s super effective!'**
  String get battleLogSuper;

  /// No description provided for @battleLogResisted.
  ///
  /// In en, this message translates to:
  /// **'It\'s not very effective…'**
  String get battleLogResisted;

  /// No description provided for @battleLogImmune.
  ///
  /// In en, this message translates to:
  /// **'It doesn\'t affect {pokemon}…'**
  String battleLogImmune(String pokemon);

  /// No description provided for @battleLogCrit.
  ///
  /// In en, this message translates to:
  /// **'A critical hit!'**
  String get battleLogCrit;

  /// No description provided for @battleLogMiss.
  ///
  /// In en, this message translates to:
  /// **'{pokemon} avoided the attack!'**
  String battleLogMiss(String pokemon);

  /// No description provided for @battleLogFaint.
  ///
  /// In en, this message translates to:
  /// **'{pokemon} fainted!'**
  String battleLogFaint(String pokemon);

  /// No description provided for @battleLogBurn.
  ///
  /// In en, this message translates to:
  /// **'{pokemon} was burned!'**
  String battleLogBurn(String pokemon);

  /// No description provided for @battleLogParalysis.
  ///
  /// In en, this message translates to:
  /// **'{pokemon} is paralyzed!'**
  String battleLogParalysis(String pokemon);

  /// No description provided for @battleLogSleep.
  ///
  /// In en, this message translates to:
  /// **'{pokemon} fell asleep!'**
  String battleLogSleep(String pokemon);

  /// No description provided for @battleLogFreeze.
  ///
  /// In en, this message translates to:
  /// **'{pokemon} was frozen solid!'**
  String battleLogFreeze(String pokemon);

  /// No description provided for @battleLogPoison.
  ///
  /// In en, this message translates to:
  /// **'{pokemon} was poisoned!'**
  String battleLogPoison(String pokemon);

  /// No description provided for @battleLogToxic.
  ///
  /// In en, this message translates to:
  /// **'{pokemon} was badly poisoned!'**
  String battleLogToxic(String pokemon);

  /// No description provided for @battleLogStatUp.
  ///
  /// In en, this message translates to:
  /// **'{pokemon}\'s {stat} rose!'**
  String battleLogStatUp(String pokemon, String stat);

  /// No description provided for @battleLogStatDown.
  ///
  /// In en, this message translates to:
  /// **'{pokemon}\'s {stat} fell!'**
  String battleLogStatDown(String pokemon, String stat);

  /// No description provided for @battleLogWin.
  ///
  /// In en, this message translates to:
  /// **'{team} wins the battle!'**
  String battleLogWin(String team);

  /// No description provided for @battleLogDraw.
  ///
  /// In en, this message translates to:
  /// **'The battle ended in a draw.'**
  String get battleLogDraw;

  /// No description provided for @battleStatAccuracy.
  ///
  /// In en, this message translates to:
  /// **'accuracy'**
  String get battleStatAccuracy;

  /// No description provided for @battleStatEvasion.
  ///
  /// In en, this message translates to:
  /// **'evasion'**
  String get battleStatEvasion;

  /// No description provided for @battleTest.
  ///
  /// In en, this message translates to:
  /// **'Battle'**
  String get battleTest;

  /// No description provided for @battleQrTitle.
  ///
  /// In en, this message translates to:
  /// **'Battle a friend'**
  String get battleQrTitle;

  /// No description provided for @battleQrSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Swap QR codes and both phones will see the same battle.'**
  String get battleQrSubtitle;

  /// No description provided for @battleQrShow.
  ///
  /// In en, this message translates to:
  /// **'Your team\'s code'**
  String get battleQrShow;

  /// No description provided for @battleQrHint.
  ///
  /// In en, this message translates to:
  /// **'Scan each other\'s card. Far apart? Send your team and paste the code your rival sends back.'**
  String get battleQrHint;

  /// No description provided for @battleHomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Take on a friend with a QR code or pit your own teams against each other.'**
  String get battleHomeSubtitle;

  /// No description provided for @battleYourTeam.
  ///
  /// In en, this message translates to:
  /// **'Your team'**
  String get battleYourTeam;

  /// No description provided for @battleChangeTeam.
  ///
  /// In en, this message translates to:
  /// **'Change team'**
  String get battleChangeTeam;

  /// No description provided for @battleNeedTeam.
  ///
  /// In en, this message translates to:
  /// **'Build a team with at least one Pokémon to battle.'**
  String get battleNeedTeam;

  /// No description provided for @battleGoToTeams.
  ///
  /// In en, this message translates to:
  /// **'Go to Teams'**
  String get battleGoToTeams;

  /// No description provided for @battleEditSets.
  ///
  /// In en, this message translates to:
  /// **'Edit sets'**
  String get battleEditSets;

  /// No description provided for @battleHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get battleHistory;

  /// No description provided for @battleHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your battles will show up here, ready to watch again.'**
  String get battleHistoryEmpty;

  /// No description provided for @battleHistoryVs.
  ///
  /// In en, this message translates to:
  /// **'vs {rival}'**
  String battleHistoryVs(String rival);

  /// No description provided for @battleReplay.
  ///
  /// In en, this message translates to:
  /// **'Watch again'**
  String get battleReplay;

  /// No description provided for @battleClearHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get battleClearHistory;

  /// No description provided for @battleClearHistoryConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete every battle in the history? Your teams and rivals stay.'**
  String get battleClearHistoryConfirm;

  /// No description provided for @battleClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get battleClear;

  /// No description provided for @battleWins.
  ///
  /// In en, this message translates to:
  /// **'Wins'**
  String get battleWins;

  /// No description provided for @battleLosses.
  ///
  /// In en, this message translates to:
  /// **'Losses'**
  String get battleLosses;

  /// No description provided for @battleDraws.
  ///
  /// In en, this message translates to:
  /// **'Draws'**
  String get battleDraws;

  /// No description provided for @battleWin.
  ///
  /// In en, this message translates to:
  /// **'Win'**
  String get battleWin;

  /// No description provided for @teamImport.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get teamImport;

  /// No description provided for @teamExport.
  ///
  /// In en, this message translates to:
  /// **'Export team'**
  String get teamExport;

  /// No description provided for @teamExportAll.
  ///
  /// In en, this message translates to:
  /// **'Export all teams'**
  String get teamExportAll;

  /// No description provided for @teamImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import teams'**
  String get teamImportTitle;

  /// No description provided for @teamImportPaste.
  ///
  /// In en, this message translates to:
  /// **'Paste a code or text'**
  String get teamImportPaste;

  /// No description provided for @teamImportPasteHint.
  ///
  /// In en, this message translates to:
  /// **'A DexLab code, a DexLab file or a Showdown team'**
  String get teamImportPasteHint;

  /// No description provided for @teamImportScan.
  ///
  /// In en, this message translates to:
  /// **'Scan a QR code'**
  String get teamImportScan;

  /// No description provided for @teamImportScanHint.
  ///
  /// In en, this message translates to:
  /// **'From the camera or a picture'**
  String get teamImportScanHint;

  /// No description provided for @teamImportFile.
  ///
  /// In en, this message translates to:
  /// **'Open a file'**
  String get teamImportFile;

  /// No description provided for @teamImportFileHint.
  ///
  /// In en, this message translates to:
  /// **'A DexLab file (.json) or Showdown text (.txt)'**
  String get teamImportFileHint;

  /// No description provided for @teamExportCode.
  ///
  /// In en, this message translates to:
  /// **'Short code'**
  String get teamExportCode;

  /// No description provided for @teamExportCodeHint.
  ///
  /// In en, this message translates to:
  /// **'To send by chat; imports with Paste'**
  String get teamExportCodeHint;

  /// No description provided for @teamExportFile.
  ///
  /// In en, this message translates to:
  /// **'DexLab file'**
  String get teamExportFile;

  /// No description provided for @teamExportFileHint.
  ///
  /// In en, this message translates to:
  /// **'Everything exact, sets included, for a backup or another phone'**
  String get teamExportFileHint;

  /// No description provided for @teamExportShowdownCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy Showdown text'**
  String get teamExportShowdownCopy;

  /// No description provided for @teamExportShowdownShare.
  ///
  /// In en, this message translates to:
  /// **'Share Showdown text'**
  String get teamExportShowdownShare;

  /// No description provided for @teamExportShowdownHint.
  ///
  /// In en, this message translates to:
  /// **'For Pokémon Showdown and other team tools'**
  String get teamExportShowdownHint;

  /// No description provided for @teamExportCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get teamExportCopied;

  /// No description provided for @teamExportEmpty.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have any teams with Pokémon to export yet.'**
  String get teamExportEmpty;

  /// No description provided for @teamExportMessage.
  ///
  /// In en, this message translates to:
  /// **'My team “{team}” for DexLab. To save it: Teams, Import, Paste a code or text.\n\n{code}'**
  String teamExportMessage(String team, String code);

  /// No description provided for @teamImported.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 team imported} other{{count} teams imported}}'**
  String teamImported(int count);

  /// No description provided for @teamImportNothing.
  ///
  /// In en, this message translates to:
  /// **'There are no teams in that. Copy the whole code, file or Showdown team and try again.'**
  String get teamImportNothing;

  /// No description provided for @teamImportFailed.
  ///
  /// In en, this message translates to:
  /// **'That file can\'t be read. It may be from a newer version of the app.'**
  String get teamImportFailed;

  /// No description provided for @teamImportedName.
  ///
  /// In en, this message translates to:
  /// **'Imported team'**
  String get teamImportedName;

  /// No description provided for @battleShareTeam.
  ///
  /// In en, this message translates to:
  /// **'Send team'**
  String get battleShareTeam;

  /// No description provided for @battlePasteCode.
  ///
  /// In en, this message translates to:
  /// **'Paste code'**
  String get battlePasteCode;

  /// No description provided for @battlePasteInvalid.
  ///
  /// In en, this message translates to:
  /// **'There\'s no team code in what you copied. Copy your rival\'s whole message and try again.'**
  String get battlePasteInvalid;

  /// No description provided for @battleShareMessage.
  ///
  /// In en, this message translates to:
  /// **'Battle my team “{team}” in DexLab: open Battle, choose Battle a friend, then scan this picture or copy this message and tap Paste code.\n\n{code}'**
  String battleShareMessage(String team, String code);

  /// No description provided for @battlePickImage.
  ///
  /// In en, this message translates to:
  /// **'Choose a picture'**
  String get battlePickImage;

  /// No description provided for @battleImageNoCode.
  ///
  /// In en, this message translates to:
  /// **'That picture has no team code. Choose the card your rival sent.'**
  String get battleImageNoCode;

  /// No description provided for @battleScanRival.
  ///
  /// In en, this message translates to:
  /// **'Scan your rival\'s code'**
  String get battleScanRival;

  /// No description provided for @battleScanHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at your rival\'s team code'**
  String get battleScanHint;

  /// No description provided for @battleScanInvalid.
  ///
  /// In en, this message translates to:
  /// **'This code isn\'t a DexLab team.'**
  String get battleScanInvalid;

  /// No description provided for @battleCameraDenied.
  ///
  /// In en, this message translates to:
  /// **'Allow camera access to scan your rival\'s code.'**
  String get battleCameraDenied;

  /// No description provided for @battleSavedRivals.
  ///
  /// In en, this message translates to:
  /// **'Saved rivals'**
  String get battleSavedRivals;

  /// No description provided for @battleMyTeams.
  ///
  /// In en, this message translates to:
  /// **'Your teams'**
  String get battleMyTeams;

  /// No description provided for @battleRivalScanned.
  ///
  /// In en, this message translates to:
  /// **'Scanned on {date}'**
  String battleRivalScanned(String date);

  /// No description provided for @battleDeleteRival.
  ///
  /// In en, this message translates to:
  /// **'Delete rival'**
  String get battleDeleteRival;

  /// No description provided for @battleDeleteRivalConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete {team} from your rivals?'**
  String battleDeleteRivalConfirm(String team);

  /// No description provided for @battleDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get battleDelete;

  /// No description provided for @battlePause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get battlePause;

  /// No description provided for @battleResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get battleResume;

  /// No description provided for @battleSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip to result'**
  String get battleSkip;

  /// No description provided for @battleSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get battleSpeed;

  /// No description provided for @battlePreviousTurn.
  ///
  /// In en, this message translates to:
  /// **'Previous turn'**
  String get battlePreviousTurn;

  /// No description provided for @battleNextTurn.
  ///
  /// In en, this message translates to:
  /// **'Next turn'**
  String get battleNextTurn;

  /// No description provided for @battleSoundOn.
  ///
  /// In en, this message translates to:
  /// **'Sound on'**
  String get battleSoundOn;

  /// No description provided for @battleSoundOff.
  ///
  /// In en, this message translates to:
  /// **'Sound off'**
  String get battleSoundOff;

  /// No description provided for @battleFullLog.
  ///
  /// In en, this message translates to:
  /// **'Full log'**
  String get battleFullLog;

  /// No description provided for @battleChangeRival.
  ///
  /// In en, this message translates to:
  /// **'Change rival'**
  String get battleChangeRival;

  /// No description provided for @battleMegaBanner.
  ///
  /// In en, this message translates to:
  /// **'Mega Evolution!'**
  String get battleMegaBanner;

  /// No description provided for @battleLogMega.
  ///
  /// In en, this message translates to:
  /// **'{pokemon} Mega Evolved!'**
  String battleLogMega(String pokemon);

  /// No description provided for @battleLogCant.
  ///
  /// In en, this message translates to:
  /// **'{pokemon} can\'t move!'**
  String battleLogCant(String pokemon);

  /// No description provided for @battleLogCantSleep.
  ///
  /// In en, this message translates to:
  /// **'{pokemon} is fast asleep.'**
  String battleLogCantSleep(String pokemon);

  /// No description provided for @battleLogCantFreeze.
  ///
  /// In en, this message translates to:
  /// **'{pokemon} is frozen solid!'**
  String battleLogCantFreeze(String pokemon);

  /// No description provided for @battleLogCantParalysis.
  ///
  /// In en, this message translates to:
  /// **'{pokemon} is paralyzed! It can\'t move!'**
  String battleLogCantParalysis(String pokemon);

  /// No description provided for @battleLogFlinch.
  ///
  /// In en, this message translates to:
  /// **'{pokemon} flinched!'**
  String battleLogFlinch(String pokemon);

  /// No description provided for @battleLogRecharge.
  ///
  /// In en, this message translates to:
  /// **'{pokemon} must recharge!'**
  String battleLogRecharge(String pokemon);

  /// No description provided for @battleLogRain.
  ///
  /// In en, this message translates to:
  /// **'It started to rain!'**
  String get battleLogRain;

  /// No description provided for @battleLogSun.
  ///
  /// In en, this message translates to:
  /// **'The sunlight turned harsh!'**
  String get battleLogSun;

  /// No description provided for @battleLogSand.
  ///
  /// In en, this message translates to:
  /// **'A sandstorm kicked up!'**
  String get battleLogSand;

  /// No description provided for @battleLogSnow.
  ///
  /// In en, this message translates to:
  /// **'It started to snow!'**
  String get battleLogSnow;

  /// No description provided for @battleLogWeatherEnd.
  ///
  /// In en, this message translates to:
  /// **'The weather cleared up.'**
  String get battleLogWeatherEnd;

  /// No description provided for @battleLogDamageFrom.
  ///
  /// In en, this message translates to:
  /// **'{pokemon} lost {percent} of its HP from {cause}'**
  String battleLogDamageFrom(String pokemon, String percent, String cause);

  /// No description provided for @battleLogHealFrom.
  ///
  /// In en, this message translates to:
  /// **'{pokemon} recovered {percent} of its HP with {cause}'**
  String battleLogHealFrom(String pokemon, String percent, String cause);

  /// No description provided for @battleCauseRecoil.
  ///
  /// In en, this message translates to:
  /// **'recoil'**
  String get battleCauseRecoil;

  /// No description provided for @battleCausePoison.
  ///
  /// In en, this message translates to:
  /// **'poison'**
  String get battleCausePoison;

  /// No description provided for @battleCauseBurn.
  ///
  /// In en, this message translates to:
  /// **'its burn'**
  String get battleCauseBurn;

  /// No description provided for @battleCauseConfusion.
  ///
  /// In en, this message translates to:
  /// **'confusion'**
  String get battleCauseConfusion;

  /// No description provided for @battleCauseDrain.
  ///
  /// In en, this message translates to:
  /// **'the drained energy'**
  String get battleCauseDrain;

  /// No description provided for @battleLogDrowsy.
  ///
  /// In en, this message translates to:
  /// **'{pokemon} grew drowsy!'**
  String battleLogDrowsy(String pokemon);

  /// No description provided for @battleLogCursed.
  ///
  /// In en, this message translates to:
  /// **'A curse fell on {pokemon}!'**
  String battleLogCursed(String pokemon);

  /// No description provided for @battleLogConfused.
  ///
  /// In en, this message translates to:
  /// **'{pokemon} is confused!'**
  String battleLogConfused(String pokemon);

  /// No description provided for @battleLogConfusionEnd.
  ///
  /// In en, this message translates to:
  /// **'{pokemon} snapped out of its confusion!'**
  String battleLogConfusionEnd(String pokemon);

  /// No description provided for @battleLogSubstitute.
  ///
  /// In en, this message translates to:
  /// **'{pokemon} put up a substitute!'**
  String battleLogSubstitute(String pokemon);

  /// No description provided for @battleLogSubstituteEnd.
  ///
  /// In en, this message translates to:
  /// **'{pokemon}\'s substitute faded!'**
  String battleLogSubstituteEnd(String pokemon);

  /// No description provided for @battleLogSubstituteHit.
  ///
  /// In en, this message translates to:
  /// **'The substitute took the hit for {pokemon}!'**
  String battleLogSubstituteHit(String pokemon);

  /// No description provided for @battleLogTaunt.
  ///
  /// In en, this message translates to:
  /// **'{pokemon} fell for the taunt!'**
  String battleLogTaunt(String pokemon);

  /// No description provided for @battleLogTauntEnd.
  ///
  /// In en, this message translates to:
  /// **'{pokemon} shook off the taunt!'**
  String battleLogTauntEnd(String pokemon);

  /// No description provided for @battleLogEncore.
  ///
  /// In en, this message translates to:
  /// **'{pokemon} has to repeat its move!'**
  String battleLogEncore(String pokemon);

  /// No description provided for @battleLogEncoreEnd.
  ///
  /// In en, this message translates to:
  /// **'{pokemon} can choose its moves again!'**
  String battleLogEncoreEnd(String pokemon);

  /// No description provided for @battleLogSeeded.
  ///
  /// In en, this message translates to:
  /// **'Leech Seed latched onto {pokemon}!'**
  String battleLogSeeded(String pokemon);

  /// No description provided for @battleLogSeedEnd.
  ///
  /// In en, this message translates to:
  /// **'{pokemon} was freed from Leech Seed!'**
  String battleLogSeedEnd(String pokemon);

  /// No description provided for @battleLogSideStart.
  ///
  /// In en, this message translates to:
  /// **'{condition} now affects {team}\'s side!'**
  String battleLogSideStart(String condition, String team);

  /// No description provided for @battleLogSideEnd.
  ///
  /// In en, this message translates to:
  /// **'{condition} is gone from {team}\'s side!'**
  String battleLogSideEnd(String condition, String team);

  /// No description provided for @battleLogFieldStart.
  ///
  /// In en, this message translates to:
  /// **'{condition} took effect!'**
  String battleLogFieldStart(String condition);

  /// No description provided for @battleLogFieldEnd.
  ///
  /// In en, this message translates to:
  /// **'{condition} wore off!'**
  String battleLogFieldEnd(String condition);

  /// No description provided for @battleLogCharge.
  ///
  /// In en, this message translates to:
  /// **'{pokemon} is getting ready to use {move}!'**
  String battleLogCharge(String pokemon, String move);

  /// No description provided for @battleLogItemUsed.
  ///
  /// In en, this message translates to:
  /// **'{pokemon} used its {item}!'**
  String battleLogItemUsed(String pokemon, String item);

  /// No description provided for @battleLogItemEaten.
  ///
  /// In en, this message translates to:
  /// **'{pokemon} ate its {item}!'**
  String battleLogItemEaten(String pokemon, String item);

  /// No description provided for @battleLogItemLost.
  ///
  /// In en, this message translates to:
  /// **'{pokemon} lost its {item}!'**
  String battleLogItemLost(String pokemon, String item);

  /// No description provided for @battleLogItemObtained.
  ///
  /// In en, this message translates to:
  /// **'{pokemon} obtained {item}!'**
  String battleLogItemObtained(String pokemon, String item);

  /// No description provided for @battleLogAbility.
  ///
  /// In en, this message translates to:
  /// **'{pokemon}\'s {ability}!'**
  String battleLogAbility(String pokemon, String ability);

  /// No description provided for @battleLogProtect.
  ///
  /// In en, this message translates to:
  /// **'{pokemon} protected itself!'**
  String battleLogProtect(String pokemon);

  /// No description provided for @battleLogProtected.
  ///
  /// In en, this message translates to:
  /// **'{pokemon} protected itself from the attack!'**
  String battleLogProtected(String pokemon);

  /// No description provided for @battleLogFail.
  ///
  /// In en, this message translates to:
  /// **'But it failed!'**
  String get battleLogFail;

  /// No description provided for @battleLogHitCount.
  ///
  /// In en, this message translates to:
  /// **'It hit {count} times!'**
  String battleLogHitCount(int count);

  /// No description provided for @battleLogClearBoosts.
  ///
  /// In en, this message translates to:
  /// **'All stat changes were eliminated!'**
  String get battleLogClearBoosts;

  /// No description provided for @battleStatusBrn.
  ///
  /// In en, this message translates to:
  /// **'BRN'**
  String get battleStatusBrn;

  /// No description provided for @battleStatusPar.
  ///
  /// In en, this message translates to:
  /// **'PAR'**
  String get battleStatusPar;

  /// No description provided for @battleStatusPsn.
  ///
  /// In en, this message translates to:
  /// **'PSN'**
  String get battleStatusPsn;

  /// No description provided for @battleStatusSlp.
  ///
  /// In en, this message translates to:
  /// **'SLP'**
  String get battleStatusSlp;

  /// No description provided for @battleStatusFrz.
  ///
  /// In en, this message translates to:
  /// **'FRZ'**
  String get battleStatusFrz;

  /// No description provided for @battleHp.
  ///
  /// In en, this message translates to:
  /// **'HP'**
  String get battleHp;

  /// No description provided for @battleVictory.
  ///
  /// In en, this message translates to:
  /// **'Victory!'**
  String get battleVictory;

  /// No description provided for @battleDefeat.
  ///
  /// In en, this message translates to:
  /// **'Defeat'**
  String get battleDefeat;

  /// No description provided for @setEditorTitle.
  ///
  /// In en, this message translates to:
  /// **'How {pokemon} fights'**
  String setEditorTitle(String pokemon);

  /// No description provided for @setSuggested.
  ///
  /// In en, this message translates to:
  /// **'Suggested set'**
  String get setSuggested;

  /// No description provided for @setEdited.
  ///
  /// In en, this message translates to:
  /// **'Edited set'**
  String get setEdited;

  /// No description provided for @setMoves.
  ///
  /// In en, this message translates to:
  /// **'Moves'**
  String get setMoves;

  /// No description provided for @setAbility.
  ///
  /// In en, this message translates to:
  /// **'Ability'**
  String get setAbility;

  /// No description provided for @setItem.
  ///
  /// In en, this message translates to:
  /// **'Held item'**
  String get setItem;

  /// No description provided for @setNature.
  ///
  /// In en, this message translates to:
  /// **'Nature'**
  String get setNature;

  /// No description provided for @setEvs.
  ///
  /// In en, this message translates to:
  /// **'Effort values (EVs)'**
  String get setEvs;

  /// No description provided for @setEvsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} of 510 left'**
  String setEvsLeft(int count);

  /// No description provided for @setSave.
  ///
  /// In en, this message translates to:
  /// **'Save set'**
  String get setSave;

  /// No description provided for @setReset.
  ///
  /// In en, this message translates to:
  /// **'Use the suggestion'**
  String get setReset;

  /// No description provided for @setSaved.
  ///
  /// In en, this message translates to:
  /// **'Set saved'**
  String get setSaved;

  /// No description provided for @setNoItem.
  ///
  /// In en, this message translates to:
  /// **'No item'**
  String get setNoItem;

  /// No description provided for @setPickMove.
  ///
  /// In en, this message translates to:
  /// **'Choose a move'**
  String get setPickMove;

  /// No description provided for @setSearchMoves.
  ///
  /// In en, this message translates to:
  /// **'Search a move'**
  String get setSearchMoves;

  /// No description provided for @setHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden ability'**
  String get setHidden;

  /// No description provided for @setMegaAbility.
  ///
  /// In en, this message translates to:
  /// **'When it Mega Evolves:'**
  String get setMegaAbility;

  /// No description provided for @setNeutralNature.
  ///
  /// In en, this message translates to:
  /// **'No stat changes'**
  String get setNeutralNature;

  /// No description provided for @setMoveRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one move'**
  String get setMoveRequired;

  /// No description provided for @setRemoveMove.
  ///
  /// In en, this message translates to:
  /// **'Remove move'**
  String get setRemoveMove;

  /// No description provided for @natureHardy.
  ///
  /// In en, this message translates to:
  /// **'Hardy'**
  String get natureHardy;

  /// No description provided for @natureLonely.
  ///
  /// In en, this message translates to:
  /// **'Lonely'**
  String get natureLonely;

  /// No description provided for @natureNaughty.
  ///
  /// In en, this message translates to:
  /// **'Naughty'**
  String get natureNaughty;

  /// No description provided for @natureBold.
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get natureBold;

  /// No description provided for @natureDocile.
  ///
  /// In en, this message translates to:
  /// **'Docile'**
  String get natureDocile;

  /// No description provided for @natureRelaxed.
  ///
  /// In en, this message translates to:
  /// **'Relaxed'**
  String get natureRelaxed;

  /// No description provided for @natureImpish.
  ///
  /// In en, this message translates to:
  /// **'Impish'**
  String get natureImpish;

  /// No description provided for @natureLax.
  ///
  /// In en, this message translates to:
  /// **'Lax'**
  String get natureLax;

  /// No description provided for @natureHasty.
  ///
  /// In en, this message translates to:
  /// **'Hasty'**
  String get natureHasty;

  /// No description provided for @natureSerious.
  ///
  /// In en, this message translates to:
  /// **'Serious'**
  String get natureSerious;

  /// No description provided for @natureNaive.
  ///
  /// In en, this message translates to:
  /// **'Naive'**
  String get natureNaive;

  /// No description provided for @natureMild.
  ///
  /// In en, this message translates to:
  /// **'Mild'**
  String get natureMild;

  /// No description provided for @natureBashful.
  ///
  /// In en, this message translates to:
  /// **'Bashful'**
  String get natureBashful;

  /// No description provided for @natureRash.
  ///
  /// In en, this message translates to:
  /// **'Rash'**
  String get natureRash;

  /// No description provided for @natureCalm.
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get natureCalm;

  /// No description provided for @natureGentle.
  ///
  /// In en, this message translates to:
  /// **'Gentle'**
  String get natureGentle;

  /// No description provided for @natureSassy.
  ///
  /// In en, this message translates to:
  /// **'Sassy'**
  String get natureSassy;

  /// No description provided for @natureCareful.
  ///
  /// In en, this message translates to:
  /// **'Careful'**
  String get natureCareful;

  /// No description provided for @natureQuirky.
  ///
  /// In en, this message translates to:
  /// **'Quirky'**
  String get natureQuirky;

  /// No description provided for @battleRivalTeam.
  ///
  /// In en, this message translates to:
  /// **'Rival team'**
  String get battleRivalTeam;

  /// No description provided for @battleRivalSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved in your rivals'**
  String get battleRivalSaved;

  /// No description provided for @battleRivalSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get battleRivalSave;

  /// No description provided for @battleRivalSavedShort.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get battleRivalSavedShort;

  /// No description provided for @battleRivalYours.
  ///
  /// In en, this message translates to:
  /// **'Yours'**
  String get battleRivalYours;

  /// No description provided for @battleSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get battleSend;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
