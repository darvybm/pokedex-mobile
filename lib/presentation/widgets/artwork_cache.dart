import 'package:flutter_cache_manager/flutter_cache_manager.dart';

/// Disk cache for Pokémon artwork and item icons.
///
/// The default cache keeps 200 files and downloads 10 at a time in arrival
/// order. A fast scroll through the Pokédex queues every card it passes, so
/// the cards it stops on wait, and images past the 200th are evicted and
/// downloaded again. This one holds the whole Pokédex and runs more
/// downloads in parallel.
abstract final class ArtworkCache {
  static final CacheManager instance = CacheManager(
    Config(
      'pokemonArtwork',
      stalePeriod: const Duration(days: 90),
      maxNrOfCacheObjects: 4000,
      fileService: HttpFileService()..concurrentFetches = 24,
    ),
  );
}
