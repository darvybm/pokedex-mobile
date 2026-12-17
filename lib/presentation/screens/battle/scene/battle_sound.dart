import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import 'package:pokedex/domain/sprites.dart';

/// Short sound effects of the scene, synthesized for the app
/// (`tool/sfx/synth.py`).
enum Sfx {
  hit,
  hitSpecial('hit_special'),
  hitSuper('hit_super'),
  hitWeak('hit_weak'),
  crit,
  whoosh,
  charge,
  statusMove('status_move'),
  status,
  statUp('stat_up'),
  statDown('stat_down'),
  heal,
  ball,
  faint,
  mega,
  win,
  lose,
  vs,
  turn;

  const Sfx([this.file]);

  final String? file;

  String get asset => 'battle/sfx/${file ?? name}.wav';
}

/// Plays Pokémon cries and sound effects during a battle. Cries are downloaded once and kept in
/// the cache; one that isn't available simply doesn't play. The sound mixes
/// with whatever else the phone is playing instead of stopping it.
class BattleSound {
  BattleSound({BaseCacheManager? cache}) : _cache = cache ?? DefaultCacheManager();

  final BaseCacheManager _cache;
  final _players = <AudioPlayer>[];
  final _pools = <Sfx, Future<AudioPool>>{};
  var _next = 0;
  var enabled = true;

  static final _context = AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build();

  /// Downloads the cries ahead of the battle (best effort).
  Future<void> preload(Iterable<int> pokemonIds) => Future.wait([
    for (final id in pokemonIds.toSet())
      _cache.getSingleFile(Sprites.cry(id)).then<void>((_) {}).catchError((Object _) {}),
  ]);

  /// Loads every effect so the first one plays on time.
  Future<void> preloadEffects() => Future.wait([for (final sfx in Sfx.values) _pool(sfx)]);

  Future<AudioPool> _pool(Sfx sfx) => _pools[sfx] ??= AudioPool.create(
    source: AssetSource(sfx.asset),
    maxPlayers: 3,
    audioContext: _context,
  );

  /// Plays a sound effect.
  Future<void> play(Sfx sfx, {double volume = 0.7}) async {
    if (!enabled) return;
    try {
      await (await _pool(sfx)).start(volume: volume);
    } on Object {
      // A missing effect never stops the battle.
    }
  }

  /// Plays [pokemonId]'s cry; slower and lower when it faints.
  Future<void> cry(int pokemonId, {bool fainting = false}) async {
    if (!enabled) return;
    try {
      final File file =
          (await _cache.getFileFromCache(Sprites.cry(pokemonId)))?.file ??
          await _cache.getSingleFile(Sprites.cry(pokemonId)).timeout(const Duration(seconds: 3));
      if (!enabled) return;
      if (_players.length < 2) {
        final player = AudioPlayer();
        await player.setAudioContext(_context);
        _players.add(player);
      }
      final player = _players[_next++ % _players.length];
      await player.stop();
      await player.setPlaybackRate(fainting ? 0.8 : 1);
      await player.play(DeviceFileSource(file.path), volume: 0.6);
    } on Object {
      // No cry for this one; the battle goes on silently.
    }
  }

  Future<void> stop() async {
    for (final player in _players) {
      await player.stop();
    }
  }

  Future<void> dispose() async {
    for (final player in _players) {
      await player.dispose();
    }
    _players.clear();
    for (final pool in _pools.values) {
      try {
        await (await pool).dispose();
      } on Object {
        // Already gone.
      }
    }
    _pools.clear();
  }
}
