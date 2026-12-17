import 'dart:async';
import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex/domain/battle/battle_set.dart';
import 'package:pokedex/domain/battle/shared_team.dart';
import 'package:pokedex/domain/battle/team_transfer.dart';
import 'package:pokedex/domain/team.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/battle_providers.dart';
import 'package:pokedex/presentation/providers/data_providers.dart';
import 'package:pokedex/presentation/providers/team_providers.dart';
import 'package:pokedex/presentation/screens/battle/qr_exchange_screen.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/option_sheet.dart';
import 'package:share_plus/share_plus.dart';

/// Ways to send teams out of the app: a short code (one team), the app's
/// own file, or Pokémon Showdown's text format.
abstract final class TeamExportSheet {
  /// Exports [teams]; with one team, the short code is offered too.
  static Future<void> show(BuildContext context, WidgetRef ref, List<Team> teams) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    final ready = [
      for (final team in teams)
        if (team.memberIds.isNotEmpty) team,
    ];
    if (ready.isEmpty) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.teamExportEmpty)));
      return;
    }
    final single = teams.length == 1;
    final choice = await showModalBottomSheet<_Export>(
      context: context,
      isScrollControlled: true,
      builder: (context) => OptionSheet(
        title: single ? l10n.teamExport : l10n.teamExportAll,
        children: [
          if (single)
            SheetOption(
              icon: Icons.short_text_rounded,
              title: l10n.teamExportCode,
              caption: l10n.teamExportCodeHint,
              onTap: () => Navigator.of(context).pop(_Export.code),
            ),
          SheetOption(
            icon: Icons.description_outlined,
            title: l10n.teamExportFile,
            caption: l10n.teamExportFileHint,
            onTap: () => Navigator.of(context).pop(_Export.file),
          ),
          SheetOption(
            icon: Icons.copy_rounded,
            title: l10n.teamExportShowdownCopy,
            caption: l10n.teamExportShowdownHint,
            onTap: () => Navigator.of(context).pop(_Export.showdownCopy),
          ),
          SheetOption(
            icon: Icons.ios_share_rounded,
            title: l10n.teamExportShowdownShare,
            caption: l10n.teamExportShowdownHint,
            onTap: () => Navigator.of(context).pop(_Export.showdownShare),
          ),
        ],
      ),
    );
    if (choice == null || !context.mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;
    try {
      final shared = [for (final team in ready) await _shared(ref, team)];
      switch (choice) {
        case _Export.code:
          final team = shared.single;
          await SharePlus.instance.share(
            ShareParams(
              text: l10n.teamExportMessage(team.name, team.encode()),
              sharePositionOrigin: origin,
            ),
          );
        case _Export.file:
          final file = TeamFile.encode([
            for (final (i, team) in shared.indexed)
              TransferTeam(
                name: team.name,
                color: ready[i].color,
                members: [
                  for (final m in team.members) TransferMember(pokemonId: m.pokemonId, set: m.set),
                ],
              ),
          ]);
          await SharePlus.instance.share(
            ShareParams(
              files: [
                XFile.fromData(
                  utf8.encode(file),
                  mimeType: 'application/json',
                  name: single ? 'dexlab-team.json' : 'dexlab-teams.json',
                ),
              ],
              sharePositionOrigin: origin,
            ),
          );
        case _Export.showdownCopy || _Export.showdownShare:
          final text = await ref.read(battleEngineProvider).exportTeams([
            for (final team in shared) team.battleTeam,
          ], headers: !single);
          if (choice == _Export.showdownCopy) {
            await Clipboard.setData(ClipboardData(text: text));
            messenger.showSnackBar(SnackBar(content: Text(l10n.teamExportCopied)));
          } else {
            await SharePlus.instance.share(ShareParams(text: text, sharePositionOrigin: origin));
          }
      }
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(l10n.shareFailed)));
    }
  }

  /// The team with every member's battle set (saved or suggested).
  static Future<SharedTeam> _shared(WidgetRef ref, Team team) async {
    final subscription = ref.listenManual(sharedTeamProvider(team.id).future, (_, _) {});
    try {
      return await subscription.read();
    } finally {
      subscription.close();
    }
  }
}

enum _Export { code, file, showdownCopy, showdownShare }

