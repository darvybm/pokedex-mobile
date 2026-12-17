import 'package:flutter/foundation.dart';

import 'package:pokedex/core/failures.dart';
import 'package:pokedex/core/json.dart';
import 'package:pokedex/domain/encounters.dart';
import 'package:pokedex/domain/evolution.dart';
import 'package:pokedex/domain/game_item.dart';
import 'package:pokedex/domain/pokemon.dart';
import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/domain/pokemon_type.dart';
import 'package:pokedex/domain/species.dart';
import 'package:pokedex/domain/species_stats.dart';

/// Pure functions that turn PokeAPI JSON into domain models.
///
/// Any shape mismatch is reported as a [DataFailure] instead of a raw
/// [TypeError], so callers only deal with [AppFailure]s.
abstract final class PokeApiParsers {
  /// Pokémon ids at or above this value are alternate forms (megas,
  /// regional variants...) rather than National Pokédex entries.
  static const firstAlternateFormId = PokemonSummary.firstAlternateFormId;

  /// `/pokemon?limit=N` -> `{id: name}`, alternate forms included.
  static Map<int, String> catalogIndex(Json json) => _guard('catalog index', () {
    return {
      for (final result in json.objects('results'))
        idFromResourceUrl(result.string('url')): result.string('name'),
    };
  });

  /// `/type/{name}` -> `{pokemonId: slot}` for every Pokémon of that type.
  static Map<int, int> typeMembers(Json json) => _guard('type members', () {
    return {
      for (final entry in json.objects('pokemon'))
        idFromResourceUrl(entry.object('pokemon').string('url')): entry.integer('slot'),
    };
  });

