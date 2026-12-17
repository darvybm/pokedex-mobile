import 'dart:convert';
import 'dart:io' show gzip;

import 'package:flutter/foundation.dart';

import 'package:pokedex/domain/battle/battle_seed.dart';
import 'package:pokedex/domain/battle/battle_set.dart';
import 'package:pokedex/domain/battle/team_code.dart';

/// A team member as it travels between phones: the Pokédex entry (for the
/// artwork) and the set it battles with.
@immutable
class SharedMember {
  const SharedMember({required this.pokemonId, required this.set});

  final int pokemonId;
  final BattleSet set;

  @override
  bool operator ==(Object other) =>
      other is SharedMember && other.pokemonId == pokemonId && other.set == set;

  @override
  int get hashCode => Object.hash(pokemonId, set);
}

/// A team ready to battle anywhere: the user's own teams and the rivals
/// scanned from another phone. It fits in a QR code ([encode]) and two phones
/// holding the same two teams play exactly the same battle.
@immutable
class SharedTeam {
  SharedTeam({required this.name, required List<SharedMember> members})
    : members = List.unmodifiable([for (final m in members) _normalized(m)]),
      assert(members.isNotEmpty && members.length <= maxMembers);

  static const maxMembers = 6;
  static const maxNameLength = 40;

  /// Prefix of the first, longer code format (gzipped JSON). Codes made
  /// with it are still read; new codes use [TeamCode].
  static const legacyPrefix = 'PKDXB1:';

  final String name;
  final List<SharedMember> members;

  List<int> get pokemonIds => [for (final m in members) m.pokemonId];

  BattleTeam get battleTeam => BattleTeam(name: name, sets: [for (final m in members) m.set]);

  /// Everything that changes the battle, as text. Two teams with the same
  /// canonical text battle identically.
  String get canonical => jsonEncode(_toJson());

  /// The QR and chat payload: the compact [TeamCode], or the longer
  /// format when something in the team has no number in its tables.
  String encode() =>
      TeamCode.encode(name, [for (final m in members) (m.pokemonId, m.set)]) ??
      legacyPrefix + base64Url.encode(gzip.encode(utf8.encode(canonical)));

  /// Finds a team code inside any text, such as a whole chat message that
  /// was copied with the code in it. Null when there is no valid code.
  static SharedTeam? find(String text) {
    for (final match in RegExp(r'PKDXB1:[A-Za-z0-9_\-=]+|PKDX2:[A-Za-z0-9+/]+').allMatches(text)) {
      try {
        return decode(match.group(0)!);
      } on FormatException {
        continue;
      }
    }
    return null;
  }

  /// Reads a code made by [encode]. Throws [FormatException] for anything
  /// else, including codes that don't describe a valid team.
  static SharedTeam decode(String code) {
    final text = code.trim();
    try {
      final String name;
      final List<SharedMember> members;
      if (text.startsWith(TeamCode.prefix)) {
        final (decodedName, decoded) = TeamCode.decode(text.substring(TeamCode.prefix.length));
        name = decodedName.trim();
        members = [for (final (id, set) in decoded) SharedMember(pokemonId: id, set: set)];
      } else if (text.startsWith(legacyPrefix)) {
        final json =
            jsonDecode(
                  utf8.decode(gzip.decode(base64Url.decode(text.substring(legacyPrefix.length)))),
                )
                as Map<String, dynamic>;
        name = (json['n'] as String).trim();
        members = [
          for (final entry in json['m'] as List<dynamic>)
            SharedMember(
              pokemonId: (entry as List<dynamic>)[0] as int,
              set: BattleSet.fromJson(entry[1] as Map<String, dynamic>),
            ),
        ];
      } else {
        throw const FormatException('Not a team code');
      }
      final valid =
          name.isNotEmpty &&
          name.length <= maxNameLength &&
          members.isNotEmpty &&
          members.length <= maxMembers &&
          members.every(
            (m) =>
                m.pokemonId > 0 &&
                m.set.species.isNotEmpty &&
                m.set.moves.isNotEmpty &&
                m.set.moves.length <= BattleSet.maxMoves &&
                m.set.evTotal <= BattleSet.maxEvTotal,
          );
      if (!valid) throw const FormatException('Invalid team');
      return SharedTeam(name: name, members: members);
    } on FormatException {
      rethrow;
    } on Object catch (error) {
      throw FormatException('Unreadable team code: $error');
    }
  }

  Map<String, dynamic> _toJson() => {
    'n': name,
    'm': [
      for (final m in members) [m.pokemonId, m.set.toJson()],
    ],
  };

  /// One way to write each set, so the same team always gives the same
  /// code and battle: engine ids, the nature's own spelling, stats in a
  /// fixed order, and no EVs of 0 or IVs of 31 (the engine's defaults).
  static SharedMember _normalized(SharedMember member) {
    final set = member.set;
    Map<String, int> sorted(Map<String, int> stats, int fallback) => {
      for (final stat in BattleStat.values)
        if (stats[stat.key] case final value? when value != fallback) stat.key: value,
    };
    final nature = TeamCode.natures
        .where((n) => n.toLowerCase() == set.nature.toLowerCase())
        .firstOrNull;
    return SharedMember(
      pokemonId: member.pokemonId,
      set: BattleSet(
        species: set.species,
        moves: [for (final move in set.moves) BattleIds.of(move)],
        ability: BattleIds.of(set.ability),
        item: BattleIds.of(set.item),
        nature: nature ?? set.nature,
        evs: sorted(set.evs, 0),
        ivs: sorted(set.ivs, 31),
        level: set.level,
      ),
    );
  }

  @override
  bool operator ==(Object other) => other is SharedTeam && other.canonical == canonical;

  @override
  int get hashCode => canonical.hashCode;
}

/// Two teams about to battle, in the order the engine gets them. Both phones
/// order the teams the same way (by content, not by who is "me"), so they
/// derive the same seed and see the same battle.
@immutable
class BattleMatch {
  factory BattleMatch(SharedTeam mine, SharedTeam rival, {int round = 0}) {
    final swapped = mine.canonical.compareTo(rival.canonical) > 0;
    return BattleMatch._(
      p1: swapped ? rival : mine,
      p2: swapped ? mine : rival,
      mySide: swapped ? 'p2' : 'p1',
      round: round,
    );
  }

  const BattleMatch._({
    required this.p1,
    required this.p2,
    required this.mySide,
    required this.round,
  });

  final SharedTeam p1;
  final SharedTeam p2;

  /// `p1` or `p2`: the side the user's team plays on.
  final String mySide;

  /// Another battle with the same teams.
  final int round;

  String get rivalSide => mySide == 'p1' ? 'p2' : 'p1';

  SharedTeam side(String side) => side == 'p1' ? p1 : p2;

  SharedTeam get mine => side(mySide);

  SharedTeam get rival => side(rivalSide);

  String get seed => BattleSeed.of(p1.battleTeam, p2.battleTeam, round: round);

  BattleMatch again() => BattleMatch(mine, rival, round: round + 1);

  @override
  bool operator ==(Object other) =>
      other is BattleMatch &&
      other.p1 == p1 &&
      other.p2 == p2 &&
      other.mySide == mySide &&
      other.round == round;

  @override
  int get hashCode => Object.hash(p1, p2, mySide, round);
}
