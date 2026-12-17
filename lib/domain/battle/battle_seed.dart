import 'dart:convert';

import 'package:pokedex/domain/battle/battle_set.dart';

/// Seeds for the engine's random numbers. The same two teams always give the
/// same seed, so two phones that swap teams simulate the same battle.
abstract final class BattleSeed {
  /// A Showdown "sodium" seed (64 hex digits) from both teams' contents.
  static String of(BattleTeam p1, BattleTeam p2, {int round = 0}) {
    final text = jsonEncode([p1.toJson(), p2.toJson(), round]);
    return 'sodium,${hex(text)}';
  }

  /// 64 hex digits from eight FNV-1a passes with different offsets. Not
  /// cryptographic; it only has to spread similar inputs far apart.
  static String hex(String text) {
    final bytes = utf8.encode(text);
    final buffer = StringBuffer();
    for (var pass = 0; pass < 8; pass++) {
      var hash = 0x811c9dc5 ^ (pass * 0x9e3779b9 & 0xffffffff);
      for (final byte in bytes) {
        hash ^= byte;
        hash = (hash * 0x01000193) & 0xffffffff;
      }
      buffer.write(hash.toRadixString(16).padLeft(8, '0'));
    }
    return buffer.toString();
  }
}
