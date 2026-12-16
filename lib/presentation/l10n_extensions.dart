import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import 'package:pokedex/core/failures.dart';
import 'package:pokedex/domain/collection.dart';
import 'package:pokedex/domain/game_item.dart';
import 'package:pokedex/domain/natures.dart';
import 'package:pokedex/domain/pokemon.dart';
import 'package:pokedex/domain/pokemon_type.dart';
import 'package:pokedex/domain/region.dart';
import 'package:pokedex/domain/species.dart';
import 'package:pokedex/l10n/generated/app_localizations.dart';

extension LocalizationContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  String get languageCode => Localizations.localeOf(this).languageCode;

  /// Numbers use a comma for thousands and a point for decimals in every
  /// language (`1,025`, `0.4 m`), as the app's audience reads them.
  static const _numberLocale = 'en';

  /// `1025` -> `1,025`.
  String formatInteger(int value) => NumberFormat.decimalPattern(_numberLocale).format(value);

  /// `0.4` + `m` -> `0.4 m`.
  String formatMeasure(double value, String unit) =>
      '${NumberFormat('0.0', _numberLocale).format(value)} $unit';

  /// `0.081` -> `8.1 %` in Spanish, `8.1%` in English. Whole percentages
  /// drop the decimal.
  String formatPercent(double ratio, {int decimals = 1}) {
    final value = ratio * 100;
    final pattern = decimals == 0 ? '0' : '0.${'#' * decimals}';
    final number = NumberFormat(pattern, _numberLocale).format(value);
    return languageCode == 'es' ? '$number %' : '$number%';
  }
}

extension LocalizedLabels on AppLocalizations {
  /// A nature by its English (battle engine) name.
  String battleNatureName(String english) => switch (english) {
    'Hardy' => natureHardy,
    'Lonely' => natureLonely,
    'Brave' => natureBrave,
    'Adamant' => natureAdamant,
    'Naughty' => natureNaughty,
    'Bold' => natureBold,
    'Docile' => natureDocile,
    'Relaxed' => natureRelaxed,
    'Impish' => natureImpish,
    'Lax' => natureLax,
    'Timid' => natureTimid,
    'Hasty' => natureHasty,
    'Serious' => natureSerious,
    'Jolly' => natureJolly,
    'Naive' => natureNaive,
    'Modest' => natureModest,
    'Mild' => natureMild,
    'Quiet' => natureQuiet,
    'Bashful' => natureBashful,
    'Rash' => natureRash,
    'Calm' => natureCalm,
    'Gentle' => natureGentle,
    'Sassy' => natureSassy,
    'Careful' => natureCareful,
    'Quirky' => natureQuirky,
    _ => english,
  };

  /// A stat by its battle engine key (`atk`, `spe`, `accuracy`…).
  String battleStatName(String key) => switch (key) {
    'hp' => statHp,
    'atk' => statAttack,
    'def' => statDefense,
    'spa' => statSpecialAttack,
    'spd' => statSpecialDefense,
    'spe' => statSpeed,
    'accuracy' => battleStatAccuracy,
    'evasion' => battleStatEvasion,
    _ => key,
  };

  String typeName(PokemonType type) => switch (type) {
    PokemonType.normal => typeNormal,
    PokemonType.fire => typeFire,
    PokemonType.water => typeWater,
    PokemonType.grass => typeGrass,
    PokemonType.electric => typeElectric,
    PokemonType.ice => typeIce,
    PokemonType.fighting => typeFighting,
    PokemonType.poison => typePoison,
    PokemonType.ground => typeGround,
    PokemonType.flying => typeFlying,
    PokemonType.psychic => typePsychic,
    PokemonType.bug => typeBug,
    PokemonType.rock => typeRock,
    PokemonType.ghost => typeGhost,
    PokemonType.dragon => typeDragon,
    PokemonType.dark => typeDark,
    PokemonType.steel => typeSteel,
    PokemonType.fairy => typeFairy,
  };

  String regionName(Region region) => switch (region) {
    Region.kanto => regionKanto,
    Region.johto => regionJohto,
    Region.hoenn => regionHoenn,
    Region.sinnoh => regionSinnoh,
    Region.unova => regionUnova,
    Region.kalos => regionKalos,
    Region.alola => regionAlola,
    Region.galar => regionGalar,
    Region.paldea => regionPaldea,
  };

