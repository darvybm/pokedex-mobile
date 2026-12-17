import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/data/local/cache_dao.dart';
import 'package:pokedex/data/repositories/pokemon_repository.dart';
import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/domain/pokemon_type.dart';
import 'package:pokedex/presentation/providers/data_providers.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/presentation/widgets/artwork_cache.dart';

/// The Pokémon whose pages spin past in the launch bumper, in order. Their
/// artwork ships with the app (`assets/bumper/<id>.webp`), so the bumper
/// never waits for the network.
const bumperPokemon = [
  PokemonSummary(id: 4, name: 'charmander', types: [PokemonType.fire]),
  PokemonSummary(id: 1, name: 'bulbasaur', types: [PokemonType.grass, PokemonType.poison]),
  PokemonSummary(id: 26, name: 'raichu', types: [PokemonType.electric]),
  PokemonSummary(id: 2, name: 'ivysaur', types: [PokemonType.grass, PokemonType.poison]),
  PokemonSummary(id: 25, name: 'pikachu', types: [PokemonType.electric]),
  PokemonSummary(id: 3, name: 'venusaur', types: [PokemonType.grass, PokemonType.poison]),
  PokemonSummary(id: 6, name: 'charizard', types: [PokemonType.fire, PokemonType.flying]),
  PokemonSummary(id: 172, name: 'pichu', types: [PokemonType.electric]),
  PokemonSummary(id: 5, name: 'charmeleon', types: [PokemonType.fire]),
];

ImageProvider bumperArt(int id) => AssetImage('assets/bumper/$id.webp');

/// The Pokémon of the day and the picture both the bumper and Home show.
class DailyPick {
  const DailyPick(this.pokemon, this.art);

  final PokemonSummary pokemon;
  final ImageProvider art;
}

/// The Pokémon of the day, settled before the bumper starts.
///
/// The catalog's pick is used when its artwork is already on the phone
/// (it is downloaded the day before, see [prefetchTomorrowsDaily]).
/// Otherwise one of the bundled Pokémon stands in. Whichever it is, it is
/// saved for the rest of the day, so the bumper and Home never disagree.
final dailyPickProvider = FutureProvider<DailyPick>((ref) async {
  final repository = ref.watch(pokemonRepositoryProvider);
  final metadata = CacheDao(ref.watch(appDatabaseProvider).db);
  final now = DateTime.now();
  final today = _dayKey(now);
  try {
    final saved = await metadata.metadata(_pickKey);
    if (saved != null && saved.startsWith('$today:')) {
      final id = int.tryParse(saved.substring(today.length + 1));
      final pick = id == null ? null : await _pickFor(repository, id);
      if (pick != null) return pick;
    }
    final daily = await repository.dailyPokemon(now);
    final cached = await ArtworkCache.instance.getFileFromCache(daily.artworkUrl);
    if (cached != null && cached.file.existsSync()) {
      await metadata.setMetadata(_pickKey, '$today:${daily.id}');
      return DailyPick(daily, FileImage(cached.file));
    }
  } on Object {
    // No catalog yet, or the database failed: a bundled Pokémon stands in.
  }
  final day =
      DateTime.utc(now.year, now.month, now.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;
  final local = bumperPokemon[day % bumperPokemon.length];
  try {
    await metadata.setMetadata(_pickKey, '$today:${local.id}');
  } on Object {
    // Only consistency within the day is lost.
  }
  return DailyPick(local, bumperArt(local.id));
});

/// Whether the app was already opened today: the bumper then plays its
/// short version.
final bumperQuickProvider = FutureProvider<bool>((ref) async {
  final metadata = CacheDao(ref.watch(appDatabaseProvider).db);
  final today = _dayKey(DateTime.now());
  try {
    final last = await metadata.metadata(_bumperDayKey);
    await metadata.setMetadata(_bumperDayKey, today);
    return last == today;
  } on Object {
    return false;
  }
});

/// Downloads tomorrow's Pokémon of the day, so tomorrow's bumper can land
/// on it without the network.
Future<void> prefetchTomorrowsDaily(Ref ref) async {
  try {
    await ref.read(catalogProvider.future);
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    final daily = await ref.read(pokemonRepositoryProvider).dailyPokemon(tomorrow);
    if (await ArtworkCache.instance.getFileFromCache(daily.artworkUrl) != null) return;
    await ArtworkCache.instance.downloadFile(daily.artworkUrl);
  } on Object {
    // Tomorrow falls back to a bundled Pokémon.
  }
}

/// Runs [prefetchTomorrowsDaily] once.
final dailyPrefetchProvider = FutureProvider<void>(prefetchTomorrowsDaily);

Future<DailyPick?> _pickFor(PokemonRepository repository, int id) async {
  for (final local in bumperPokemon) {
    if (local.id == id) return DailyPick(local, bumperArt(id));
  }
  final summary = (await repository.summaries([id])).firstOrNull;
  if (summary == null) return null;
  final cached = await ArtworkCache.instance.getFileFromCache(summary.artworkUrl);
  return DailyPick(
    summary,
    cached != null && cached.file.existsSync()
        ? FileImage(cached.file)
        : CachedNetworkImageProvider(summary.artworkUrl, cacheManager: ArtworkCache.instance),
  );
}

String _dayKey(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

const _pickKey = 'daily_pick';
const _bumperDayKey = 'bumper_day';
