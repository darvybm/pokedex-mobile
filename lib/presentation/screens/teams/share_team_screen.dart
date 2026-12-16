import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';

import 'package:pokedex/domain/pokemon_type.dart';
import 'package:pokedex/domain/team.dart';
import 'package:pokedex/domain/team_analysis.dart';
import 'package:pokedex/presentation/formatters.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/presentation/providers/team_providers.dart';
import 'package:pokedex/presentation/screens/teams/team_widgets.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/pop.dart';
import 'package:pokedex/presentation/widgets/state_views.dart';
import 'package:share_plus/share_plus.dart';

/// Background of the shareable card.
enum _CardColor {
  black(PopColors.ink),
  yellow(Color(0xFFF7D02C)),
  orange(PopColors.coral),
  green(Color(0xFF9BDB7A)),
  blue(Color(0xFF9DBBFF));

  const _CardColor(this.background);

  final Color background;

  bool get isDark => this == black;

  Color get text => isDark ? PopColors.white : PopColors.ink;

  Color get muted => isDark ? const Color(0xFFDAD7E3) : PopColors.body;

  Color get eyebrow => isDark ? const Color(0xFFF7D02C) : PopColors.ink;

  (Color, Color) get pill =>
      isDark ? (const Color(0xFFF7D02C), PopColors.ink) : (PopColors.ink, PopColors.white);
}

/// Preview of the team as an image, to save to the gallery or share.
class ShareTeamScreen extends ConsumerStatefulWidget {
  const ShareTeamScreen({super.key, required this.teamId});

  final int teamId;

  static Future<void> open(BuildContext context, {required Team team}) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => ShareTeamScreen(teamId: team.id)));

  @override
  ConsumerState<ShareTeamScreen> createState() => _ShareTeamScreenState();
}

class _ShareTeamScreenState extends ConsumerState<ShareTeamScreen> {
  final _cardKey = GlobalKey();
  _CardColor _color = _CardColor.black;
  bool _busy = false;

  Future<Uint8List> _renderPng() async {
    final boundary = _cardKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 3);
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      return data!.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  }

  Future<void> _run(Team team, Future<void> Function(Uint8List png) action) async {
    if (_busy) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.shareFailed;
    try {
      await action(await _renderPng());
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save(Team team) {
    final messenger = ScaffoldMessenger.of(context);
    final saved = context.l10n.shareSaved;
    return _run(team, (png) async {
      await Gal.putImageBytes(png, name: _fileName(team));
      messenger.showSnackBar(SnackBar(content: Text(saved)));
    });
  }

  Future<void> _share(Team team) {
    final message = context.l10n.shareMessage(team.name);
    final box = context.findRenderObject() as RenderBox?;
    return _run(
      team,
      (png) => SharePlus.instance.share(
        ShareParams(
          text: message,
          files: [XFile.fromData(png, mimeType: 'image/png', name: '${_fileName(team)}.png')],
          sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
        ),
      ),
    );
  }

  static String _fileName(Team team) => 'pokedex-team-${team.id}';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final team = ref.watch(teamsProvider).value?.byId(widget.teamId);
    final analysis = team == null
        ? null
        : ref.watch(teamAnalysisProvider(PokemonIds(team.memberIds)));

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
              child: ScreenHeader(title: l10n.teamShare, subtitle: l10n.shareSubtitle),
            ),
            Expanded(
              child: switch ((team, analysis)) {
                (final team?, AsyncData(:final value)) => SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      RepaintBoundary(
                        key: _cardKey,
                        child: _TeamCard(team: team, analysis: value, color: _color),
                      ),
                      const SizedBox(height: 18),
                      ColorSwatchPicker<_CardColor>(
                        values: _CardColor.values,
                        selected: _color,
                        size: 44,
                        colorOf: (c) => c.background,
                        labelOf: (c) => switch (c) {
                          _CardColor.black => l10n.colorBlack,
                          _CardColor.yellow => l10n.colorYellow,
                          _CardColor.orange => l10n.colorOrange,
                          _CardColor.green => l10n.colorGreen,
                          _CardColor.blue => l10n.colorBlue,
                        },
                        groupLabel: l10n.shareCardColor,
                        onChanged: (c) => setState(() => _color = c),
                      ),
                      const SizedBox(height: 18),
                    ],
                  ),
                ),
                (_, AsyncError(:final error)) => ErrorView(
                  error: error,
                  onRetry: () => ref.invalidate(teamAnalysisProvider),
                ),
                _ => const LoadingView(),
              },
            ),
            if (team != null && analysis is AsyncData)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: PopButton(
                        label: l10n.shareSave,
                        light: true,
                        onPressed: _busy ? null : () => _save(team),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: PopButton(
                        label: l10n.shareImage,
                        icon: Icons.ios_share_rounded,
                        onPressed: _busy ? null : () => _share(team),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TeamCard extends StatelessWidget {
  const _TeamCard({required this.team, required this.analysis, required this.color});

  final Team team;
  final TeamAnalysis analysis;
  final _CardColor color;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (pillBackground, pillText) = color.pill;

    // White margin so the rounded corners look right in any gallery.
    return ColoredBox(
      color: PopColors.white,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.fromLTRB(18, 22, 18, 22),
        decoration: BoxDecoration(color: color.background, borderRadius: BorderRadius.circular(36)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.homeTeamTitle,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: color.eyebrow,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        team.name,
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                          height: 1.1,
                          color: color.text,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                  decoration: BoxDecoration(
                    color: pillBackground,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    l10n.teamOfSix(team.memberIds.length),
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: pillText),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final width = (constraints.maxWidth - 10) / 2;
                return Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final m in analysis.members)
                      SizedBox(
                        width: width,
                        height: 130,
                        child: _MemberTile(
                          name: Formatters.displayName(m.name),
                          id: m.id,
                          types: m.types,
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            Wrap(
              alignment: analysis.types.length > 4
                  ? WrapAlignment.spaceBetween
                  : WrapAlignment.start,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final t in analysis.types)
                  TypeIcon(type: t, size: 36, label: l10n.typeName(t)),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _Figure(
                  value: '${analysis.averageTotal}',
                  label: l10n.shareAverageLabel,
                  color: color,
                ),
                _Figure(
                  value: l10n.teamCoverageValue(
                    analysis.coverage.length,
                    PokemonType.values.length,
                  ),
                  label: l10n.shareCoverageLabel,
                  color: color,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MemberTile extends StatelessWidget {
  const _MemberTile({required this.name, required this.id, required this.types});

  final String name;
  final int id;
  final List<PokemonType> types;

  @override
  Widget build(BuildContext context) {
    final type = types.firstOrNull;
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: ColoredBox(
        color: type?.mediumColor ?? NeutralTones.medium,
        child: Stack(
          children: [
            const Positioned(right: -20, bottom: -20, child: DecorCircle(size: 110, opacity: 0.35)),
            Positioned(
              right: 2,
              bottom: 2,
              child: PokemonAvatar(id: id, types: types, size: 94, background: Colors.transparent),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: PopColors.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.value, required this.label, required this.color});

  final String value;
  final String label;
  final _CardColor color;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: value,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: color.text),
          ),
          TextSpan(text: ' $label'),
        ],
      ),
      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color.muted),
    );
  }
}
