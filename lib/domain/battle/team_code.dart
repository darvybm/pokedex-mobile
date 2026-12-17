import 'dart:convert';
import 'dart:typed_data';

import 'package:pokedex/domain/battle/battle_set.dart';
import 'package:pokedex/domain/battle/team_code_tables.dart';

/// Engine ids: lowercase letters and digits only (`Solar Power` -> `solarpower`).
abstract final class BattleIds {
  static final _other = RegExp('[^a-z0-9]');

  static String of(String text) => text.toLowerCase().replaceAll(_other, '');
}

/// A team packed into bits with the games' own numbers for every move,
/// ability, item and species, so a whole team fits in about 150 letters.
///
/// Layout (most significant bit first): member count (3), name length in
/// bytes (8) and its UTF-8 bytes, then per member: species number (11) and
/// forme (8); whether the Pokédex id is the species number (1), else the id
/// (15); whether the level is 100 (1), else the level (7); move count (3) and
/// each move (11); ability (9); item (12, 0 for none); nature (5); a mask of
/// the stats with EVs (6), whether they are all multiples of 4 (1), and each
/// one in 6 or 8 bits; a mask of the IVs below 31 (6) and each one (5).
abstract final class TeamCode {
  /// Prefix of a compact code. A new layout or new tables need a new one.
  static const prefix = 'PKDX2:';

  /// The natures in a fixed order.
  static const natures = [
    'Adamant', 'Bashful', 'Bold', 'Brave', 'Calm', 'Careful', 'Docile', //
    'Gentle', 'Hardy', 'Hasty', 'Impish', 'Jolly', 'Lax', 'Lonely', 'Mild',
    'Modest', 'Naive', 'Naughty', 'Quiet', 'Quirky', 'Rash', 'Relaxed',
    'Sassy', 'Serious', 'Timid',
  ];

  static final _moves = _reverse(moveCodes);
  static final _abilities = _reverse(abilityCodes);
  static final _items = _reverse(itemCodes);
  static final _species = _reverse(speciesCodes);

  static Map<int, String> _reverse(Map<String, int> codes) => {
    for (final e in codes.entries) e.value: e.key,
  };

  /// The code for [name] and [members], or null when something in them has
  /// no number (the caller then falls back to the longer format).
  static String? encode(String name, List<(int, BattleSet)> members) {
    final nameBytes = utf8.encode(name);
    if (nameBytes.length > 255 || members.isEmpty || members.length > 7) return null;
    final out = _BitWriter()
      ..write(members.length, 3)
      ..write(nameBytes.length, 8);
    for (final byte in nameBytes) {
      out.write(byte, 8);
    }
    for (final (pokemonId, set) in members) {
      final species = speciesCodes[set.species];
      final ability = abilityCodes[set.ability];
      final item = set.item.isEmpty ? 0 : itemCodes[set.item];
      final nature = natures.indexOf(set.nature);
      final moves = [for (final m in set.moves) moveCodes[m]];
      if (species == null || ability == null || item == null || nature < 0) return null;
      if (moves.contains(null) || moves.length > 7) return null;
      if (pokemonId <= 0 || pokemonId >= 1 << 15) return null;
      if (set.level < 1 || set.level > 127) return null;

      final number = species >> 8;
      out
        ..write(number, 11)
        ..write(species & 0xff, 8)
        ..flag(pokemonId == number);
      if (pokemonId != number) out.write(pokemonId, 15);
      out.flag(set.level == 100);
      if (set.level != 100) out.write(set.level, 7);
      out.write(moves.length, 3);
      for (final move in moves) {
        out.write(move!, 11);
      }
      out
        ..write(ability, 9)
        ..write(item, 12)
        ..write(nature, 5);

      final evs = [for (final s in BattleStat.values) set.evs[s.key] ?? 0];
      final ivs = [for (final s in BattleStat.values) set.ivs[s.key] ?? 31];
      if (evs.any((v) => v < 0 || v > 255) || ivs.any((v) => v < 0 || v > 31)) return null;
      final byFour = evs.every((v) => v % 4 == 0);
      out
        ..write(_mask(evs, (v) => v != 0), 6)
        ..flag(byFour);
      for (final v in evs) {
        if (v != 0) out.write(byFour ? v ~/ 4 : v, byFour ? 6 : 8);
      }
      out.write(_mask(ivs, (v) => v != 31), 6);
      for (final v in ivs) {
        if (v != 31) out.write(v, 5);
      }
    }
    return prefix + base64.encode(out.bytes).replaceAll('=', '');
  }

