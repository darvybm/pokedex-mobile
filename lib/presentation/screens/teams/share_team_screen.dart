import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';

import 'package:pokedex/domain/pokemon_type.dart';
import 'package:pokedex/domain/sprites.dart';
import 'package:pokedex/domain/team.dart';
import 'package:pokedex/domain/team_analysis.dart';
import 'package:pokedex/presentation/formatters.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/presentation/providers/team_providers.dart';
import 'package:pokedex/presentation/screens/teams/team_widgets.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/pokemon_artwork.dart';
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

/// Shape of the exported image.
enum _CardFormat {
  /// 9:16, full screen in WhatsApp and Instagram stories (1080 × 1920).
  story(Size(360, 640)),

  /// 4:5, the tallest image a feed post keeps uncropped (1080 × 1350).
  post(Size(360, 450));

  const _CardFormat(this.size);

  final Size size;

  /// Turns the 360-point layout into a 1080 px wide image.
  static const pixelRatio = 3.0;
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
  _CardFormat _format = _CardFormat.story;
  bool _busy = false;

  Future<Uint8List> _renderPng() async {
    final boundary = _cardKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: _CardFormat.pixelRatio);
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
                      PillTabs(
                        labels: [l10n.shareFormatStory, l10n.shareFormatPost],
                        selected: _format.index,
                        onSelected: (i) => setState(() => _format = _CardFormat.values[i]),
                      ),
                      const SizedBox(height: 14),
                      // The card is laid out at a fixed size and exported at
                      // 1080 px wide; the preview only scales it to the screen.
                      ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: FittedBox(
                          child: RepaintBoundary(
                            key: _cardKey,
                            child: _TeamCard(
                              team: team,
                              analysis: value,
                              color: _color,
                              format: _format,
                            ),
                          ),
                        ),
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
  const _TeamCard({
    required this.team,
    required this.analysis,
    required this.color,
    required this.format,
  });

