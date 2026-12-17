import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/domain/pokemon_type.dart';
import 'package:pokedex/domain/species_stats.dart';
import 'package:pokedex/domain/sprites.dart';
import 'package:pokedex/domain/team.dart';
import 'package:pokedex/domain/team_builder.dart';
import 'package:pokedex/presentation/formatters.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/data_providers.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/presentation/providers/team_providers.dart';
import 'package:pokedex/presentation/screens/pokemon_picker_screen.dart';
import 'package:pokedex/presentation/screens/teams/team_editor_sheet.dart';
import 'package:pokedex/presentation/screens/teams/team_transfer_sheets.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/option_sheet.dart';
import 'package:pokedex/presentation/widgets/pokeball_loader.dart';
import 'package:pokedex/presentation/widgets/pokemon_artwork.dart';
import 'package:pokedex/presentation/widgets/pop.dart';

enum _Create { manual, paste, scan, file, random, around, type }

/// Every way to start a team: by hand, brought in (a code, a QR code or a
/// file), or built by the app (at random, around a Pokémon or of a type).
abstract final class TeamCreateSheet {
  static Future<void> show(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final choice = await showModalBottomSheet<_Create>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        void pick(_Create choice) => Navigator.of(context).pop(choice);
        return OptionSheet(
          title: l10n.teamCreateTitle,
          children: [
            SheetOption(
              icon: Icons.edit_outlined,
              title: l10n.teamCreateManual,
              caption: l10n.teamCreateManualHint,
              onTap: () => pick(_Create.manual),
            ),
            _Section(l10n.teamCreateBring),
            SheetOption(
              icon: Icons.content_paste_rounded,
              title: l10n.teamImportPaste,
              caption: l10n.teamImportPasteHint,
              onTap: () => pick(_Create.paste),
            ),
            SheetOption(
              icon: Icons.qr_code_scanner_rounded,
              title: l10n.teamImportScan,
              caption: l10n.teamImportScanHint,
              onTap: () => pick(_Create.scan),
            ),
            SheetOption(
              icon: Icons.folder_open_rounded,
              title: l10n.teamImportFile,
              caption: l10n.teamImportFileHint,
              onTap: () => pick(_Create.file),
            ),
            _Section(l10n.teamCreateGenerate),
            SheetOption(
              icon: Icons.shuffle_rounded,
              title: l10n.teamGenerateRandom,
              caption: l10n.teamGenerateRandomHint,
              onTap: () => pick(_Create.random),
            ),
            SheetOption(
              icon: Icons.hub_outlined,
              title: l10n.teamGenerateAround,
              caption: l10n.teamGenerateAroundHint,
              onTap: () => pick(_Create.around),
            ),
            SheetOption(
              icon: Icons.category_outlined,
              title: l10n.teamGenerateType,
              caption: l10n.teamGenerateTypeHint,
              onTap: () => pick(_Create.type),
            ),
          ],
        );
      },
    );
    if (choice == null || !context.mounted) return;
    switch (choice) {
      case _Create.manual:
        await TeamEditorSheet.create(context);
      case _Create.paste:
        await TeamImportSheet.run(context, ref, TeamImportSource.paste);
      case _Create.scan:
        await TeamImportSheet.run(context, ref, TeamImportSource.scan);
      case _Create.file:
        await TeamImportSheet.run(context, ref, TeamImportSource.file);
      case _Create.random:
        await _GeneratedTeamSheet.show(
          context,
          name: l10n.teamGenerateRandomName,
          build: (builder) => builder.random(),
        );
      case _Create.around:
        final first = await PokemonPickerScreen.pick(context, title: l10n.teamGenerateAroundPick);
        if (first == null || !context.mounted) return;
        await _GeneratedTeamSheet.show(
          context,
          name: l10n.teamGenerateAroundName(Formatters.displayName(first.name)),
          build: (builder) => builder.around(first),
        );
      case _Create.type:
        final type = await _TypePicker.show(context);
        if (type == null || !context.mounted) return;
        await _GeneratedTeamSheet.show(
          context,
          name: l10n.teamGenerateTypeName(l10n.typeName(type)),
          build: (builder) => builder.ofType(type),
          type: type,
        );
    }
  }
}

/// A small heading between groups of options.
class _Section extends StatelessWidget {
  const _Section(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
    child: Text(
      text,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: PopColors.subtle),
    ),
  );
}

/// The eighteen types to build a themed team from.
class _TypePicker extends StatelessWidget {
  const _TypePicker();