  /// Reads the part after [prefix]. Throws [FormatException].
  static (String, List<(int, BattleSet)>) decode(String body) {
    final padded = body.padRight((body.length + 3) ~/ 4 * 4, '=');
    final input = _BitReader(base64.decode(padded));
    final count = input.read(3);
    final name = utf8.decode([for (var i = input.read(8); i > 0; i--) input.read(8)]);
    final members = <(int, BattleSet)>[];
    for (var m = 0; m < count; m++) {
      final number = input.read(11);
      final species = _need(_species[number << 8 | input.read(8)]);
      final pokemonId = input.flag() ? number : input.read(15);
      final level = input.flag() ? 100 : input.read(7);
      final moves = [for (var i = input.read(3); i > 0; i--) _need(_moves[input.read(11)])];
      final ability = _need(_abilities[input.read(9)]);
      final itemCode = input.read(12);
      final item = itemCode == 0 ? '' : _need(_items[itemCode]);
      final natureIndex = input.read(5);
      if (natureIndex >= natures.length) throw const FormatException('Unknown nature');

      final evMask = input.read(6);
      final byFour = input.flag();
      final evs = <String, int>{
        for (final (i, s) in BattleStat.values.indexed)
          if (evMask & (1 << (5 - i)) != 0) s.key: byFour ? input.read(6) * 4 : input.read(8),
      };
      final ivMask = input.read(6);
      final ivs = <String, int>{
        for (final (i, s) in BattleStat.values.indexed)
          if (ivMask & (1 << (5 - i)) != 0) s.key: input.read(5),
      };
      members.add((
        pokemonId,
        BattleSet(
          species: species,
          moves: moves,
          ability: ability,
          item: item,
          nature: natures[natureIndex],
          evs: evs,
          ivs: ivs,
          level: level,
        ),
      ));
    }
    return (name, members);
  }

  static int _mask(List<int> values, bool Function(int) test) {
    var mask = 0;
    for (final v in values) {
      mask = mask << 1 | (test(v) ? 1 : 0);
    }
    return mask;
  }

  static String _need(String? value) => value ?? (throw const FormatException('Unknown code'));
}

class _BitWriter {
  final _bytes = <int>[];
  var _current = 0;
  var _used = 0;

  void write(int value, int bits) {
    assert(value >= 0 && value < 1 << bits, '$value does not fit in $bits bits');
    for (var i = bits - 1; i >= 0; i--) {
      _current = _current << 1 | (value >> i & 1);
      if (++_used == 8) {
        _bytes.add(_current);
        _current = 0;
        _used = 0;
      }
    }
  }

  void flag(bool value) => write(value ? 1 : 0, 1);

  Uint8List get bytes => Uint8List.fromList([..._bytes, if (_used > 0) _current << (8 - _used)]);
}

class _BitReader {
  _BitReader(this._bytes);

  final List<int> _bytes;
  var _position = 0;

  int read(int bits) {
    var value = 0;
    for (var i = 0; i < bits; i++) {
      final byte = _position >> 3;
      if (byte >= _bytes.length) throw const FormatException('Code too short');
      value = value << 1 | (_bytes[byte] >> (7 - (_position & 7)) & 1);
      _position++;
    }
    return value;
  }

  bool flag() => read(1) == 1;
}