  final Team team;
  final TeamAnalysis analysis;
  final _CardColor color;
  final _CardFormat format;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final story = format == _CardFormat.story;
    final members = analysis.members;
    final columns = story ? 2 : 3;
    final (pillBackground, pillText) = color.pill;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: format.size.width,
      height: format.size.height,
      color: color.background,
      child: Stack(
        children: [
          // Decoration: two Poké Ball outlines and a dot grid, kept faint so
          // the Pokémon stay the subject.
          Positioned(
            right: -150,
            top: story ? -110 : -160,
            child: _BallOutline(size: 380, color: color.text.withValues(alpha: .07)),
          ),
          Positioned(
            left: -110,
            bottom: story ? 40 : -120,
            child: _BallOutline(size: 240, color: color.text.withValues(alpha: .06)),
          ),
          Positioned(
            right: 22,
            bottom: story ? 92 : 62,
            child: _DotGrid(color: color.text.withValues(alpha: .18)),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(22, story ? 34 : 22, 22, story ? 26 : 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.shareEyebrow.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                    color: color.eyebrow,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text(
                        team.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: story ? 32 : 26,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.8,
                          height: 1.05,
                          color: color.text,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                      decoration: BoxDecoration(
                        color: pillBackground,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        l10n.teamOfSix(members.length),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: pillText,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: story ? 26 : 22),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      const gap = 10.0;
                      final rows = (members.length / columns).ceil().clamp(1, 6);
                      final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
                      // Leave room above each tile for the artwork to break out.
                      final height = ((constraints.maxHeight - gap * (rows - 1)) / rows)
                          .clamp(0.0, story ? 150.0 : 132.0)
                          .toDouble();
                      return Wrap(
                        spacing: gap,
                        runSpacing: gap,
                        children: [
                          for (final m in members)
                            SizedBox(
                              width: width,
                              height: height,
                              child: _MemberTile(
                                name: Formatters.displayName(m.name),
                                id: m.id,
                                types: m.types,
                                stats: [for (final s in m.stats) s.baseValue],
                                total: m.baseStatTotal,
                                detailed: story,
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _Figure(
                      value: '${analysis.averageTotal}',
                      label: l10n.shareAverageLabel,
                      color: color,
                    ),
                    const SizedBox(width: 18),
                    _Figure(
                      value: l10n.teamCoverageValue(
                        analysis.coverage.length,
                        PokemonType.values.length,
                      ),
                      label: l10n.shareCoverageLabel,
                      color: color,
                    ),
                    const Spacer(),
                    for (final t in analysis.types.take(story ? 6 : 4))
                      Padding(
                        padding: const EdgeInsets.only(left: 3),
                        child: TypeIcon(type: t, label: l10n.typeName(t)),
                      ),
                  ],
                ),
                if (story) ...[
                  const SizedBox(height: 14),
                  Container(height: 1, color: color.text.withValues(alpha: .14)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text.rich(
                        TextSpan(
                          text: 'Poké',
                          style: TextStyle(color: color.text),
                          children: [
                            TextSpan(
                              text: 'dex',
                              style: TextStyle(
                                color: color.isDark ? PopColors.coral : PopColors.ink,
                              ),
                            ),
                          ],
                        ),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        l10n.splashCredit,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: color.muted,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MemberTile extends StatelessWidget {
  const _MemberTile({
    required this.name,
    required this.id,
    required this.types,
    required this.stats,
    required this.total,
    required this.detailed,
  });

  final String name;
  final int id;
  final List<PokemonType> types;
  final List<int> stats;
  final int total;

  /// Adds the number, the stat bars and the total (story format).
  final bool detailed;

  @override
  Widget build(BuildContext context) {
    final type = types.firstOrNull;
    final background = type?.mediumColor ?? NeutralTones.medium;
    final art = detailed ? 104.0 : 82.0;

    return Semantics(
      label: name,
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(detailed ? 24 : 20),
        child: ColoredBox(
          color: background,
          child: Stack(
            children: [
              Positioned(right: -34, top: -34, child: DecorCircle(size: art + 40, opacity: 0.32)),
              Positioned(
                right: detailed ? -4 : 0,
                top: detailed ? -2 : 0,
                child: PokemonArtwork(
                  url: Sprites.officialArtwork(id),
                  size: art,
                  fallbackType: type,
                ),
              ),
              if (detailed)
                Positioned(
                  left: 12,
                  top: 10,
                  child: Text(
                    '#${id.toString().padLeft(3, '0')}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: PopColors.ink.withValues(alpha: .5),
                    ),
                  ),
                ),
              Positioned(
                left: detailed ? 12 : 9,
                right: detailed ? 12 : 9,
                bottom: detailed ? 10 : 8,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: detailed ? 15 : 12.5,
                        fontWeight: FontWeight.w800,
                        color: PopColors.ink,
                      ),
                    ),
                    SizedBox(height: detailed ? 6 : 4),
                    Row(
                      children: [
                        for (final t in types)
                          Padding(
                            padding: const EdgeInsets.only(right: 3),
                            child: TypeIcon(type: t, size: detailed ? 18 : 16),
                          ),
                        if (detailed) ...[
                          const Spacer(),
                          _StatBars(values: stats),
                          const SizedBox(width: 6),
                          Text(
                            '$total',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                              color: PopColors.ink,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Six tiny bars, one per base stat in the usual order (HP to Speed).
class _StatBars extends StatelessWidget {
  const _StatBars({required this.values});

  final List<int> values;

  @override
  Widget build(BuildContext context) {
    const height = 16.0;
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final (i, v) in values.indexed) ...[
            if (i > 0) const SizedBox(width: 2),
            Container(
              width: 4,
              height: (v / 160).clamp(.15, 1) * height,
              decoration: BoxDecoration(
                color: PopColors.ink.withValues(alpha: .75),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A Poké Ball drawn as a thin outline, for the card background.
class _BallOutline extends StatelessWidget {
  const _BallOutline({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _BallOutlinePainter(color)),
    );
  }
}

class _BallOutlinePainter extends CustomPainter {
  const _BallOutlinePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2;
    final center = size.center(Offset.zero);
    final stroke = r * 0.09;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas
      ..drawCircle(center, r - stroke / 2, paint)
      ..drawLine(Offset(center.dx - r, center.dy), Offset(center.dx - r * 0.3, center.dy), paint)
      ..drawLine(Offset(center.dx + r * 0.3, center.dy), Offset(center.dx + r, center.dy), paint)
      ..drawCircle(center, r * 0.3 - stroke / 2, paint)
      ..drawCircle(center, r * 0.13, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_BallOutlinePainter old) => old.color != color;
}

class _DotGrid extends StatelessWidget {
  const _DotGrid({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var row = 0; row < 4; row++)
          Padding(
            padding: const EdgeInsets.only(bottom: 7),
            child: Row(
              children: [
                for (var col = 0; col < 6; col++)
                  Padding(
                    padding: const EdgeInsets.only(left: 7),
                    child: Container(
                      width: 3,
                      height: 3,
                      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                    ),
                  ),
              ],
            ),
          ),
      ],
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            height: 1.1,
            color: color.text,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color.muted),
        ),
      ],
    );
  }
}
