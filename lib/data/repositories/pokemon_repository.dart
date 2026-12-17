import 'dart:convert';

import 'package:pokedex/core/failures.dart';
import 'package:pokedex/core/json.dart';
import 'package:pokedex/data/local/cache_dao.dart';
import 'package:pokedex/data/local/catalog_dao.dart';
import 'package:pokedex/data/remote/parsers.dart';
import 'package:pokedex/data/remote/poke_api_client.dart';
import 'package:pokedex/domain/encounters.dart';
import 'package:pokedex/domain/evolution.dart';
import 'package:pokedex/domain/game_item.dart';
import 'package:pokedex/domain/pokemon.dart';
import 'package:pokedex/domain/pokemon_query.dart';
import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/domain/pokemon_type.dart';
import 'package:pokedex/domain/species.dart';
import 'package:pokedex/domain/species_stats.dart';

/// Single source of Pokémon data for the app.
///
/// - The catalog (every National Pokédex entry with its types) is synced once
///   into SQLite with 19 requests, then refreshed monthly. Listing, search,
///   type filters and pagination run locally against it.
/// - Details, species, evolution chains and moves are fetched on demand and
///   cached as raw JSON. Reads are cache-first; if a refresh fails, the stale
///   copy is served so the app keeps working offline.
class PokemonRepository {
  PokemonRepository({
    required this._api,
    required this._catalog,
    required this._cache,
    DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now;

  static const catalogMaxAge = Duration(days: 30);
  static const responseMaxAge = Duration(days: 30);
  static const _catalogSyncedAtKey = 'catalog_synced_at';

  /// Large enough to return the whole National Pokédex in one page.
  static const _catalogIndexLimit = 100000;

  final PokeApiClient _api;
  final CatalogDao _catalog;
  final CacheDao _cache;
  final DateTime Function() _now;

  Future<void>? _syncInFlight;

  // ---------------------------------------------------------------------------
  // Catalog
  // ---------------------------------------------------------------------------

  /// Makes sure the local catalog exists. Syncs on first launch and when it is
  /// older than [catalogMaxAge]; a failed refresh keeps the existing catalog.
  Future<void> ensureCatalog() async {
    final hasCatalog = await _catalog.count() > 0;
    if (hasCatalog && !await _isCatalogStale()) return;

    try {
      await (_syncInFlight ??= _syncCatalog().whenComplete(() => _syncInFlight = null));
    } on AppFailure {
      if (!hasCatalog) rethrow;
    }
  }

  Future<bool> _isCatalogStale() async {
    final raw = await _cache.metadata(_catalogSyncedAtKey);
    final syncedAt = raw == null ? null : DateTime.tryParse(raw);
    return syncedAt == null || _now().difference(syncedAt) > catalogMaxAge;
  }

  Future<void> _syncCatalog() async {
    final responses = await Future.wait([
      _api.get('pokemon?limit=$_catalogIndexLimit'),
      for (final type in PokemonType.values) _api.get('type/${type.name}'),
    ]);

    final index = PokeApiParsers.catalogIndex(_decode(responses.first));
    final slotsById = <int, Map<int, PokemonType>>{};
    for (final (i, type) in PokemonType.values.indexed) {
      final members = PokeApiParsers.typeMembers(_decode(responses[i + 1]));
      for (final MapEntry(key: id, value: slot) in members.entries) {
        (slotsById[id] ??= {})[slot] = type;
      }
    }

    await _catalog.replaceAll([
      for (final MapEntry(key: id, value: name) in index.entries)
        PokemonSummary(
          id: id,
          name: name,
          types: [
            for (final slot in (slotsById[id]?.keys.toList() ?? <int>[])..sort())
              slotsById[id]![slot]!,
          ],
        ),
    ]);
    await _cache.setMetadata(_catalogSyncedAtKey, _now().toIso8601String());
  }

  Future<List<PokemonSummary>> page(
    PokemonQuery query, {
    required int limit,
    required int offset,
  }) => _catalog.page(query, limit: limit, offset: offset);

  Future<PokemonSummary?> summary(int id) => _catalog.byId(id);

  /// The catalog entry or form with this API name, if synced.
  Future<PokemonSummary?> summaryByName(String name) => _catalog.byName(name);

  Future<int> countMatching(PokemonQuery query) => _catalog.countMatching(query);

  /// Every catalog entry from [firstId] to [lastId], e.g. one region.
  Future<List<PokemonSummary>> range(int firstId, int lastId) => _catalog.range(firstId, lastId);

  /// Picks the same Pokémon for everyone on a given calendar day, without
  /// storing anything. Consecutive days are spread across the Pokédex.
  /// A different [salt] gives a different daily pick, e.g. for the gallery.
  Future<PokemonSummary> dailyPokemon(DateTime date, {int salt = 0}) async {
    final total = await _catalog.count();
    if (total == 0) throw const DataFailure('Catalog is empty');
    final day =
        DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay;
    final entry = await _catalog.atIndex((day * 7919 + salt * 104729) % total);
    return entry!;
  }

  // ---------------------------------------------------------------------------
  // On-demand data
  // ---------------------------------------------------------------------------

  Future<Pokemon> pokemon(int id) async => PokeApiParsers.pokemon(await _cachedJson('pokemon/$id'));

  Future<PokemonSpecies> species(int speciesId, String languageCode) async =>
      PokeApiParsers.species(await _cachedJson('pokemon-species/$speciesId'), languageCode);

  /// The evolution chain, with the catalog entry of every species in it.
  Future<({EvolutionChain chain, Map<int, PokemonSummary> species})> evolutionChain(
    int chainId,
  ) async {
    final chain = PokeApiParsers.evolutionChain(await _cachedJson('evolution-chain/$chainId'));
    final species = await _catalog.byIds(chain.nodes.map((n) => n.speciesId));
    return (chain: chain, species: species);
  }

  Future<MoveDetails> move(String name, String languageCode) async =>
      PokeApiParsers.move(await _cachedJson('move/$name'), languageCode);

  Future<AbilityDetails> ability(String name, String languageCode) async =>
      PokeApiParsers.ability(await _cachedJson('ability/$name'), languageCode);

  Future<List<EncounterGroup>> encounters(int pokemonId) async {
    final list = _decodeList(await _cachedBody('pokemon/$pokemonId/encounters'));
    return PokeApiParsers.encounters(list);
  }

  /// Localized name of an item, e.g. `thunder-stone` -> "Piedra Trueno".
  Future<String?> itemName(String slug, String languageCode) async =>
      PokeApiParsers.localizedName(await _cachedJson('item/$slug'), languageCode);

  /// Entries for [ids], in the same order. Regional and other alternate
  /// forms are not in the catalog, so their entry is built from the
  /// Pokémon's own (cached) data. Ids that cannot be loaded are skipped.
  Future<List<PokemonSummary>> summaries(List<int> ids) async {
    final found = await _catalog.byIds(ids);
    final missing = ids.where((id) => !found.containsKey(id)).toSet();
    final forms = <int, PokemonSummary>{};
    await Future.wait([
      for (final id in missing)
        _formSummary(id).then((summary) {
          if (summary != null) forms[id] = summary;
        }),
    ]);
    return [for (final id in ids) ?(found[id] ?? forms[id])];
  }

  Future<PokemonSummary?> _formSummary(int id) async {
    try {
      final p = await pokemon(id);
      return PokemonSummary(id: p.id, name: p.name, types: p.types);
    } on AppFailure {
      return null;
    }
  }

  Future<int> catalogCount() => _catalog.count();

  Future<List<PokemonSummary>> allSummaries() => _catalog.all();

  /// Base stats and rarity for the whole Pokédex in one GraphQL request,
  /// cached like any other response.
  Future<Map<int, SpeciesStats>> speciesStats() async {
    final body = await _cachedBody(
      'graphql/species-stats-v1',
      fetch: () => _api.graphql(_speciesStatsQuery),
    );
    return PokeApiParsers.speciesStats(_decode(body));
  }

  /// Evolution items, berries and held items, with names and descriptions
  /// in English and Spanish, in one GraphQL request.
  Future<List<GameItem>> items(String languageCode) async {
    final body = await _cachedBody('graphql/items-v1', fetch: () => _api.graphql(_itemsQuery));
    return PokeApiParsers.items(_decode(body), languageCode);
  }

  static final _itemsQuery =
      '''
    query {
      item(where: {item_category_id: {_in: [${ItemGroup.allCategoryIds.join(', ')}]}},
           order_by: {id: asc}) {
        id
        name
        item_category_id
        names: itemnames(where: {language: {name: {_in: ["en", "es"]}}}) {
          name
          language { name }
        }
        flavor_es: itemflavortexts(where: {language: {name: {_eq: "es"}}},
                                   order_by: {version_group_id: desc}, limit: 1) { flavor_text }
        flavor_en: itemflavortexts(where: {language: {name: {_eq: "en"}}},
                                   order_by: {version_group_id: desc}, limit: 1) { flavor_text }
        effect: itemeffecttexts(where: {language: {name: {_eq: "en"}}}) { short_effect }
        evolutions: pokemonevolutions {
          evolved_species_id
          pokemonspecy { evolves_from_species_id }
        }
        held_evolutions: PokemonevolutionsByHeldItemId {
          evolved_species_id
          pokemonspecy { evolves_from_species_id }
        }
        itemsprites { sprites }
      }
    }''';

  static const _speciesStatsQuery = '''
    query {
      species: pokemonspecies(order_by: {id: asc}) {
        id
        is_legendary
        is_mythical
        pokemons(where: {is_default: {_eq: true}}) {
          pokemonstats { base_stat stat_id }
        }
      }
    }''';

  Future<Json> _cachedJson(String path) async => _decode(await _cachedBody(path));

  /// Cache-first read of [path]. [fetch] overrides the REST request, for
  /// responses that come from elsewhere but are cached the same way.
  Future<String> _cachedBody(String path, {Future<String> Function()? fetch}) async {
    final cached = await _cache.read(path);
    if (cached != null && _now().difference(cached.fetchedAt) <= responseMaxAge) {
      return cached.body;
    }

    try {
      final body = await (fetch?.call() ?? _api.get(path));
      // Validate before caching so a bad payload is never stored.
      jsonDecode(body);
      await _cache.write(path, body, _now());
      return body;
    } on NetworkFailure {
      if (cached != null) return cached.body;
      rethrow;
    } on ServerFailure {
      if (cached != null) return cached.body;
      rethrow;
    } on FormatException catch (error) {
      throw DataFailure('Invalid JSON: ${error.message}');
    }
  }

  static Json _decode(String body) {
    try {
      return jsonDecode(body) as Json;
    } on FormatException catch (error) {
      throw DataFailure('Invalid JSON: ${error.message}');
    } on TypeError {
      throw const DataFailure('Expected a JSON object');
    }
  }

  static List<Json> _decodeList(String body) {
    try {
      return (jsonDecode(body) as List<dynamic>).cast<Json>();
    } on FormatException catch (error) {
      throw DataFailure('Invalid JSON: ${error.message}');
    } on TypeError {
      throw const DataFailure('Expected a JSON array');
    }
  }
}
