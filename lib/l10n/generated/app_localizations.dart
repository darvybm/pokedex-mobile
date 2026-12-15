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

  /// No description provided for @homeDailyTitle.
  ///
  /// In en, this message translates to:
  /// **'Pokémon of the day'**
  String get homeDailyTitle;

  /// No description provided for @homePokedexTitle.
  ///
  /// In en, this message translates to:
  /// **'Pokédex'**
  String get homePokedexTitle;

  /// No description provided for @homePokedexSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Browse every Pokémon'**
  String get homePokedexSubtitle;

  /// No description provided for @homeFavoritesTitle.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get homeFavoritesTitle;

  /// No description provided for @homeFavoritesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your saved Pokémon'**
  String get homeFavoritesSubtitle;

  /// No description provided for @favoritesTitle.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favoritesTitle;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name or number'**
  String get searchHint;

  /// No description provided for @filterAllTypes.
  ///
  /// In en, this message translates to:
  /// **'All types'**
  String get filterAllTypes;

  /// No description provided for @catalogSyncing.
  ///
  /// In en, this message translates to:
  /// **'Preparing the Pokédex…'**
  String get catalogSyncing;

  /// No description provided for @emptySearch.
  ///
  /// In en, this message translates to:
  /// **'No Pokémon match your search.'**
  String get emptySearch;

  /// No description provided for @emptyFavorites.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet. Tap the heart on any Pokémon to save it here.'**
  String get emptyFavorites;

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

  /// No description provided for @showMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get showMore;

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

  /// No description provided for @height.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get height;

  /// No description provided for @weight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get weight;

  /// No description provided for @abilities.
  ///
  /// In en, this message translates to:
  /// **'Abilities'**
  String get abilities;

  /// No description provided for @hiddenAbility.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get hiddenAbility;

  /// No description provided for @baseStats.
  ///
  /// In en, this message translates to:
  /// **'Base stats'**
  String get baseStats;

  /// No description provided for @statTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get statTotal;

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

  /// No description provided for @sprites.
  ///
  /// In en, this message translates to:
  /// **'Sprites'**
  String get sprites;

  /// No description provided for @legendary.
  ///
  /// In en, this message translates to:
  /// **'Legendary'**
  String get legendary;

  /// No description provided for @mythical.
  ///
  /// In en, this message translates to:
  /// **'Mythical'**
  String get mythical;

  /// No description provided for @learnLevel.
  ///
  /// In en, this message translates to:
  /// **'Lv. {level}'**
  String learnLevel(int level);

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

  /// No description provided for @moveCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get moveCategory;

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

  /// No description provided for @noEvolutions.
  ///
  /// In en, this message translates to:
  /// **'This Pokémon does not evolve.'**
  String get noEvolutions;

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