  static Future<PokemonType?> show(BuildContext context) => showModalBottomSheet<PokemonType>(
    context: context,
    isScrollControlled: true,
    builder: (_) => const _TypePicker(),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.teamGenerateTypePick,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 14),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 2.3,
              children: [
                for (final type in PokemonType.values)
                  Material(
                    color: type.softColor,
                    borderRadius: BorderRadius.circular(16),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => Navigator.of(context).pop(type),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Row(
                          children: [
                            TypeIcon(type: type, size: 26),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                l10n.typeName(type),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: PopColors.ink,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A team the app built, to keep or roll again.
class _GeneratedTeamSheet extends ConsumerStatefulWidget {
  const _GeneratedTeamSheet({required this.name, required this.build, this.type});

  final String name;
  final List<PokemonSummary> Function(TeamBuilder builder) build;

  /// The theme of a team of one type.
  final PokemonType? type;

  static Future<void> show(
    BuildContext context, {
    required String name,
    required List<PokemonSummary> Function(TeamBuilder builder) build,
    PokemonType? type,
  }) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _GeneratedTeamSheet(name: name, build: build, type: type),
  );

  @override
  ConsumerState<_GeneratedTeamSheet> createState() => _GeneratedTeamSheetState();
}

class _GeneratedTeamSheetState extends ConsumerState<_GeneratedTeamSheet> {
  TeamBuilder? _builder;
  List<PokemonSummary>? _team;
  var _failed = false;
  var _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      await ref.read(catalogProvider.future);
      final catalog = await ref.read(pokemonRepositoryProvider).allSummaries();
      Map<int, SpeciesStats>? stats;
      try {
        stats = await ref.read(speciesStatsProvider.future);
      } on Object {
        stats = null; // Still builds, from the whole Pokédex.
      }
      final builder = TeamBuilder(catalog, stats: stats);
      if (!mounted) return;
      setState(() {
        _builder = builder;
        _team = widget.build(builder);
      });
    } on Object {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _again() {
    if (_builder case final builder?) setState(() => _team = widget.build(builder));
  }

  Future<void> _create() async {
    final team = _team;
    if (team == null || team.isEmpty || _saving) return;
    setState(() => _saving = true);
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    final navigator = Navigator.of(context);
    final name = widget.name.length > 30 ? widget.name.substring(0, 30) : widget.name;
    await ref
        .read(teamsProvider.notifier)
        .create(
          name: name,
          color: TeamColor.values[math.Random().nextInt(TeamColor.values.length)],
          memberIds: [for (final p in team) p.id],
        );
    navigator.pop();
    messenger.showSnackBar(SnackBar(content: Text(l10n.teamGenerateCreated(name))));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final team = _team;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (widget.type case final type?) ...[
                  TypeIcon(type: type, size: 30),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Text(
                    widget.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, height: 1.1),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              l10n.teamGenerateSetsNote,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: PopColors.subtle,
              ),
            ),
            const SizedBox(height: 16),
            if (_failed)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  l10n.teamGenerateFailed,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              )
            else if (team == null)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 60),
                child: Center(child: PokeballLoader()),
              )
            else
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 0.82,
                children: [for (final p in team) _Member(pokemon: p)],
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: PopButton(
                    label: _failed ? l10n.retry : l10n.teamGenerateAgain,
                    icon: _failed ? Icons.refresh_rounded : Icons.shuffle_rounded,
                    light: true,
                    onPressed: _failed ? _load : (team == null ? null : _again),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: PopButton(
                    label: l10n.teamGenerateCreate,
                    icon: Icons.check_rounded,
                    onPressed: team == null || team.isEmpty || _saving ? null : _create,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// One Pokémon of a built team: artwork, name and types.
class _Member extends StatelessWidget {
  const _Member({required this.pokemon});

  final PokemonSummary pokemon;

  @override
  Widget build(BuildContext context) {
    final type = pokemon.types.firstOrNull;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: type?.softColor ?? PopColors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(6, 8, 6, 8),
        child: Column(
          children: [
            Expanded(
              child: PokemonArtwork(url: Sprites.officialArtwork(pokemon.id), fallbackType: type),
            ),
            const SizedBox(height: 4),
            Text(
              Formatters.displayName(pokemon.name),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: PopColors.ink,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final t in pokemon.types) ...[
                  TypeIcon(type: t, size: 18),
                  const SizedBox(width: 3),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
