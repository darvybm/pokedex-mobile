import 'package:flutter/widgets.dart';

import 'package:pokedex/core/failures.dart';
import 'package:pokedex/domain/pokemon.dart';
import 'package:pokedex/domain/pokemon_type.dart';
import 'package:pokedex/domain/species.dart';
import 'package:pokedex/l10n/generated/app_localizations.dart';

extension LocalizationContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  String get languageCode => Localizations.localeOf(this).languageCode;
}

extension LocalizedLabels on AppLocalizations {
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

  String statName(StatKind kind) => switch (kind) {
    StatKind.hp => statHp,
    StatKind.attack => statAttack,
    StatKind.defense => statDefense,
    StatKind.specialAttack => statSpecialAttack,
    StatKind.specialDefense => statSpecialDefense,
    StatKind.speed => statSpeed,
  };

  String learnMethod(PokemonMoveEntry move) => switch (move.method) {
    MoveLearnMethod.levelUp => learnLevel(move.level),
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

  String failureMessage(Object error) => switch (error) {
    NetworkFailure() => errorNetwork,
    NotFoundFailure() => errorNotFound,
    _ => errorGeneric,
  };
}
