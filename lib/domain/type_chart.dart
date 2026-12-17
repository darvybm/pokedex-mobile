import 'package:pokedex/domain/pokemon_type.dart';

/// Type effectiveness from Generation VI onwards.
abstract final class TypeChart {
  /// Damage multiplier when a move of [attack] hits a single [defense] type.
  static double multiplier(PokemonType attack, PokemonType defense) =>
      _chart[attack]?[defense] ?? 1;

  /// Damage multiplier against a Pokémon with one or two [defenses].
  static double against(PokemonType attack, Iterable<PokemonType> defenses) =>
      defenses.fold(1, (product, defense) => product * multiplier(attack, defense));

  /// Every defending type grouped by the multiplier a move of [attack] gets.
  static Map<double, List<PokemonType>> offense(PokemonType attack) =>
      _group(PokemonType.values, (defense) => multiplier(attack, defense));

  /// Every attacking type grouped by the multiplier it gets against [defenses].
  static Map<double, List<PokemonType>> defense(Iterable<PokemonType> defenses) =>
      _group(PokemonType.values, (attack) => against(attack, defenses));

  static Map<double, List<PokemonType>> _group(
    List<PokemonType> types,
    double Function(PokemonType) value,
  ) {
    final groups = <double, List<PokemonType>>{};
    for (final type in types) {
      (groups[value(type)] ??= []).add(type);
    }
    return groups;
  }

  // Only the non-neutral matchups are listed; everything else is 1.
  static const _chart = <PokemonType, Map<PokemonType, double>>{
    PokemonType.normal: {PokemonType.rock: .5, PokemonType.ghost: 0, PokemonType.steel: .5},
    PokemonType.fire: {
      PokemonType.fire: .5,
      PokemonType.water: .5,
      PokemonType.grass: 2,
      PokemonType.ice: 2,
      PokemonType.bug: 2,
      PokemonType.rock: .5,
      PokemonType.dragon: .5,
      PokemonType.steel: 2,
    },
    PokemonType.water: {
      PokemonType.fire: 2,
      PokemonType.water: .5,
      PokemonType.grass: .5,
      PokemonType.ground: 2,
      PokemonType.rock: 2,
      PokemonType.dragon: .5,
    },
    PokemonType.grass: {
      PokemonType.fire: .5,
      PokemonType.water: 2,
      PokemonType.grass: .5,
      PokemonType.poison: .5,
      PokemonType.ground: 2,
      PokemonType.flying: .5,
      PokemonType.bug: .5,
      PokemonType.rock: 2,
      PokemonType.dragon: .5,
      PokemonType.steel: .5,
    },
    PokemonType.electric: {
      PokemonType.water: 2,
      PokemonType.grass: .5,
      PokemonType.electric: .5,
      PokemonType.ground: 0,
      PokemonType.flying: 2,
      PokemonType.dragon: .5,
    },
    PokemonType.ice: {
      PokemonType.fire: .5,
      PokemonType.water: .5,
      PokemonType.grass: 2,
      PokemonType.ice: .5,
      PokemonType.ground: 2,
      PokemonType.flying: 2,
      PokemonType.dragon: 2,
      PokemonType.steel: .5,
    },
    PokemonType.fighting: {
      PokemonType.normal: 2,
      PokemonType.ice: 2,
      PokemonType.poison: .5,
      PokemonType.flying: .5,
      PokemonType.psychic: .5,
      PokemonType.bug: .5,
      PokemonType.rock: 2,
      PokemonType.ghost: 0,
      PokemonType.dark: 2,
      PokemonType.steel: 2,
      PokemonType.fairy: .5,
    },
    PokemonType.poison: {
      PokemonType.grass: 2,
      PokemonType.poison: .5,
      PokemonType.ground: .5,
      PokemonType.rock: .5,
      PokemonType.ghost: .5,
      PokemonType.steel: 0,
      PokemonType.fairy: 2,
    },
    PokemonType.ground: {
      PokemonType.fire: 2,
      PokemonType.grass: .5,
      PokemonType.electric: 2,
      PokemonType.poison: 2,
      PokemonType.flying: 0,
      PokemonType.bug: .5,
      PokemonType.rock: 2,
      PokemonType.steel: 2,
    },
    PokemonType.flying: {
      PokemonType.grass: 2,
      PokemonType.electric: .5,
      PokemonType.fighting: 2,
      PokemonType.bug: 2,
      PokemonType.rock: .5,
      PokemonType.steel: .5,
    },
    PokemonType.psychic: {
      PokemonType.fighting: 2,
      PokemonType.poison: 2,
      PokemonType.psychic: .5,
      PokemonType.dark: 0,
      PokemonType.steel: .5,
    },
    PokemonType.bug: {
      PokemonType.fire: .5,
      PokemonType.grass: 2,
      PokemonType.fighting: .5,
      PokemonType.poison: .5,
      PokemonType.flying: .5,
      PokemonType.psychic: 2,
      PokemonType.ghost: .5,
      PokemonType.dark: 2,
      PokemonType.steel: .5,
      PokemonType.fairy: .5,
    },
    PokemonType.rock: {
      PokemonType.fire: 2,
      PokemonType.ice: 2,
      PokemonType.fighting: .5,
      PokemonType.ground: .5,
      PokemonType.flying: 2,
      PokemonType.bug: 2,
      PokemonType.steel: .5,
    },
    PokemonType.ghost: {
      PokemonType.normal: 0,
      PokemonType.psychic: 2,
      PokemonType.ghost: 2,
      PokemonType.dark: .5,
    },
    PokemonType.dragon: {PokemonType.dragon: 2, PokemonType.steel: .5, PokemonType.fairy: 0},
    PokemonType.dark: {
      PokemonType.fighting: .5,
      PokemonType.psychic: 2,
      PokemonType.ghost: 2,
      PokemonType.dark: .5,
      PokemonType.fairy: .5,
    },
    PokemonType.steel: {
      PokemonType.fire: .5,
      PokemonType.water: .5,
      PokemonType.electric: .5,
      PokemonType.ice: 2,
      PokemonType.rock: 2,
      PokemonType.steel: .5,
      PokemonType.fairy: 2,
    },
    PokemonType.fairy: {
      PokemonType.fire: .5,
      PokemonType.fighting: 2,
      PokemonType.poison: .5,
      PokemonType.dragon: 2,
      PokemonType.dark: 2,
      PokemonType.steel: .5,
    },
  };
}
