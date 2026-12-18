// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'DexLab';

  @override
  String get catalogSyncing => 'Preparing the Pokédex…';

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
  String homeSearchSeeAll(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'See all $formatted results',
      one: 'See 1 result',
      zero: 'No results',
    );
    return '$_temp0';
  }

  @override
  String homeSearchNone(String search) {
    return 'No Pokémon match “$search”';
  }

  @override
  String get homeToday => 'Today';

  @override
  String get homeTeamTitle => 'My team';

  @override
  String get homeYourTeam => 'Your team';

  @override
  String get homeSeeTeams => 'See teams';

  @override
  String get homeNoTeamTitle => 'No team yet';

  @override
  String get homeNoTeamBody => 'Build one of up to six Pokémon to battle or challenge a friend.';

  @override
  String get homeChallengeQr => 'Challenge by QR';

  @override
  String homeAddMember(String team) {
    return 'Add a Pokémon to $team';
  }

  @override
  String get homeExplore => 'Explore';

  @override
  String get homeYourCollection => 'Your collection';

  @override
  String homeCollectionCount(String caught, String total) {
    return '$caught of $total';
  }

  @override
  String get quizEyebrow => 'Today\'s challenge';

  @override
  String get quizTitle => 'Who\'s that Pokémon?';

  @override
  String get splashCredit => 'Data from PokeAPI';

  @override
  String get regionsTitle => 'Regions';

  @override
  String get itemsTitle => 'Items';

  @override
  String pokemonCount(String count) {
    return '$count Pokémon';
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
  String get infoTraining => 'Training';

  @override
  String get infoBreeding => 'Breeding';

  @override
  String get infoDexEntries => 'Pokédex entries';

  @override
  String get infoMore => 'More data';

  @override
  String get infoCaptureRate => 'Catch rate';

  @override
  String get infoBaseFriendship => 'Base friendship';

  @override
  String get infoBaseExperience => 'Base experience';

  @override
  String get infoGrowthRate => 'Growth rate';

  @override
  String get infoEvYield => 'Effort values (EVs) it gives';

  @override
  String get infoEggGroups => 'Egg groups';

  @override
  String get infoEggCycles => 'Egg cycles';

  @override
  String get infoGender => 'Gender';

  @override
  String get infoGenderless => 'Genderless';

  @override
  String infoMale(String percent) {
    return 'Male $percent';
  }

  @override
  String infoFemale(String percent) {
    return 'Female $percent';
  }

  @override
  String get infoHabitat => 'Habitat';

  @override
  String get infoColor => 'Pokédex color';

  @override
  String infoEntryFrom(String game) {
    return 'Pokédex text in $game';
  }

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
  String get evoMega => 'Mega Evolution';

  @override
  String get movesGame => 'Game';

  @override
  String get learnOnEvolution => 'On evolution';

  @override
  String get learnOnEvolutionShort => 'Evo.';

  @override
  String get setMegaStone => 'Mega Evolves in battle · one per team';

  @override
  String get evoMegaSubtitle => 'Mega Evolves in battle';

  @override
  String evoMegaHolding(String item) {
    return 'Holding $item';
  }

  @override
  String evoMegaKnowing(String move) {
    return 'Knowing $move';
  }

  @override
  String get evoSpecialSubtitle => 'Check the game for details';

  @override
  String get evoDay => 'during the day';

  @override
  String get evoNight => 'at night';

  @override
  String get whereTitle => 'Where to find it';

  @override
  String get whereIntro => 'Places where it appears in the wild or as a gift, game by game.';

  @override
  String get whereNoneTitle => 'Not found in the wild';

  @override
  String whereNoneEvolves(String name) {
    return 'You get it by evolving $name.';
  }

  @override
  String get whereNoneSpecial => 'It is usually obtained in a special encounter or an event.';

  @override
  String get whereNoneOther => 'It may come from a gift, a trade or a newer game.';

  @override
  String whereAlsoEvolves(String name) {
    return 'You can also get it by evolving $name.';
  }

  @override
  String get whereBestLabel => 'Best option:';

  @override
  String whereBest(String place, String game, int chance) {
    return '$place in $game, at $chance%';
  }

  @override
  String get whereOtherGames => 'Other games';

  @override
  String get whereGift => 'Gift';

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
  String get galleryHomeSubtitle => 'Artwork, shinies and forms';

  @override
  String get gallerySearchHint => 'Find a Pokémon to see its images';

  @override
  String get galleryFeatured => 'Artwork of the day';

  @override
  String galleryImageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count images',
      one: '1 image',
    );
    return '$_temp0';
  }

  @override
  String get galleryNormalOrShiny => 'Normal or shiny';

  @override
  String get galleryByType => 'By type';

  @override
  String get galleryPickHint => 'Pick one to see its images';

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
  String teamOfSix(int count) {
    return '$count of 6';
  }

  @override
  String teamSubtitle(String name, int count) {
    return '$name · $count of 6';
  }

  @override
  String get teamsOpenList => 'See my teams';

  @override
  String get teamEdit => 'Edit team';

  @override
  String get teamAddSlot => 'Add';

  @override
  String teamMemberPoints(int points) {
    return '$points points';
  }

  @override
  String get teamUniqueTypesLabel => 'types, no repeats';

  @override
  String teamCoverageValue(int covered, int total) {
    return '$covered of $total';
  }

  @override
  String get teamCoverageLabel => 'types covered when attacking';

  @override
  String get teamAverageLabel => 'average base points';

  @override
  String get teamNavDefense => 'Defense';

  @override
  String get teamNavAttack => 'Attack';

  @override
  String get teamNavStats => 'Stats';

  @override
  String get teamNavGaps => 'Gaps';

  @override
  String get teamCriticalTitle => 'Critical points';

  @override
  String teamCriticalSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attacks that deal four times the damage',
      one: 'One attack that deals four times the damage',
    );
    return '$_temp0';
  }

  @override
  String teamCriticalRow(String name, String type) {
    return '$name vs $type';
  }

  @override
  String get teamResistNone => 'Nobody on the team resists this type';

  @override
  String teamResistOnly(String name) {
    return 'Only $name resists this type';
  }

  @override
  String teamResistMany(String names) {
    return '$names resist this type';
  }

  @override
  String get teamDefenseTitle => 'Defense by type';

  @override
  String get teamDefenseSubtitle =>
      'Damage each member takes, from most to least dangerous for the team';

  @override
  String get teamDefenseColumn => 'Attacked with';

  @override
  String get teamDefenseNote => '1 is normal damage. Abilities and items are not counted.';

  @override
  String teamDefenseSafe(int count) {
    return 'No member weak · $count';
  }

  @override
  String get teamAttackTitle => 'Attack coverage';

  @override
  String get teamAttackSubtitle => 'Types they hit hard with moves of their own type';

  @override
  String teamAttackSummary(int covered, int total) {
    return 'You hit $covered of $total types hard';
  }

  @override
  String get teamAttackAll => 'Every type has someone who hits it hard.';

  @override
  String get teamAttackGaps => 'Nobody hits these hard:';

  @override
  String get teamAttackColumn => 'Against';

  @override
  String get teamAttackNobody => 'nobody';

  @override
  String get teamAttackLegend => 'Each cell shows the type of the move that hits hard.';

  @override
  String teamAttackSuggestion(String type, String types) {
    return 'A $type move would also cover $types.';
  }

  @override
  String teamCoverageSemantics(int covered, int total) {
    return '$covered of $total types covered';
  }

  @override
  String get teamStatsTitle => 'Team stats';

  @override
  String teamStatsSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Average of the $count and who stands out in each',
      one: 'Base stats of your only member',
    );
    return '$_temp0';
  }

  @override
  String get teamRolesTitle => 'Attack split';

  @override
  String get teamRolesSubtitle => 'By their highest attacking stat';

  @override
  String teamPhysical(int count) {
    return 'Physical · $count';
  }

  @override
  String teamSpecial(int count) {
    return 'Special · $count';
  }

  @override
  String get teamSpeedTitle => 'Speed order';

  @override
  String get teamSpeedSubtitle => 'Who usually moves first';

  @override
  String teamGapsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'For the $count free slots',
      one: 'For the free slot',
    );
    return '$_temp0';
  }

  @override
  String teamGapsSubtitleAll(int count, String types) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'With $types they would resist the $count types that hurt them most today',
      one: 'With $types they would resist the type that hurts them most today',
    );
    return '$_temp0';
  }

  @override
  String teamGapsSubtitleSome(String types, int covered, int count) {
    return 'With $types they would resist $covered of the $count types that hurt them most today';
  }

  @override
  String get teamGapsNone => 'No type hurts most of the team. Any Pokémon you like will fit.';

  @override
  String get teamResists => 'Resists';

  @override
  String get teamFindPokemon => 'Find Pokémon';

  @override
  String get teamShare => 'Share team';

  @override
  String get teamEmptyMembers => 'Add Pokémon to see how they work together.';

  @override
  String get teamsEmpty => 'You don\'t have any teams yet. Create one and add up to six Pokémon.';

  @override
  String get teamCreate => 'Create team';

  @override
  String get teamViewDetails => 'See details';

  @override
  String get teamRemoveMember => 'Remove from team';

  @override
  String teamMemberRemoved(String name) {
    return '$name left the team';
  }

  @override
  String get teamsTitle => 'My teams';

  @override
  String teamsSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saved teams',
      one: '1 saved team',
      zero: 'No saved teams',
    );
    return '$_temp0';
  }

  @override
  String teamMembersCount(int count) {
    return '$count of 6 Pokémon';
  }

  @override
  String get teamInUse => 'In use';

  @override
  String teamPickTitle(String name) {
    return 'Add $name to which team?';
  }

  @override
  String get teamAlreadyInShort => 'Already in';

  @override
  String get teamFullShort => 'Full';

  @override
  String teamEditNamed(String name) {
    return 'Edit $name';
  }

  @override
  String teamAverage(int points) {
    return 'Average $points';
  }

  @override
  String teamWeakSummary(String type, int count, int total) {
    return 'Weak to $type: $count of $total';
  }

  @override
  String get teamNew => 'New team';

  @override
  String get teamNameLabel => 'Name';

  @override
  String get teamNameHint => 'Give it a name';

  @override
  String get teamColorLabel => 'Color';

  @override
  String get colorGreen => 'Green';

  @override
  String get colorOrange => 'Orange';

  @override
  String get colorYellow => 'Yellow';

  @override
  String get colorBlue => 'Blue';

  @override
  String get colorPink => 'Pink';

  @override
  String get colorBlack => 'Black';

  @override
  String get teamStartWith => 'Start with';

  @override
  String get teamStartEmpty => 'Empty team';

  @override
  String get teamStartEmptyHint => 'Pick all 6 from scratch';

  @override
  String get teamStartCopy => 'A copy';

  @override
  String teamStartCopyHint(String name) {
    return 'Starts from $name';
  }

  @override
  String get teamDuplicate => 'Duplicate';

  @override
  String get teamDelete => 'Delete';

  @override
  String get teamSave => 'Save changes';

  @override
  String teamCopyName(String name) {
    return '$name (copy)';
  }

  @override
  String teamDuplicated(String name) {
    return 'Created $name';
  }

  @override
  String teamDeleteConfirmTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get teamDeleteConfirmBody => 'Its Pokémon stay in your Pokédex. This can\'t be undone.';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String teamDefaultName(int number) {
    return 'Team $number';
  }

  @override
  String get teamAddTitle => 'Add to team';

  @override
  String teamSlotsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count slots left',
      one: '1 slot left',
      zero: 'team complete',
    );
    return '$_temp0';
  }

  @override
  String get teamRecsTitle => 'Recommended for your team';

  @override
  String teamRecsSubtitle(String types) {
    return '$types cover your weak spots';
  }

  @override
  String get teamAllPokemon => 'All Pokémon';

  @override
  String get teamResults => 'Results';

  @override
  String get teamInTeam => 'In the team';

  @override
  String teamPick(String name) {
    return 'Pick $name';
  }

  @override
  String teamUnpick(String name) {
    return 'Remove $name';
  }

  @override
  String teamNoRoom(String name) {
    return 'No slots left for $name';
  }

  @override
  String get teamFreeSlot => 'Free slot';

  @override
  String teamCovers(int covered, int total) {
    return 'You cover $covered of $total weak spots';
  }

  @override
  String teamCovered(String type) {
    return '$type, covered';
  }

  @override
  String teamNotCovered(String type) {
    return '$type, not covered';
  }

  @override
  String get teamPickPrompt => 'Pick a Pokémon';

  @override
  String teamAddNames(String names) {
    return 'Add $names';
  }

  @override
  String teamAddedTitle(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$names join the team',
      one: '$names joins the team',
    );
    return '$_temp0';
  }

  @override
  String teamAddedSize(int size) {
    return 'Now $size of 6.';
  }

  @override
  String get teamBackToTeam => 'Back to My team';

  @override
  String get teamChangePick => 'Change selection';

  @override
  String teamAddedTo(String name, String team) {
    return '$name joined $team';
  }

  @override
  String teamAlreadyIn(String name, String team) {
    return '$name is already in $team';
  }

  @override
  String teamFull(String team) {
    return '$team is full';
  }

  @override
  String get teamView => 'See team';

  @override
  String get shareSubtitle => 'This is how your image will look';

  @override
  String get shareAverageLabel => 'average';

  @override
  String get shareCoverageLabel => 'types covered';

  @override
  String get shareFormatStory => 'Story';

  @override
  String get shareFormatPost => 'Post';

  @override
  String get shareFormatLabel => 'Image format';

  @override
  String get shareEyebrow => 'My Pokémon team';

  @override
  String get shareCardColor => 'Card color';

  @override
  String get shareSave => 'Save';

  @override
  String get shareImage => 'Share image';

  @override
  String get shareSaved => 'Image saved to your gallery';

  @override
  String get shareFailed => 'Couldn\'t create the image. Try again.';

  @override
  String shareMessage(String name) {
    return '$name: my Pokémon team';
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
  String get regionUnova => 'Unova';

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
    return 'Generation $number';
  }

  @override
  String regionsSubtitle(String regions, String count) {
    return '$regions regions · $count Pokémon';
  }

  @override
  String get regionSeeAll => 'See the Pokémon';

  @override
  String get regionInCollection => 'See in Collection';

  @override
  String regionCaughtSemantics(int caught, int total) {
    return '$caught of $total caught';
  }

  @override
  String get collectionTitle => 'My collection';

  @override
  String get collectionSubtitle => 'Your Pokédex progress';

  @override
  String collectionCaughtOf(String total, String percent) {
    return 'caught of $total · $percent';
  }

  @override
  String collectionSeenCount(String count) {
    return '$count seen';
  }

  @override
  String get collectionByRegion => 'By region';

  @override
  String collectionMissing(String count) {
    return '$count to go';
  }

  @override
  String get collectionHint => 'Tap a Pokémon to mark it as seen or caught.';

  @override
  String get collectionEmptyFilter => 'No Pokémon in this list yet';

  @override
  String get collectionMark => 'Mark in collection';

  @override
  String get filterCaught => 'Caught';

  @override
  String get filterSeen => 'Seen';

  @override
  String get filterMissing => 'Missing';

  @override
  String get statusCaught => 'Caught';

  @override
  String get statusSeen => 'Seen';

  @override
  String get statusUnseen => 'Not seen';

  @override
  String get statusCaughtHint => 'You have it';

  @override
  String get statusSeenHint => 'You came across it';

  @override
  String get statusUnseenHint => 'Not found yet';

  @override
  String get shiniesTitle => 'Shiny Pokémon';

  @override
  String shiniesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count found',
      one: '1 found',
      zero: 'None found',
    );
    return '$_temp0';
  }

  @override
  String shiniesHunting(int count) {
    return '$count hunting';
  }

  @override
  String shinyFoundAfter(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Found after $formatted encounters',
      one: 'Found on the first encounter',
    );
    return '$_temp0';
  }

  @override
  String get shinyHuntingTitle => 'Hunting';

  @override
  String get shinyHuntingSubtitle => 'Add one each time it appears';

  @override
  String shinyEncounters(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$formatted encounters',
      one: '1 encounter',
    );
    return '$_temp0';
  }

  @override
  String shinyChance(String percent) {
    return '$percent chance it would have appeared';
  }

  @override
  String shinyAddOne(String name) {
    return 'Add an encounter with $name';
  }

  @override
  String get shinyOddsTitle => 'Odds';

  @override
  String get shinyOddsSubtitle => 'Normal encounter, no bonuses';

  @override
  String shinyOddsValue(String odds) {
    return '1 in $odds';
  }

  @override
  String get shinyOddsCurrent => 'Since X and Y';

  @override
  String get shinyOddsLegacy => 'Earlier games';

  @override
  String get shinyNewHunt => 'New hunt';

  @override
  String get shinyPickTitle => 'Which shiny are you after?';

  @override
  String shinyAlreadyHunting(String name) {
    return 'You\'re already hunting $name';
  }

  @override
  String get shinyFoundAction => 'It appeared!';

  @override
  String get shinySubtractOne => 'Remove one encounter';

  @override
  String get shinyDelete => 'Delete hunt';

  @override
  String shinyDeleteConfirm(String name) {
    return 'Delete the hunt for $name? Its counter will be lost.';
  }

  @override
  String shinyFoundToast(String name) {
    return 'Congratulations! $name is now caught in your collection';
  }

  @override
  String get shinyEmpty => 'Start a hunt and count every encounter until the shiny shows up.';

  @override
  String get shinyFoundListTitle => 'Found';

  @override
  String get shinyNormalForm => 'Normal';

  @override
  String get quizPractice => 'Practice';

  @override
  String quizStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Streak: $count days',
      one: 'Streak: 1 day',
    );
    return '$_temp0';
  }

  @override
  String quizAttempts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attempts left',
      one: '1 attempt left',
      zero: 'No attempts left',
    );
    return '$_temp0';
  }

  @override
  String quizCorrect(String name) {
    return 'It\'s $name!';
  }

  @override
  String get quizWrong => 'Not that one. Try again.';

  @override
  String quizFailed(String name) {
    return 'It was $name';
  }

  @override
  String get quizComeBack => 'Come back tomorrow for a new one.';

  @override
  String get quizPracticeAgain => 'Practice with another';

  @override
  String get quizSilhouette => 'Silhouette of a Pokémon';

  @override
  String get quizSolvedToday => 'Solved today';

  @override
  String get itemsSubtitle => 'Stones, berries and held items';

  @override
  String get itemsSearchHint => 'Search item';

  @override
  String get itemGroupEvolution => 'Evolution';

  @override
  String get itemGroupBerries => 'Berries';

  @override
  String get itemGroupHeld => 'Held items';

  @override
  String get itemSectionEvolution => 'Evolution items';

  @override
  String get itemFeatured => 'Evolution item';

  @override
  String itemEvolvesList(String names) {
    return '$names and more';
  }

  @override
  String get itemEvolutions => 'What it evolves';

  @override
  String get itemsEmpty => 'No items match';

  @override
  String get itemNoDescription => 'No description yet.';

  @override
  String get filterTitle => 'Filter';

  @override
  String get filterOpen => 'Filters';

  @override
  String filterActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active filters',
      one: '1 active filter',
      zero: 'No filters',
    );
    return '$_temp0';
  }

  @override
  String get filterClear => 'Clear';

  @override
  String get filterType => 'Type';

  @override
  String get filterGeneration => 'Generation';

  @override
  String get filterNotCaught => 'Missing';

  @override
  String filterShowResults(int count, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'See $formatted Pokémon',
      one: 'See 1 Pokémon',
      zero: 'No Pokémon match',
    );
    return '$_temp0';
  }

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

  @override
  String get battleTitle => 'Battle';

  @override
  String get battleCardSubtitle =>
      'Tune how each member fights and battle your other teams or a friend\'s.';

  @override
  String get battleSets => 'Battle sets';

  @override
  String get battleSetsSubtitle => 'Moves, ability, item, nature and EVs of each member';

  @override
  String get battlePickOpponent => 'Choose the rival team';

  @override
  String get battleNoOpponents => 'Create another team with Pokémon to battle against it.';

  @override
  String get battlePreparing => 'Getting the battle ready…';

  @override
  String battleVersus(String a, String b) {
    return '$a vs $b';
  }

  @override
  String battleIntroLabel(String mine, String rival) {
    return 'The battle begins: $mine against $rival';
  }

  @override
  String get battleStartMessage => 'The battle begins!';

  @override
  String get teamCreateTitle => 'Create a team';

  @override
  String get teamCreateManual => 'By hand';

  @override
  String get teamCreateManualHint => 'Name it and pick each Pokémon yourself';

  @override
  String get teamCreateBring => 'Bring a team';

  @override
  String get teamCreateGenerate => 'Let the app build it';

  @override
  String get teamGenerateRandom => 'Random team';

  @override
  String get teamGenerateRandomHint => 'Six varied Pokémon that cover each other';

  @override
  String get teamGenerateAround => 'Around a Pokémon';

  @override
  String get teamGenerateAroundHint => 'Pick one and the app covers its weak spots';

  @override
  String get teamGenerateType => 'By type';

  @override
  String get teamGenerateTypeHint => 'A themed team of a single type';

  @override
  String get teamGenerateAroundPick => 'Build around…';

  @override
  String get teamGenerateTypePick => 'Pick a type';

  @override
  String get teamGenerateRandomName => 'Surprise team';

  @override
  String teamGenerateAroundName(String name) {
    return '$name\'s team';
  }

  @override
  String teamGenerateTypeName(String type) {
    return '$type team';
  }

  @override
  String get teamGenerateSetsNote =>
      'Each one gets a suggested battle set; you can change it later.';

  @override
  String get teamGenerateAgain => 'Another mix';

  @override
  String get teamGenerateCreate => 'Create team';

  @override
  String teamGenerateCreated(String name) {
    return '$name created';
  }

  @override
  String get teamGenerateFailed => 'Couldn\'t build a team. Check your connection and try again.';

  @override
  String get battleResultVictory => 'VICTORY!';

  @override
  String get battleResultDefeat => 'DEFEAT';

  @override
  String battleResultWins(String team) {
    return '$team wins';
  }

  @override
  String battleResultStanding(int up, int total) {
    return '$up of $total still standing';
  }

  @override
  String battleResultTurns(int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: '$turns turns',
      one: '1 turn',
    );
    return '$_temp0';
  }

  @override
  String get battleResultMvp => 'Pokémon of the battle';

  @override
  String battleResultKnockedOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Knocked out $count rivals',
      one: 'Knocked out 1 rival',
      zero: 'No knockouts',
    );
    return '$_temp0';
  }

  @override
  String battleResultSummaryWon(String team, int turns, String mvp) {
    return 'Victory. $team wins in $turns turns. Pokémon of the battle: $mvp.';
  }

  @override
  String battleResultSummaryLost(String team, int turns, String mvp) {
    return 'Defeat. $team wins in $turns turns. Pokémon of the battle: $mvp.';
  }

  @override
  String get battleMegaTag => 'MEGA';

  @override
  String get battleIntroLevel => 'Lv.';

  @override
  String get battleLogShort => 'Log';

  @override
  String get battleExportLog => 'Export log';

  @override
  String get battleExportHeading => 'Battle log';

  @override
  String battleExportDate(String date) {
    return 'Date: $date';
  }

  @override
  String battleExportResult(String team, int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: '$team won in $turns turns',
      one: '$team won in 1 turn',
    );
    return '$_temp0';
  }

  @override
  String battleExportDraw(int turns) {
    String _temp0 = intl.Intl.pluralLogic(
      turns,
      locale: localeName,
      other: 'Draw after $turns turns',
      one: 'Draw after 1 turn',
    );
    return '$_temp0';
  }

  @override
  String get battleExportTeams => 'Teams';

  @override
  String get battleExportFailed => 'Couldn\'t export the log. Try again.';

  @override
  String get teamLeadBadge => 'Leads';

  @override
  String get teamMakeLead => 'Send out first';

  @override
  String teamLeadSet(String name) {
    return '$name now leads your battles';
  }

  @override
  String get teamReorderHint =>
      'Touch and hold a Pokémon to change the order. The first one starts the battle.';

  @override
  String battleWinner(String team) {
    return '$team wins';
  }

  @override
  String get battleDrawResult => 'Draw';

  @override
  String battleTurns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count turns',
      one: '1 turn',
    );
    return '$_temp0';
  }

  @override
  String battleRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Pokémon left',
      one: '1 Pokémon left',
    );
    return '$_temp0';
  }

  @override
  String get battleAgain => 'Another battle';

  @override
  String get battleLogTitle => 'What happened';

  @override
  String get battleFailed => 'The battle couldn\'t be simulated. Try again.';

  @override
  String battleLogTurn(int turn) {
    return 'Turn $turn';
  }

  @override
  String battleLogSwitch(String team, String pokemon) {
    return '$team sends out $pokemon';
  }

  @override
  String battleLogMove(String pokemon, String move) {
    return '$pokemon used $move';
  }

  @override
  String battleLogDamage(String pokemon, String percent) {
    return '$pokemon lost $percent of its HP';
  }

  @override
  String battleLogHeal(String pokemon, String percent) {
    return '$pokemon recovered $percent of its HP';
  }

  @override
  String get battleLogSuper => 'It\'s super effective!';

  @override
  String get battleLogResisted => 'It\'s not very effective…';

  @override
  String battleLogImmune(String pokemon) {
    return 'It doesn\'t affect $pokemon…';
  }

  @override
  String get battleLogCrit => 'A critical hit!';

  @override
  String battleLogMiss(String pokemon) {
    return '$pokemon avoided the attack!';
  }

  @override
  String battleLogFaint(String pokemon) {
    return '$pokemon fainted!';
  }

  @override
  String battleLogBurn(String pokemon) {
    return '$pokemon was burned!';
  }

  @override
  String battleLogParalysis(String pokemon) {
    return '$pokemon is paralyzed!';
  }

  @override
  String battleLogSleep(String pokemon) {
    return '$pokemon fell asleep!';
  }

  @override
  String battleLogFreeze(String pokemon) {
    return '$pokemon was frozen solid!';
  }

  @override
  String battleLogPoison(String pokemon) {
    return '$pokemon was poisoned!';
  }

  @override
  String battleLogToxic(String pokemon) {
    return '$pokemon was badly poisoned!';
  }

  @override
  String battleLogStatUp(String pokemon, String stat) {
    return '$pokemon\'s $stat rose!';
  }

  @override
  String battleLogStatDown(String pokemon, String stat) {
    return '$pokemon\'s $stat fell!';
  }

  @override
  String battleLogWin(String team) {
    return '$team wins the battle!';
  }

  @override
  String get battleLogDraw => 'The battle ended in a draw.';

  @override
  String get battleStatAccuracy => 'accuracy';

  @override
  String get battleStatEvasion => 'evasion';

  @override
  String get battleTest => 'Battle';

  @override
  String get battleQrTitle => 'Battle a friend';

  @override
  String get battleQrSubtitle => 'Swap QR codes and both phones will see the same battle.';

  @override
  String get battleQrShow => 'Your team\'s code';

  @override
  String get battleQrHint =>
      'Scan each other\'s card. Far apart? Send your team and paste the code your rival sends back.';

  @override
  String get battleHomeSubtitle =>
      'Take on a friend with a QR code or pit your own teams against each other.';

  @override
  String get battleYourTeam => 'Your team';

  @override
  String get battleChangeTeam => 'Change team';

  @override
  String get battleNeedTeam => 'Build a team with at least one Pokémon to battle.';

  @override
  String get battleGoToTeams => 'Go to Teams';

  @override
  String get battleEditSets => 'Edit sets';

  @override
  String get battleHistory => 'History';

  @override
  String get battleHistoryEmpty => 'Your battles will show up here, ready to watch again.';

  @override
  String battleHistoryVs(String rival) {
    return 'vs $rival';
  }

  @override
  String get battleReplay => 'Watch again';

  @override
  String get battleClearHistory => 'Clear history';

  @override
  String get battleClearHistoryConfirm =>
      'Delete every battle in the history? Your teams and rivals stay.';

  @override
  String get battleClear => 'Clear';

  @override
  String get battleWins => 'Wins';

  @override
  String get battleLosses => 'Losses';

  @override
  String get battleDraws => 'Draws';

  @override
  String get battleWin => 'Win';

  @override
  String get teamImport => 'Import';

  @override
  String get teamExport => 'Export team';

  @override
  String get teamExportAll => 'Export all teams';

  @override
  String get teamImportTitle => 'Import teams';

  @override
  String get teamImportPaste => 'Paste a code or text';

  @override
  String get teamImportPasteHint => 'A DexLab code, a DexLab file or a Showdown team';

  @override
  String get teamImportScan => 'Scan a QR code';

  @override
  String get teamImportScanHint => 'From the camera or a picture';

  @override
  String get teamImportFile => 'Open a file';

  @override
  String get teamImportFileHint => 'A DexLab file (.json) or Showdown text (.txt)';

  @override
  String get teamExportCode => 'Short code';

  @override
  String get teamExportCodeHint => 'To send by chat; imports with Paste';

  @override
  String get teamExportFile => 'DexLab file';

  @override
  String get teamExportFileHint => 'Everything exact, sets included, for a backup or another phone';

  @override
  String get teamExportShowdownCopy => 'Copy Showdown text';

  @override
  String get teamExportShowdownShare => 'Share Showdown text';

  @override
  String get teamExportShowdownHint => 'For Pokémon Showdown and other team tools';

  @override
  String get teamExportCopied => 'Copied';

  @override
  String get teamExportEmpty => 'You don\'t have any teams with Pokémon to export yet.';

  @override
  String teamExportMessage(String team, String code) {
    return 'My team “$team” for DexLab. To save it: Teams, Import, Paste a code or text.\n\n$code';
  }

  @override
  String teamImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count teams imported',
      one: '1 team imported',
    );
    return '$_temp0';
  }

  @override
  String get teamImportNothing =>
      'There are no teams in that. Copy the whole code, file or Showdown team and try again.';

  @override
  String get teamImportFailed =>
      'That file can\'t be read. It may be from a newer version of the app.';

  @override
  String get teamImportedName => 'Imported team';

  @override
  String get battleShareTeam => 'Send team';

  @override
  String get battlePasteCode => 'Paste code';

  @override
  String get battlePasteInvalid =>
      'There\'s no team code in what you copied. Copy your rival\'s whole message and try again.';

  @override
  String battleShareMessage(String team, String code) {
    return 'Battle my team “$team” in DexLab: open Battle, choose Battle a friend, then scan this picture or copy this message and tap Paste code.\n\n$code';
  }

  @override
  String get battlePickImage => 'Choose a picture';

  @override
  String get battleImageNoCode => 'That picture has no team code. Choose the card your rival sent.';

  @override
  String get battleScanRival => 'Scan your rival\'s code';

  @override
  String get battleScanHint => 'Point the camera at your rival\'s team code';

  @override
  String get battleScanInvalid => 'This code isn\'t a DexLab team.';

  @override
  String get battleCameraDenied => 'Allow camera access to scan your rival\'s code.';

  @override
  String get battleSavedRivals => 'Saved rivals';

  @override
  String get battleMyTeams => 'Your teams';

  @override
  String battleRivalScanned(String date) {
    return 'Scanned on $date';
  }

  @override
  String get battleDeleteRival => 'Delete rival';

  @override
  String battleDeleteRivalConfirm(String team) {
    return 'Delete $team from your rivals?';
  }

  @override
  String get battleDelete => 'Delete';

  @override
  String get battlePause => 'Pause';

  @override
  String get battleResume => 'Resume';

  @override
  String get battleSkip => 'Skip to result';

  @override
  String get battleSpeed => 'Speed';

  @override
  String get battlePreviousTurn => 'Previous turn';

  @override
  String get battleNextTurn => 'Next turn';

  @override
  String get battleSoundOn => 'Sound on';

  @override
  String get battleSoundOff => 'Sound off';

  @override
  String get battleFullLog => 'Full log';

  @override
  String get battleChangeRival => 'Change rival';

  @override
  String get battleMegaBanner => 'Mega Evolution!';

  @override
  String battleLogMega(String pokemon) {
    return '$pokemon Mega Evolved!';
  }

  @override
  String battleLogCant(String pokemon) {
    return '$pokemon can\'t move!';
  }

  @override
  String battleLogCantSleep(String pokemon) {
    return '$pokemon is fast asleep.';
  }

  @override
  String battleLogCantFreeze(String pokemon) {
    return '$pokemon is frozen solid!';
  }

  @override
  String battleLogCantParalysis(String pokemon) {
    return '$pokemon is paralyzed! It can\'t move!';
  }

  @override
  String battleLogFlinch(String pokemon) {
    return '$pokemon flinched!';
  }

  @override
  String battleLogRecharge(String pokemon) {
    return '$pokemon must recharge!';
  }

  @override
  String get battleLogRain => 'It started to rain!';

  @override
  String get battleLogSun => 'The sunlight turned harsh!';

  @override
  String get battleLogSand => 'A sandstorm kicked up!';

  @override
  String get battleLogSnow => 'It started to snow!';

  @override
  String get battleLogWeatherEnd => 'The weather cleared up.';

  @override
  String battleLogDamageFrom(String pokemon, String percent, String cause) {
    return '$pokemon lost $percent of its HP from $cause';
  }

  @override
  String battleLogHealFrom(String pokemon, String percent, String cause) {
    return '$pokemon recovered $percent of its HP with $cause';
  }

  @override
  String get battleCauseRecoil => 'recoil';

  @override
  String get battleCausePoison => 'poison';

  @override
  String get battleCauseBurn => 'its burn';

  @override
  String get battleCauseConfusion => 'confusion';

  @override
  String get battleCauseDrain => 'the drained energy';

  @override
  String battleLogDrowsy(String pokemon) {
    return '$pokemon grew drowsy!';
  }

  @override
  String battleLogCursed(String pokemon) {
    return 'A curse fell on $pokemon!';
  }

  @override
  String battleLogConfused(String pokemon) {
    return '$pokemon is confused!';
  }

  @override
  String battleLogConfusionEnd(String pokemon) {
    return '$pokemon snapped out of its confusion!';
  }

  @override
  String battleLogSubstitute(String pokemon) {
    return '$pokemon put up a substitute!';
  }

  @override
  String battleLogSubstituteEnd(String pokemon) {
    return '$pokemon\'s substitute faded!';
  }

  @override
  String battleLogSubstituteHit(String pokemon) {
    return 'The substitute took the hit for $pokemon!';
  }

  @override
  String battleLogTaunt(String pokemon) {
    return '$pokemon fell for the taunt!';
  }

  @override
  String battleLogTauntEnd(String pokemon) {
    return '$pokemon shook off the taunt!';
  }

  @override
  String battleLogEncore(String pokemon) {
    return '$pokemon has to repeat its move!';
  }

  @override
  String battleLogEncoreEnd(String pokemon) {
    return '$pokemon can choose its moves again!';
  }

  @override
  String battleLogSeeded(String pokemon) {
    return 'Leech Seed latched onto $pokemon!';
  }

  @override
  String battleLogSeedEnd(String pokemon) {
    return '$pokemon was freed from Leech Seed!';
  }

  @override
  String battleLogSideStart(String condition, String team) {
    return '$condition now affects $team\'s side!';
  }

  @override
  String battleLogSideEnd(String condition, String team) {
    return '$condition is gone from $team\'s side!';
  }

  @override
  String battleLogFieldStart(String condition) {
    return '$condition took effect!';
  }

  @override
  String battleLogFieldEnd(String condition) {
    return '$condition wore off!';
  }

  @override
  String battleLogCharge(String pokemon, String move) {
    return '$pokemon is getting ready to use $move!';
  }

  @override
  String battleLogItemUsed(String pokemon, String item) {
    return '$pokemon used its $item!';
  }

  @override
  String battleLogItemEaten(String pokemon, String item) {
    return '$pokemon ate its $item!';
  }

  @override
  String battleLogItemLost(String pokemon, String item) {
    return '$pokemon lost its $item!';
  }

  @override
  String battleLogItemObtained(String pokemon, String item) {
    return '$pokemon obtained $item!';
  }

  @override
  String battleLogAbility(String pokemon, String ability) {
    return '$pokemon\'s $ability!';
  }

  @override
  String battleLogProtect(String pokemon) {
    return '$pokemon protected itself!';
  }

  @override
  String battleLogProtected(String pokemon) {
    return '$pokemon protected itself from the attack!';
  }

  @override
  String get battleLogFail => 'But it failed!';

  @override
  String battleLogHitCount(int count) {
    return 'It hit $count times!';
  }

  @override
  String get battleLogClearBoosts => 'All stat changes were eliminated!';

  @override
  String get battleStatusBrn => 'BRN';

  @override
  String get battleStatusPar => 'PAR';

  @override
  String get battleStatusPsn => 'PSN';

  @override
  String get battleStatusSlp => 'SLP';

  @override
  String get battleStatusFrz => 'FRZ';

  @override
  String get battleHp => 'HP';

  @override
  String get battleVictory => 'Victory!';

  @override
  String get battleDefeat => 'Defeat';

  @override
  String setEditorTitle(String pokemon) {
    return 'How $pokemon fights';
  }

  @override
  String get setSuggested => 'Suggested set';

  @override
  String get setEdited => 'Edited set';

  @override
  String get setMoves => 'Moves';

  @override
  String get setAbility => 'Ability';

  @override
  String get setItem => 'Held item';

  @override
  String get setNature => 'Nature';

  @override
  String get setEvs => 'Effort values (EVs)';

  @override
  String setEvsLeft(int count) {
    return '$count of 510 left';
  }

  @override
  String get setSave => 'Save set';

  @override
  String get setReset => 'Use the suggestion';

  @override
  String get setSaved => 'Set saved';

  @override
  String get setNoItem => 'No item';

  @override
  String get setPickMove => 'Choose a move';

  @override
  String get setSearchMoves => 'Search a move';

  @override
  String get setHidden => 'Hidden ability';

  @override
  String get setMegaAbility => 'When it Mega Evolves:';

  @override
  String get setNeutralNature => 'No stat changes';

  @override
  String get setMoveRequired => 'Choose at least one move';

  @override
  String get setRemoveMove => 'Remove move';

  @override
  String get natureHardy => 'Hardy';

  @override
  String get natureLonely => 'Lonely';

  @override
  String get natureNaughty => 'Naughty';

  @override
  String get natureBold => 'Bold';

  @override
  String get natureDocile => 'Docile';

  @override
  String get natureRelaxed => 'Relaxed';

  @override
  String get natureImpish => 'Impish';

  @override
  String get natureLax => 'Lax';

  @override
  String get natureHasty => 'Hasty';

  @override
  String get natureSerious => 'Serious';

  @override
  String get natureNaive => 'Naive';

  @override
  String get natureMild => 'Mild';

  @override
  String get natureBashful => 'Bashful';

  @override
  String get natureRash => 'Rash';

  @override
  String get natureCalm => 'Calm';

  @override
  String get natureGentle => 'Gentle';

  @override
  String get natureSassy => 'Sassy';

  @override
  String get natureCareful => 'Careful';

  @override
  String get natureQuirky => 'Quirky';

  @override
  String get battleRivalTeam => 'Rival team';

  @override
  String get battleRivalSaved => 'Saved in your rivals';

  @override
  String get battleRivalSave => 'Save';

  @override
  String get battleRivalSavedShort => 'Saved';

  @override
  String get battleRivalYours => 'Yours';

  @override
  String get battleSend => 'Send';
}