  /// "Generation IV".
  String generationName(Region region) => generationLabel(romanNumeral(region.generation));

  static String romanNumeral(int number) =>
      const ['', 'I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX', 'X'][number];

  String collectionStatus(CollectionStatus status) => switch (status) {
    CollectionStatus.caught => statusCaught,
    CollectionStatus.seen => statusSeen,
    CollectionStatus.unseen => statusUnseen,
  };

  String itemGroupName(ItemGroup group) => switch (group) {
    ItemGroup.evolution => itemGroupEvolution,
    ItemGroup.berries => itemGroupBerries,
    ItemGroup.held => itemGroupHeld,
  };

  String statName(StatKind kind) => switch (kind) {
    StatKind.hp => statHp,
    StatKind.attack => statAttack,
    StatKind.defense => statDefense,
    StatKind.specialAttack => statSpecialAttack,
    StatKind.specialDefense => statSpecialDefense,
    StatKind.speed => statSpeed,
  };

  /// How one move is learned, e.g. "Lv. 16" or "TM".
  String learnMethod(PokemonMoveEntry move) => switch (move.method) {
    MoveLearnMethod.levelUp when move.onEvolution => learnOnEvolution,
    MoveLearnMethod.levelUp => learnLevel(move.level),
    _ => learnMethodName(move.method),
  };

  /// Name of a learn method as a filter, e.g. "By level".
  String learnMethodName(MoveLearnMethod method) => switch (method) {
    MoveLearnMethod.levelUp => learnByLevel,
    MoveLearnMethod.machine => learnMachine,
    MoveLearnMethod.egg => learnEgg,
    MoveLearnMethod.tutor => learnTutor,
    MoveLearnMethod.other => learnOther,
  };

  String? damageClass(MoveDamageClass damageClass) => switch (damageClass) {
    MoveDamageClass.physical => damagePhysical,
    MoveDamageClass.special => damageSpecial,
    MoveDamageClass.status => damageStatus,
    MoveDamageClass.unknown => null,
  };

  String gallerySource(GallerySource source) => switch (source) {
    GallerySource.officialArtwork => galleryOfficial,
    GallerySource.home => galleryHome,
    GallerySource.dreamWorld => galleryDreamWorld,
  };

  /// E.g. "HOME · Shiny · Female".
  String galleryVariant(GalleryImage image) => [
    gallerySource(image.source),
    if (image.shiny) galleryShiny,
    if (image.female) galleryFemale,
  ].join(' · ');

  /// Words for a damage multiplier, from the attacker's or the defender's side.
  String multiplierCaption(double multiplier, {required bool defending}) => switch (multiplier) {
    0 => defending ? defImmune : effNone,
    > 1 => defending ? defWeak : effSuper,
    _ => defending ? defResist : effNotVery,
  };

  String natureName(Nature nature) => switch (nature) {
    Nature.adamant => natureAdamant,
    Nature.brave => natureBrave,
    Nature.jolly => natureJolly,
    Nature.modest => natureModest,
    Nature.quiet => natureQuiet,
    Nature.timid => natureTimid,
  };

  String natureReason(NatureReason reason) => switch (reason) {
    NatureReason.fastPhysical => natureFastPhysical,
    NatureReason.fastSpecial => natureFastSpecial,
    NatureReason.strongPhysical => natureStrongPhysical,
    NatureReason.strongSpecial => natureStrongSpecial,
    NatureReason.slowPhysical => natureSlowPhysical,
    NatureReason.slowSpecial => natureSlowSpecial,
  };

  /// `[Red, Blue, Yellow]` -> "Red, Blue and Yellow".
  String joinList(List<String> items) => switch (items) {
    [] => '',
    [final only] => only,
    _ => listJoin(items.sublist(0, items.length - 1).join(', '), items.last),
  };

  String failureMessage(Object error) => switch (error) {
    NetworkFailure() => errorNetwork,
    NotFoundFailure() => errorNotFound,
    _ => errorGeneric,
  };
}