  static Pokemon pokemon(Json json) => _guard('pokemon', () {
    final typeEntries = json.objects('types')
      ..sort((a, b) => a.integer('slot').compareTo(b.integer('slot')));
    final (:moves, games: moveGames) = _moves(json.objects('moves'));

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
            PokemonStat(
              kind: kind,
              baseValue: entry.integer('base_stat'),
              effort: entry.integerOrNull('effort') ?? 0,
            ),
      ],
      moves: moves,
      moveGames: moveGames,
      gallery: _gallery(json.object('sprites').objectOrNull('other')),
      baseExperience: json.integerOrNull('base_experience'),
    );
  });

  static List<GalleryImage> _gallery(Json? other) {
    if (other == null) return const [];
    final official = other.objectOrNull('official-artwork');
    final home = other.objectOrNull('home');
    final dreamWorld = other.objectOrNull('dream_world');
    return [
      for (final (source, sprites, key, shiny, female) in [
        (GallerySource.officialArtwork, official, 'front_default', false, false),
        (GallerySource.officialArtwork, official, 'front_shiny', true, false),
        (GallerySource.home, home, 'front_default', false, false),
        (GallerySource.home, home, 'front_shiny', true, false),
        (GallerySource.home, home, 'front_female', false, true),
        (GallerySource.home, home, 'front_shiny_female', true, true),
        (GallerySource.dreamWorld, dreamWorld, 'front_default', false, false),
        (GallerySource.dreamWorld, dreamWorld, 'front_female', false, true),
      ])
        if (sprites?.stringOrNull(key) case final url?)
          GalleryImage(source: source, url: url, shiny: shiny, female: female),
    ];
  }

  /// Every (move, game) pair, sorted for display, and the games with real
  /// learn data, newest first. Games whose moves only use methods we can't
  /// describe (Pokémon Champions' `train`) are left out.
  static ({List<PokemonMoveEntry> moves, List<String> games}) _moves(List<Json> entries) {
    final moves = <PokemonMoveEntry>[];
    final gameOrder = <String, int>{};
    final described = <String>{};
    for (final entry in entries) {
      final name = entry.object('move').string('name');
      for (final detail in entry.objects('version_group_details')) {
        final game = detail.object('version_group').string('name');
        final method = _learnMethod(detail.object('move_learn_method').string('name'));
        gameOrder[game] = _versionGroupId(detail);
        if (method != MoveLearnMethod.other) described.add(game);
        moves.add(
          PokemonMoveEntry(
            name: name,
            method: method,
            level: method == MoveLearnMethod.levelUp ? detail.integer('level_learned_at') : 0,
            game: game,
          ),
        );
      }
    }
    int rank(String game) {
      final index = moveGameReleaseOrder.indexOf(game);
      return index >= 0 ? index : moveGameReleaseOrder.length + gameOrder[game]!;
    }

    final games = described.toList()..sort((a, b) => rank(b).compareTo(rank(a)));
    moves
      ..removeWhere((m) => !described.contains(m.game))
      ..sort((a, b) {
        final byMethod = a.method.index.compareTo(b.method.index);
        if (byMethod != 0) return byMethod;
        final byLevel = a.level.compareTo(b.level);
        return byLevel != 0 ? byLevel : a.name.compareTo(b.name);
      });
    return (moves: moves, games: games);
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
      isBaby: json.boolean('is_baby'),
      varieties: [
        for (final entry in json.objects('varieties'))
          SpeciesVariety(
            pokemonId: idFromResourceUrl(entry.object('pokemon').string('url')),
            name: entry.object('pokemon').string('name'),
            isDefault: entry.boolean('is_default'),
          ),
      ],
      captureRate: json.integerOrNull('capture_rate'),
      baseHappiness: json.integerOrNull('base_happiness'),
      growthRate: json.objectOrNull('growth_rate')?.string('name'),
      eggGroups: [for (final group in json.objects('egg_groups')) group.string('name')],
      genderRate: json.integerOrNull('gender_rate') ?? -1,
      hatchCounter: json.integerOrNull('hatch_counter'),
      habitat: json.objectOrNull('habitat')?.string('name'),
      color: json.objectOrNull('color')?.string('name'),
      shape: json.objectOrNull('shape')?.string('name'),
      entries: dexEntries(json.objects('flavor_text_entries'), languageCode),
    );
  });

  /// One entry per game, newest first. Games with the same text as the next
  /// newer one (e.g. Red and Blue) are kept apart: the picker lists games.
  static List<DexEntry> dexEntries(List<Json> entries, String languageCode) {
    for (final code in {languageCode, 'en'}) {
      final seen = <String>{};
      final result = <DexEntry>[
        for (final e in entries.reversed)
          if (e.object('language').string('name') == code &&
              e.objectOrNull('version') != null &&
              seen.add(e.object('version').string('name')))
            DexEntry(
              version: e.object('version').string('name'),
              text: cleanFlavorText(e.string('flavor_text')),
            ),
      ];
      if (result.isNotEmpty) return result;
    }
    return const [];
  }

  /// `/evolution-chain/{id}` in depth-first order. Branching chains (e.g. Eevee)
  /// list each evolution right after its parent.
  static EvolutionChain evolutionChain(Json json) => _guard('evolution chain', () {
    final nodes = <EvolutionNode>[];
    void visit(Json link, int depth) {
      final details = link.objects('evolution_details');
      nodes.add(
        EvolutionNode(
          speciesId: idFromResourceUrl(link.object('species').string('url')),
          depth: depth,
          isBaby: link.boolean('is_baby'),
          condition: depth == 0 || details.isEmpty ? null : _evolutionCondition(details.first),
        ),
      );
      for (final next in link.objects('evolves_to')) {
        visit(next, depth + 1);
      }
    }

    visit(json.object('chain'), 0);
    return EvolutionChain(nodes);
  });

  static EvolutionCondition _evolutionCondition(Json detail) {
    String? slug(String key) => detail.objectOrNull(key)?.stringOrNull('name');
    final timeOfDay = detail.stringOrNull('time_of_day');
    return EvolutionCondition(
      trigger: switch (slug('trigger')) {
        'level-up' => EvolutionTrigger.levelUp,
        'use-item' => EvolutionTrigger.useItem,
        'trade' => EvolutionTrigger.trade,
        _ => EvolutionTrigger.other,
      },
      minLevel: detail.integerOrNull('min_level'),
      item: slug('item'),
      heldItem: slug('held_item'),
      knownMove: slug('known_move'),
      needsFriendship:
          detail.integerOrNull('min_happiness') != null ||
          detail.integerOrNull('min_affection') != null,
      timeOfDay: timeOfDay == null || timeOfDay.isEmpty ? null : timeOfDay,
      needsLocation: detail['location'] != null,
    );
  }

  /// `/pokemon/{id}/encounters` -> games grouped when their encounters match,
  /// oldest game first.
  static List<EncounterGroup> encounters(List<Json> entries) => _guard('encounters', () {
    final areasByVersion = <String, List<EncounterArea>>{};
    final versionOrder = <String, int>{};
    for (final entry in entries) {
      final areaSlug = entry.object('location_area').string('name');
      for (final versionDetail in entry.objects('version_details')) {
        final version = versionDetail.object('version');
        final details = versionDetail.objects('encounter_details');
        if (details.isEmpty) continue;
        versionOrder[version.string('name')] = idFromResourceUrl(version.string('url'));
        (areasByVersion[version.string('name')] ??= []).add(
          EncounterArea(
            areaSlug: areaSlug,
            minLevel: details.map((d) => d.integer('min_level')).reduce((a, b) => a < b ? a : b),
            maxLevel: details.map((d) => d.integer('max_level')).reduce((a, b) => a > b ? a : b),
            chance: versionDetail.integer('max_chance'),
            isGift: details.every((d) => d.object('method').string('name').startsWith('gift')),
          ),
        );
      }
    }

    final versions = areasByVersion.keys.toList()
      ..sort((a, b) => versionOrder[a]!.compareTo(versionOrder[b]!));
    final groups = <({List<String> versions, List<EncounterArea> areas})>[];
    for (final version in versions) {
      final areas = areasByVersion[version]!
        ..sort((a, b) {
          final byChance = b.chance.compareTo(a.chance);
          return byChance != 0 ? byChance : a.areaSlug.compareTo(b.areaSlug);
        });
      final same = groups.where((g) => listEquals(g.areas, areas)).firstOrNull;
      if (same != null) {
        same.versions.add(version);
      } else {
        groups.add((versions: [version], areas: areas));
      }
    }
    return [for (final g in groups) EncounterGroup(versions: g.versions, areas: g.areas)];
  });

  static AbilityDetails ability(Json json, String languageCode) => _guard('ability', () {
    final description = _localized(
      json.objects('flavor_text_entries'),
      languageCode,
      (e) => e.string('flavor_text'),
      latest: true,
    );
    return AbilityDetails(
      name: json.string('name'),
      localizedName: _localized(json.objects('names'), languageCode, (e) => e.string('name')),
      description: description == null ? null : cleanFlavorText(description),
    );
  });

  /// Localized display name of any named resource (items, versions...).
  static String? localizedName(Json json, String languageCode) => _guard(
    'names',
    () => _localized(json.objects('names'), languageCode, (e) => e.string('name')),
  );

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
      learnedBy: [
        for (final entry in json.objects('learned_by_pokemon'))
          if (idFromResourceUrl(entry.string('url')) case final id when id < firstAlternateFormId)
            id,
      ],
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
  /// GraphQL `pokemonspecies` -> base stats of each species' default form.
  static Map<int, SpeciesStats> speciesStats(Json json) => _guard('species stats', () {
    if (json['errors'] != null) throw const DataFailure('GraphQL query failed');
    // PokeAPI stat ids 1-6 follow the same order as [StatKind].
    final result = <int, SpeciesStats>{};
    for (final species in json.object('data').objects('species')) {
      final forms = species.objects('pokemons');
      if (forms.isEmpty) continue;
      final stats = <StatKind, int>{
        for (final stat in forms.first.objects('pokemonstats'))
          if (stat.integer('stat_id') case final id when id >= 1 && id <= StatKind.values.length)
            StatKind.values[id - 1]: stat.integer('base_stat'),
      };
      final id = species.integer('id');
      result[id] = SpeciesStats(
        id: id,
        stats: stats,
        isLegendary: species.boolean('is_legendary'),
        isMythical: species.boolean('is_mythical'),
      );
    }
    return result;
  });

  /// GraphQL `item` list -> the items of every [ItemGroup], with names and
  /// descriptions in [languageCode] (English when missing).
  static List<GameItem> items(Json json, String languageCode) => _guard('items', () {
    if (json['errors'] != null) throw const DataFailure('GraphQL query failed');
    final items = <GameItem>[];
    for (final item in json.object('data').objects('item')) {
      final group = ItemGroup.ofCategory(item.integer('item_category_id'));
      if (group == null) continue;

      final names = {
        for (final entry in item.objects('names'))
          entry.object('language').string('name'): entry.string('name'),
      };
      final slug = item.string('name');
      final flavor = [
        for (final key in [if (languageCode == 'es') 'flavor_es', 'flavor_en'])
          ...item.objects(key).map((e) => e.string('flavor_text')),
      ].firstOrNull;
      final effect = item.objects('effect').firstOrNull?.string('short_effect');
      final description = flavor ?? effect;

      final evolutions = <ItemEvolution>{
        for (final key in ['evolutions', 'held_evolutions'])
          for (final evolution in item.objects(key))
            if (evolution.object('pokemonspecy').integerOrNull('evolves_from_species_id')
                case final fromId?)
              (fromId: fromId, toId: evolution.integer('evolved_species_id')),
      };

      final sprites = item.objects('itemsprites').firstOrNull?.objectOrNull('sprites');
      items.add(
        GameItem(
          id: item.integer('id'),
          slug: slug,
          group: group,
          name: names[languageCode] ?? names['en'] ?? _titleCase(slug),
          description: description == null ? null : cleanFlavorText(description),
          spriteUrl: sprites?.stringOrNull('default'),
          evolutions: evolutions.toList(),
        ),
      );
    }
    return items;
  });

  static String _titleCase(String slug) => slug
      .split('-')
      .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');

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
