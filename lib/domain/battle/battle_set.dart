import 'package:flutter/foundation.dart';

/// Stat keys as the battle engine (Pokémon Showdown) names them.
enum BattleStat {
  hp('hp'),
  attack('atk'),
  defense('def'),
  specialAttack('spa'),
  specialDefense('spd'),
  speed('spe');

  const BattleStat(this.key);

  final String key;
}

/// How one team member battles: moves, ability, item, nature and effort
/// values. Ids are the engine's (`flamethrower`, `heavydutyboots`).
@immutable
class BattleSet {
  const BattleSet({
    required this.species,
    required this.moves,
    required this.ability,
    required this.item,
    required this.nature,
    required this.evs,
    this.ivs = const {},
    this.level = 100,
  });

  factory BattleSet.fromJson(Map<String, dynamic> json) => BattleSet(
    species: json['species'] as String,
    moves: [for (final move in json['moves'] as List<dynamic>) move as String],
    ability: json['ability'] as String,
    item: json['item'] as String? ?? '',
    nature: json['nature'] as String,
    evs: _stats(json['evs']),
    ivs: _stats(json['ivs']),
    level: json['level'] as int? ?? 100,
  );

  static const maxMoves = 4;
  static const maxEv = 252;
  static const maxEvTotal = 510;

  /// Showdown species name, e.g. `Raichu-Alola`.
  final String species;
  final List<String> moves;
  final String ability;

  /// Empty when the Pokémon holds nothing.
  final String item;

  /// English nature name, e.g. `Timid`.
  final String nature;
  final Map<String, int> evs;

  /// Missing stats default to 31.
  final Map<String, int> ivs;
  final int level;

  int ev(BattleStat stat) => evs[stat.key] ?? 0;

  int get evTotal => evs.values.fold(0, (sum, value) => sum + value);

  int get evsLeft => maxEvTotal - evTotal;

  BattleSet copyWith({
    List<String>? moves,
    String? ability,
    String? item,
    String? nature,
    Map<String, int>? evs,
  }) => BattleSet(
    species: species,
    moves: moves ?? this.moves,
    ability: ability ?? this.ability,
    item: item ?? this.item,
    nature: nature ?? this.nature,
    evs: evs ?? this.evs,
    ivs: ivs,
    level: level,
  );

  Map<String, dynamic> toJson() => {
    'species': species,
    'moves': moves,
    'ability': ability,
    'item': item,
    'nature': nature,
    'evs': evs,
    if (ivs.isNotEmpty) 'ivs': ivs,
    'level': level,
  };

  static Map<String, int> _stats(Object? json) => {
    if (json is Map<String, dynamic>)
      for (final entry in json.entries) entry.key: (entry.value as num).toInt(),
  };

  @override
  bool operator ==(Object other) =>
      other is BattleSet &&
      other.species == species &&
      listEquals(other.moves, moves) &&
      other.ability == ability &&
      other.item == item &&
      other.nature == nature &&
      mapEquals(other.evs, evs) &&
      mapEquals(other.ivs, ivs) &&
      other.level == level;

  @override
  int get hashCode => Object.hash(
    species,
    Object.hashAll(moves),
    ability,
    item,
    nature,
    Object.hashAll(evs.entries.map((e) => '${e.key}${e.value}')),
    level,
  );
}

/// One side of a battle: a name and up to six sets, the first one leads.
@immutable
class BattleTeam {
  const BattleTeam({required this.name, required this.sets});

  final String name;
  final List<BattleSet> sets;

  Map<String, dynamic> toJson() => {
    'name': name,
    'sets': [
      // Members are named by slot so the log can be mapped back to them.
      for (final (i, set) in sets.indexed) {...set.toJson(), 'name': slotName(i)},
    ],
  };

  static String slotName(int index) => 'M${index + 1}';

  /// The slot index in a log name such as `p1a: M3`, or `null`.
  static int? slotOf(String logName) {
    final match = RegExp(r'M(\d)$').firstMatch(logName.trim());
    return match == null ? null : int.parse(match.group(1)!) - 1;
  }
}
