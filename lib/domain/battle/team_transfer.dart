import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:pokedex/domain/battle/battle_set.dart';
import 'package:pokedex/domain/team.dart';

/// A team member on its way in or out of the app. [set] is null when the
/// source had no set for it (the app then suggests one).
@immutable
class TransferMember {
  const TransferMember({required this.pokemonId, this.set});

  final int pokemonId;
  final BattleSet? set;
}

/// A team on its way in or out of the app. [name] is null when the source
/// had none (a pasted Showdown team).
@immutable
class TransferTeam {
  const TransferTeam({required this.name, required this.members, this.color});

  final String? name;
  final TeamColor? color;
  final List<TransferMember> members;
}

/// The app's own file of teams: every team with its color, members and
/// battle sets, as JSON. Made to move teams between phones or keep a backup.
abstract final class TeamFile {
  static const format = 'pokedex-teams';
  static const version = 1;

  static String encode(List<TransferTeam> teams) => const JsonEncoder.withIndent('  ').convert({
    'format': format,
    'version': version,
    'teams': [
      for (final team in teams)
        {
          'name': team.name,
          if (team.color != null) 'color': team.color!.name,
          'members': [
            for (final member in team.members)
              {'pokemonId': member.pokemonId, if (member.set != null) 'set': member.set!.toJson()},
          ],
        },
    ],
  });

  /// Whether [text] looks like one of these files (rather than a code or
  /// Showdown text).
  static bool looksLike(String text) => text.trimLeft().startsWith('{');

  /// Reads a file made by [encode]. Throws [FormatException].
  static List<TransferTeam> decode(String text) {
    try {
      final json = jsonDecode(text) as Map<String, dynamic>;
      if (json['format'] != format) throw const FormatException('Not a Pokédex teams file');
      if ((json['version'] as int? ?? 0) > version) {
        throw const FormatException('Made by a newer version of the app');
      }
      return [
        for (final team in json['teams'] as List<dynamic>)
          TransferTeam(
            name: ((team as Map<String, dynamic>)['name'] as String?)?.trim(),
            color: switch (team['color']) {
              final String name => TeamColor.fromName(name),
              _ => null,
            },
            members: [
              for (final member in team['members'] as List<dynamic>? ?? const [])
                TransferMember(
                  pokemonId: (member as Map<String, dynamic>)['pokemonId'] as int,
                  set: switch (member['set']) {
                    final Map<String, dynamic> set => BattleSet.fromJson(set),
                    _ => null,
                  },
                ),
            ],
          ),
      ];
    } on FormatException {
      rethrow;
    } on Object catch (error) {
      throw FormatException('Unreadable teams file: $error');
    }
  }
}

/// A team read from Showdown's text format by the engine, before its
/// species are matched to the app's Pokémon.
@immutable
class ImportedTeam {
  const ImportedTeam({required this.name, required this.members});

  factory ImportedTeam.fromJson(Map<String, dynamic> json) => ImportedTeam(
    name: json['name'] as String?,
    members: [
      for (final m in json['members'] as List<dynamic>)
        (
          number: (m as Map<String, dynamic>)['number'] as int,
          pokeApiName: m['pokeApiName'] as String,
          set: switch (m['set']) {
            final Map<String, dynamic> set => BattleSet.fromJson(set),
            _ => null,
          },
        ),
    ],
  );

  final String? name;

  /// National Pokédex number, PokeAPI name of the form, and the set.
  final List<({int number, String pokeApiName, BattleSet? set})> members;
}
