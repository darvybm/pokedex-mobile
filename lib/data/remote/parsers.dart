import 'package:pokedex/core/failures.dart';
import 'package:pokedex/core/json.dart';
import 'package:pokedex/domain/pokemon.dart';
import 'package:pokedex/domain/pokemon_type.dart';
import 'package:pokedex/domain/species.dart';

/// Pure functions that turn PokeAPI JSON into domain models.
///
/// Any shape mismatch is reported as a [DataFailure] instead of a raw
/// [TypeError], so callers only deal with [AppFailure]s.
abstract final class PokeApiParsers {
  /// Pokémon ids at or above this value are alternate forms (megas,
  /// regional variants...) rather than National Pokédex entries.
  static const firstAlternateFormId = 10000;

  /// `/pokemon?limit=N` -> `{id: name}` for National Pokédex entries only.
  static Map<int, String> catalogIndex(Json json) => _guard('catalog index', () {
    final entries = <int, String>{};
    for (final result in json.objects('results')) {
      final id = idFromResourceUrl(result.string('url'));
      if (id < firstAlternateFormId) entries[id] = result.string('name');
    }
    return entries;
  });

  /// `/type/{name}` -> `{pokemonId: slot}` for every Pokémon of that type.
  static Map<int, int> typeMembers(Json json) => _guard('type members', () {
    final members = <int, int>{};
    for (final entry in json.objects('pokemon')) {
      final id = idFromResourceUrl(entry.object('pokemon').string('url'));
      if (id < firstAlternateFormId) members[id] = entry.integer('slot');
    }
    return members;
  });

  static Pokemon pokemon(Json json) => _guard('pokemon', () {
    final typeEntries = json.objects('types')
      ..sort((a, b) => a.integer('slot').compareTo(b.integer('slot')));

    return Pokemon(
      id: json.integer('id'),
      name: json.string('name'),
      speciesId: idFromResourceUrl(json.object('species').string('url')),
      types: [
        for (final entry in typeEntries) ?PokemonType.fromName(entry.object('type').string('name')),
      ],
      heightDecimetres: json.integer('height'),
      weightHectograms: json.integer('weight'),
      abilities: [
        for (final entry in json.objects('abilities'))
          PokemonAbility(
            name: entry.object('ability').string('name'),
            isHidden: entry.boolean('is_hidden'),
          ),
      ],
      stats: [
        for (final entry in json.objects('stats'))
          if (StatKind.fromApiName(entry.object('stat').string('name')) case final kind?)
            PokemonStat(kind: kind, baseValue: entry.integer('base_stat')),
      ],
      moves: _moves(json.objects('moves')),
    );
  });

  /// Uses each move's most recent version group, then sorts for display.
  static List<PokemonMoveEntry> _moves(List<Json> entries) {
    final moves = <PokemonMoveEntry>[];
    for (final entry in entries) {
      final details = entry.objects('version_group_details');
      if (details.isEmpty) continue;
      final latest = details.reduce((a, b) => _versionGroupId(a) >= _versionGroupId(b) ? a : b);
      moves.add(
        PokemonMoveEntry(
          name: entry.object('move').string('name'),
          method: _learnMethod(latest.object('move_learn_method').string('name')),
          level: latest.integer('level_learned_at'),
        ),
      );
    }
    moves.sort((a, b) {
      final byMethod = a.method.index.compareTo(b.method.index);
      if (byMethod != 0) return byMethod;
      final byLevel = a.level.compareTo(b.level);
      return byLevel != 0 ? byLevel : a.name.compareTo(b.name);
    });
    return moves;
  }

  static int _versionGroupId(Json detail) =>
      idFromResourceUrl(detail.object('version_group').string('url'));

  static MoveLearnMethod _learnMethod(String name) => switch (name) {
    'level-up' => MoveLearnMethod.levelUp,
    'machine' => MoveLearnMethod.machine,
    'egg' => MoveLearnMethod.egg,
    'tutor' => MoveLearnMethod.tutor,
    _ => MoveLearnMethod.other,
  };

  static PokemonSpecies species(Json json, String languageCode) => _guard('species', () {
    final genus = _localized(json.objects('genera'), languageCode, (e) => e.string('genus'));
    final name = _localized(json.objects('names'), languageCode, (e) => e.string('name'));
    final description = _localized(
      json.objects('flavor_text_entries'),
      languageCode,
      (e) => e.string('flavor_text'),
      latest: true,
    );
    final chain = json.objectOrNull('evolution_chain');

    return PokemonSpecies(
      id: json.integer('id'),
      localizedName: name,
      genus: genus,
      description: description == null ? null : cleanFlavorText(description),
      evolutionChainId: chain == null ? null : idFromResourceUrl(chain.string('url')),
      isLegendary: json.boolean('is_legendary'),
      isMythical: json.boolean('is_mythical'),
    );
  });

  /// `/evolution-chain/{id}` -> species ids grouped by stage.
  /// Branching chains (e.g. Eevee) put every sibling in the same stage.
  static List<List<int>> evolutionStages(Json json) => _guard('evolution chain', () {
    final stages = <List<int>>[];
    var current = [json.object('chain')];
    while (current.isNotEmpty) {
      stages.add([
        for (final node in current) idFromResourceUrl(node.object('species').string('url')),
      ]);
      current = [for (final node in current) ...node.objects('evolves_to')];
    }
    return stages;
  });

  static MoveDetails move(Json json, String languageCode) => _guard('move', () {
    final description = _localized(
      json.objects('flavor_text_entries'),
      languageCode,
      (e) => e.string('flavor_text'),
      latest: true,
    );
    return MoveDetails(
      name: json.string('name'),
      localizedName: _localized(json.objects('names'), languageCode, (e) => e.string('name')),
      type: PokemonType.fromName(json.object('type').string('name')),
      damageClass: MoveDamageClass.fromName(
        json.objectOrNull('damage_class')?.stringOrNull('name'),
      ),
      power: json.integerOrNull('power'),
      accuracy: json.integerOrNull('accuracy'),
      pp: json.integerOrNull('pp'),
      description: description == null ? null : cleanFlavorText(description),
    );
  });

  /// Picks the entry in [languageCode], falling back to English.
  /// With [latest], prefers the last matching entry (the newest game).
  static String? _localized(
    List<Json> entries,
    String languageCode,
    String Function(Json entry) read, {
    bool latest = false,
  }) {
    for (final code in {languageCode, 'en'}) {
      final matches = entries.where((e) => e.object('language').string('name') == code);
      if (matches.isNotEmpty) return read(latest ? matches.last : matches.first);
    }
    return null;
  }

  /// Game text contains hard line breaks, form feeds and soft hyphens.
  static String cleanFlavorText(String text) =>
      text.replaceAll('­\n', '').replaceAll(RegExp(r'[\s­]+'), ' ').trim();

  static T _guard<T>(String what, T Function() parse) {
    try {
      return parse();
    } on TypeError catch (error) {
      throw DataFailure('Unexpected $what payload: $error');
    } on FormatException catch (error) {
      throw DataFailure('Unexpected $what payload: ${error.message}');
    }
  }
}