/// Where an imported team comes from.
enum TeamImportSource { paste, scan, file }

/// Brings teams in: a pasted code, a file's text or a Showdown team; a
/// scanned QR code; or an opened file. One imported team becomes the team
/// in use; several are added without changing it.
abstract final class TeamImportSheet {
  static Future<void> run(BuildContext context, WidgetRef ref, TeamImportSource source) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    final navigator = Navigator.of(context);
    List<TransferTeam> teams;
    try {
      switch (source) {
        case TeamImportSource.paste:
          final data = await Clipboard.getData(Clipboard.kTextPlain);
          teams = await _read(ref, data?.text ?? '');
        case TeamImportSource.scan:
          final scanned = await navigator.push<SharedTeam>(
            MaterialPageRoute(builder: (_) => const RivalScannerScreen()),
          );
          if (scanned == null) return;
          teams = [_fromShared(scanned)];
        case TeamImportSource.file:
          final file = await FilePicker.pickFile();
          if (file == null) return;
          teams = await _read(ref, utf8.decode(await file.readAsBytes(), allowMalformed: true));
      }
    } on FormatException {
      messenger.showSnackBar(SnackBar(content: Text(l10n.teamImportFailed)));
      return;
    }
    if (teams.isEmpty) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.teamImportNothing)));
      return;
    }
    final saved = await _save(ref, teams, fallbackName: l10n.teamImportedName);
    messenger.showSnackBar(SnackBar(content: Text(l10n.teamImported(saved))));
  }

  /// Teams in any text the app understands: its file, a team code (even
  /// inside a chat message) or Showdown's text format.
  static Future<List<TransferTeam>> _read(WidgetRef ref, String text) async {
    if (text.trim().isEmpty) return const [];
    if (TeamFile.looksLike(text)) return TeamFile.decode(text);
    if (SharedTeam.find(text) case final team?) return [_fromShared(team)];
    final imported = await ref.read(battleEngineProvider).importTeams(text);
    final repository = ref.read(pokemonRepositoryProvider);
    return [
      for (final team in imported)
        TransferTeam(
          name: team.name,
          members: [
            for (final member in team.members)
              TransferMember(
                pokemonId:
                    (await repository.summaryByName(member.pokeApiName))?.id ?? member.number,
                set: member.set,
              ),
          ],
        ),
    ];
  }

  static TransferTeam _fromShared(SharedTeam team) => TransferTeam(
    name: team.name,
    members: [for (final m in team.members) TransferMember(pokemonId: m.pokemonId, set: m.set)],
  );

  /// Adds [teams] and their sets; returns how many were added.
  static Future<int> _save(
    WidgetRef ref,
    List<TransferTeam> teams, {
    required String fallbackName,
  }) async {
    final notifier = ref.read(teamsProvider.notifier);
    final sets = ref.read(battleSetsRepositoryProvider);
    var count = 0;
    for (final (i, team) in teams.indexed) {
      // One of each Pokémon, at most a full team, in order.
      final members = <int, BattleSet?>{};
      for (final member in team.members) {
        if (member.pokemonId <= 0 || members.length == Team.maxSize) continue;
        members.putIfAbsent(member.pokemonId, () => member.set);
      }
      final name = (team.name?.trim().isNotEmpty ?? false) ? team.name!.trim() : fallbackName;
      final id = await notifier.create(
        name: name.length > _maxName ? name.substring(0, _maxName) : name,
        color: team.color ?? TeamColor.values[i % TeamColor.values.length],
        memberIds: members.keys.toList(),
        activate: teams.length == 1,
      );
      for (final MapEntry(key: pokemonId, value: set) in members.entries) {
        if (set != null) await sets.save(id, pokemonId, set);
      }
      count++;
    }
    return count;
  }

  /// Longest team name the editor allows.
  static const _maxName = 30;
}

/// An option with an icon, a title and what it is for.
class SheetOption extends StatelessWidget {
  const SheetOption({
    super.key,
    required this.icon,
    required this.title,
    required this.caption,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String caption;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => OptionTile(
    leading: Icon(icon, color: PopColors.ink),
    selected: false,
    onTap: onTap,
    label: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        Text(
          caption,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: PopColors.subtle,
          ),
        ),
      ],
    ),
  );
}
