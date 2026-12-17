import 'package:flutter/foundation.dart';

import 'package:pokedex/domain/battle/battle_set.dart';
import 'package:pokedex/domain/battle/team_transfer.dart';
import 'package:pokedex/domain/pokemon_type.dart';

/// Simulates battles. The app only talks to this interface; the current
/// implementation runs Pokémon Showdown's simulator, and another engine could
/// replace it without touching the screens or the AI.
abstract interface class BattleEngine {
  /// Loads the engine ahead of time, e.g. while a "getting ready" screen shows.
  Future<void> warmUp();

  /// Engine species ids for PokeAPI names (`raichu-alola` -> `raichualola`),
  /// `null` for names the engine doesn't know.
  Future<List<String?>> resolveSpecies(List<String> pokeApiNames);

  /// A ready-to-battle set for a species: the engine's competitive set when it
  /// has one, otherwise one built from its moves and stats.
  Future<BattleSet> suggestSet(String speciesId);

  /// What the set editor may offer for a species.
  Future<SetOptions> setOptions(String speciesId);

  /// Plays a full battle with the AI deciding for both sides.
  Future<BattleRecord> simulate({
    required BattleTeam p1,
    required BattleTeam p2,
    required String seed,
  });

  /// [teams] in Pokémon Showdown's text format. With [headers], each team
  /// starts with a `=== [format] Name ===` line, as in Showdown's backups.
  Future<String> exportTeams(List<BattleTeam> teams, {required bool headers});

  /// Teams written in Pokémon Showdown's text format; empty if none.
  Future<List<ImportedTeam>> importTeams(String text);

  Future<void> dispose();
}

class BattleEngineException implements Exception {
  const BattleEngineException(this.message);

  final String message;

  @override
  String toString() => 'BattleEngineException: $message';
}

/// The result of a simulated battle.
@immutable
class BattleRecord {
  const BattleRecord({
    required this.log,
    required this.winner,
    required this.turns,
    required this.seed,
    this.moves = const {},
  });

  /// The engine's battle log (Showdown protocol), one event per line.
  final String log;

  /// Type and category of the moves used, by the name the log gives them.
  final Map<String, MoveStyle> moves;

  /// `p1`, `p2`, or `null` for a draw.
  final String? winner;
  final int turns;
  final String seed;
}

/// What a move looks like in the battle scene.
@immutable
class MoveStyle {
  const MoveStyle({required this.type, required this.category});

  factory MoveStyle.fromJson(Map<String, dynamic> json) => MoveStyle(
    type: PokemonType.fromName(json['type'] as String? ?? '') ?? PokemonType.normal,
    category: json['category'] as String? ?? 'status',
  );

  final PokemonType type;

  /// `physical`, `special` or `status`.
  final String category;

  bool get isStatus => category == 'status';
}

@immutable
class MoveChoice {
  const MoveChoice({
    required this.id,
    required this.name,
    required this.type,
    required this.category,
    required this.basePower,
    required this.accuracy,
    required this.pp,
    required this.priority,
  });

  factory MoveChoice.fromJson(Map<String, dynamic> json) => MoveChoice(
    id: json['id'] as String,
    name: json['name'] as String,
    type: json['type'] as String,
    category: json['category'] as String,
    basePower: (json['basePower'] as num).toInt(),
    accuracy: (json['accuracy'] as num?)?.toInt(),
    pp: (json['pp'] as num).toInt(),
    priority: (json['priority'] as num).toInt(),
  );

  final String id;

  /// English name; the app shows the localized one from PokeAPI when it can.
  final String name;
  final String type;

  /// `Physical`, `Special` or `Status`.
  final String category;
  final int basePower;

  /// `null` when the move never misses.
  final int? accuracy;
  final int pp;
  final int priority;
}

@immutable
class AbilityChoice {
  const AbilityChoice({required this.id, required this.name, required this.hidden});

  final String id;
  final String name;
  final bool hidden;
}

@immutable
class ItemChoice {
  const ItemChoice({required this.id, required this.name, this.mega = false});

  final String id;
  final String name;

  /// A Mega Stone (or Primal orb) for this species.
  final bool mega;
}

@immutable
/// A Mega form reached by holding [item]. Its [ability] replaces the set's
/// ability once it Mega Evolves.
class MegaChoice {
  const MegaChoice({required this.item, required this.species, required this.ability});

  final String item;
  final String species;

  /// English ability name.
  final String ability;
}

class SetOptions {
  const SetOptions({
    required this.species,
    required this.baseStats,
    required this.moves,
    required this.abilities,
    required this.items,
    this.itemNames = const {},
    this.megas = const [],
  });

  factory SetOptions.fromJson(Map<String, dynamic> json) => SetOptions(
    species: json['species'] as String,
    baseStats: {
      for (final e in (json['baseStats'] as Map<String, dynamic>).entries)
        e.key: (e.value as num).toInt(),
    },
    moves: [
      for (final m in json['moves'] as List<dynamic>)
        MoveChoice.fromJson(m as Map<String, dynamic>),
    ],
    abilities: [
      for (final a in json['abilities'] as List<dynamic>)
        AbilityChoice(
          id: (a as Map<String, dynamic>)['id'] as String,
          name: a['name'] as String,
          hidden: a['hidden'] as bool,
        ),
    ],
    items: [
      for (final i in json['items'] as List<dynamic>)
        ItemChoice(
          id: (i as Map<String, dynamic>)['id'] as String,
          name: i['name'] as String,
          mega: i['mega'] as bool? ?? false,
        ),
    ],
    itemNames: {
      for (final e in (json['itemNames'] as Map<String, dynamic>? ?? const {}).entries)
        e.key: e.value as String,
    },
    megas: [
      for (final m in json['megas'] as List<dynamic>? ?? const [])
        MegaChoice(
          item: (m as Map<String, dynamic>)['item'] as String,
          species: m['species'] as String,
          ability: m['ability'] as String,
        ),
    ],
  );

  final String species;
  final Map<String, int> baseStats;
  final List<MoveChoice> moves;
  final List<AbilityChoice> abilities;
  final List<ItemChoice> items;

  /// English name of every item by id.
  final Map<String, String> itemNames;

  /// The Mega Evolutions (and Primal Reversions) this species can reach.
  final List<MegaChoice> megas;

  /// The Mega form the held [item] unlocks, if any.
  MegaChoice? megaFor(String item) => megas.where((m) => m.item == item).firstOrNull;

  String? itemName(String id) => id.isEmpty ? null : itemNames[id] ?? id;

  String? abilityName(String id) => abilities.where((a) => a.id == id).firstOrNull?.name;

  MoveChoice? move(String id) => moves.where((m) => m.id == id).firstOrNull;
}
