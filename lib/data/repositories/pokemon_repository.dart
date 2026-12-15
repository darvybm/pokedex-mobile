import 'dart:convert';

import 'package:pokedex/core/failures.dart';
import 'package:pokedex/core/json.dart';
import 'package:pokedex/data/local/cache_dao.dart';
import 'package:pokedex/data/local/catalog_dao.dart';
import 'package:pokedex/data/remote/parsers.dart';
import 'package:pokedex/data/remote/poke_api_client.dart';
import 'package:pokedex/domain/pokemon.dart';
import 'package:pokedex/domain/pokemon_query.dart';
import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/domain/pokemon_type.dart';
import 'package:pokedex/domain/species.dart';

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

  /// Picks the same Pokémon for everyone on a given calendar day, without
  /// storing anything. Consecutive days are spread across the Pokédex.
  Future<PokemonSummary> dailyPokemon(DateTime date) async {
    final total = await _catalog.count();
    if (total == 0) throw const DataFailure('Catalog is empty');
    final day =
        DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay;
    final entry = await _catalog.atIndex((day * 7919) % total);
    return entry!;
  }

  // ---------------------------------------------------------------------------
  // On-demand data
  // ---------------------------------------------------------------------------

  Future<Pokemon> pokemon(int id) async => PokeApiParsers.pokemon(await _cachedJson('pokemon/$id'));

  Future<PokemonSpecies> species(int speciesId, String languageCode) async =>
      PokeApiParsers.species(await _cachedJson('pokemon-species/$speciesId'), languageCode);

  /// Evolution stages as catalog entries, e.g. `[[Bulbasaur], [Ivysaur], [Venusaur]]`.
  Future<List<List<PokemonSummary>>> evolutionStages(int chainId) async {
    final stages = PokeApiParsers.evolutionStages(await _cachedJson('evolution-chain/$chainId'));
    final summaries = await _catalog.byIds(stages.expand((ids) => ids));
    return [
      for (final ids in stages) [for (final id in ids) ?summaries[id]],
    ].where((stage) => stage.isNotEmpty).toList();
  }

  Future<MoveDetails> move(String name, String languageCode) async =>
      PokeApiParsers.move(await _cachedJson('move/$name'), languageCode);

  Future<Json> _cachedJson(String path) async {
    final cached = await _cache.read(path);
    if (cached != null && _now().difference(cached.fetchedAt) <= responseMaxAge) {
      return _decode(cached.body);
    }

    try {
      final body = await _api.get(path);
      final json = _decode(body);
      await _cache.write(path, body, _now());
      return json;
    } on NetworkFailure {
      if (cached != null) return _decode(cached.body);
      rethrow;
    } on ServerFailure {
      if (cached != null) return _decode(cached.body);
      rethrow;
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
}
