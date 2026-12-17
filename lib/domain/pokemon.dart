import 'package:flutter/foundation.dart';

import 'package:pokedex/domain/pokemon_type.dart';

/// Full data for one Pokémon, from the `/pokemon/{id}` endpoint.
@immutable
class Pokemon {
  const Pokemon({
    required this.id,
    required this.name,
    required this.speciesId,
    required this.types,
    required this.heightDecimetres,
    required this.weightHectograms,
    required this.abilities,
    required this.stats,
    required this.moves,
    required this.gallery,
    this.moveGames = const [],
    this.baseExperience,
  });

  final int id;
  final String name;
  final int speciesId;
  final List<PokemonType> types;
  final int heightDecimetres;
  final int weightHectograms;
  final List<PokemonAbility> abilities;
  final List<PokemonStat> stats;

  /// How it learns each move in every game (version group) with data.
  /// Within a game: level-up moves by level, then machine, egg, tutor and
  /// other.
  final List<PokemonMoveEntry> moves;

  /// Version groups with move data, newest first, e.g. `scarlet-violet`.
  final List<String> moveGames;

  /// Every artwork variant PokeAPI has for this Pokémon, in display order.
  final List<GalleryImage> gallery;

  /// Experience given for defeating it; `null` for some newer forms.
  final int? baseExperience;

  /// The game to show moves for first: the newest one with level-up data.
  String? get defaultMoveGame {
    for (final game in moveGames) {
      if (moves.any((m) => m.game == game && m.method == MoveLearnMethod.levelUp)) return game;
    }
    return moveGames.firstOrNull;
  }

  /// The moves it learns in [game].
  List<PokemonMoveEntry> movesIn(String? game) =>
      game == null ? moves : moves.where((m) => m.game == game).toList();

  double get heightMetres => heightDecimetres / 10;

  double get weightKilograms => weightHectograms / 10;

  int get baseStatTotal => stats.fold(0, (sum, stat) => sum + stat.baseValue);

  /// Highest base stat of the six, used to scale stat bars.
  int get highestBaseStat =>
      stats.fold(0, (max, stat) => stat.baseValue > max ? stat.baseValue : max);

  int baseStat(StatKind kind) => stats
      .firstWhere((s) => s.kind == kind, orElse: () => PokemonStat(kind: kind, baseValue: 0))
      .baseValue;
}

@immutable
class PokemonAbility {
  const PokemonAbility({required this.name, required this.isHidden});

  final String name;
  final bool isHidden;
}

enum StatKind {
  hp('hp'),
  attack('attack'),
  defense('defense'),
  specialAttack('special-attack'),
  specialDefense('special-defense'),
  speed('speed');

  const StatKind(this.apiName);

  final String apiName;

  static StatKind? fromApiName(String name) {
    for (final kind in values) {
      if (kind.apiName == name) return kind;
    }
    return null;
  }
}

@immutable
class PokemonStat {
  const PokemonStat({required this.kind, required this.baseValue, this.effort = 0});

  /// Highest possible base stat in the main series.
  static const maxBaseValue = 255;

  final StatKind kind;
  final int baseValue;

  /// Effort values a trainer's Pokémon gains for defeating this one.
  final int effort;
}

/// Version groups (games) in release order, as PokeAPI names them. PokeAPI's
/// own ids aren't chronological (Japan-only Red/Green came last).
const moveGameReleaseOrder = [
  'red-green-japan',
  'red-blue',
  'blue-japan',
  'yellow',
  'gold-silver',
  'crystal',
  'ruby-sapphire',
  'emerald',
  'colosseum',
  'firered-leafgreen',
  'xd',
  'diamond-pearl',
  'platinum',
  'heartgold-soulsilver',
  'black-white',
  'black-2-white-2',
  'x-y',
  'omega-ruby-alpha-sapphire',
  'sun-moon',
  'ultra-sun-ultra-moon',
  'lets-go-pikachu-lets-go-eevee',
  'sword-shield',
  'the-isle-of-armor',
  'the-crown-tundra',
  'brilliant-diamond-shining-pearl',
  'legends-arceus',
  'scarlet-violet',
  'the-teal-mask',
  'the-indigo-disk',
  'legends-za',
  'mega-dimension',
  'champions',
];

/// Learn methods in display order.
enum MoveLearnMethod { levelUp, machine, egg, tutor, other }

@immutable
class PokemonMoveEntry {
  const PokemonMoveEntry({
    required this.name,
    required this.method,
    required this.level,
    this.game = '',
  });

  final String name;
  final MoveLearnMethod method;

  /// Level at which the move is learned. For level-up moves, 0 means it is
  /// learned on evolving; for other methods it is always 0.
  final int level;

  /// Version group slug, e.g. `scarlet-violet`.
  final String game;

  /// Learned the moment it evolves (shown as "Evo." in the games).
  bool get onEvolution => method == MoveLearnMethod.levelUp && level == 0;
}

/// Artwork families shown as filters in the gallery.
enum GallerySource { officialArtwork, home, dreamWorld }

/// One artwork variant, e.g. the shiny HOME render.
@immutable
class GalleryImage {
  const GalleryImage({
    required this.source,
    required this.url,
    this.shiny = false,
    this.female = false,
  });

  final GallerySource source;
  final String url;
  final bool shiny;
  final bool female;

  /// Dream World artwork is vector.
  bool get isSvg => url.toLowerCase().endsWith('.svg');
}
