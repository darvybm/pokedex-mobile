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
  /// **'Pokédex'**
  String get appTitle;

  /// No description provided for @catalogSyncing.
  ///
  /// In en, this message translates to:
  /// **'Preparing the Pokédex…'**
  String get catalogSyncing;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'This section is on its way.'**
  String get comingSoon;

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

  /// No description provided for @homeGallerySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Art and variants'**
  String get homeGallerySubtitle;

  /// No description provided for @homeTeamTitle.
  ///
  /// In en, this message translates to:
  /// **'My team'**
  String get homeTeamTitle;

  /// No description provided for @homeTeamSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Build your team'**
  String get homeTeamSubtitle;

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

  /// No description provided for @quizTitleMultiline.
  ///
  /// In en, this message translates to:
  /// **'Who\'s that\nPokémon?'**
  String get quizTitleMultiline;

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
  String pokemonCount(int count);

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

  /// No description provided for @whereNone.
  ///
  /// In en, this message translates to:
  /// **'It can\'t be found in the wild in any game.'**
  String get whereNone;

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

  /// No description provided for @whereGift.
  ///
  /// In en, this message translates to:
  /// **'Gift'**
  String get whereGift;

  /// No description provided for @wherePlacesNote.
  ///
  /// In en, this message translates to:
  /// **'Place names come from PokeAPI.'**
  String get wherePlacesNote;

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
