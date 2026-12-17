import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:pokedex/domain/battle/battle_log.dart';
import 'package:pokedex/domain/battle/battle_script.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/screens/battle/battle_narration.dart';
import 'package:pokedex/presentation/screens/battle/scene/battle_effects.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';

/// The end of the battle: the arena dims, light rays turn behind a big
/// "Victory!" (or "Defeat"), and the winning team's Pokémon still standing
/// hop in a row under falling confetti.
class BattleVictory extends StatefulWidget {
  const BattleVictory({
    super.key,
    required this.field,
    required this.cast,
    required this.pokemonId,
    required this.topInset,
    required this.bottomInset,
  });

  final BattleField field;
  final BattleCast cast;
  final int Function(BattleActor) pokemonId;
  final double topInset;
  final double bottomInset;

  @override
  State<BattleVictory> createState() => _BattleVictoryState();
}

class _BattleVictoryState extends State<BattleVictory> with TickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..forward();
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  )..repeat();

  @override
  void dispose() {
    _intro.dispose();
    _loop.dispose();
    super.dispose();
  }

  static double _window(double t, double from, double to) =>
      ((t - from) / (to - from)).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final winner = widget.field.winner;
    final mine = winner != null && winner == widget.cast.mySide;
    final color = winner == null ? PopColors.muted : widget.cast.colorOf(winner);
    final title = winner == null
        ? l10n.battleDrawResult
        : (mine ? l10n.battleVictory : l10n.battleDefeat);
    final survivors = winner == null
        ? const <BattleActor>[]
        : [
            for (var slot = 0; slot < (widget.cast.members[winner]?.length ?? 0); slot++)
              if (!(widget.field.side(winner).mons[slot]?.fainted ?? false))
                BattleActor(side: winner, slot: slot),
          ];

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: Listenable.merge([_intro, _loop]),
        builder: (context, _) {
          final t = _intro.value;
          final dim = Curves.easeOut.transform(_window(t, 0, 0.3));
          final titleIn = Curves.easeOutBack.transform(_window(t, 0.12, 0.42));
          final subtitleIn = Curves.easeOut.transform(_window(t, 0.35, 0.55));
          return LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final h = constraints.maxHeight;
              final center = Offset(
                w / 2,
                widget.topInset + (h - widget.topInset - widget.bottomInset) * 0.38,
              );
              return Stack(
                children: [
                  Positioned.fill(
                    child: ColoredBox(color: const Color(0xFF121118).withValues(alpha: 0.62 * dim)),
                  ),
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _RaysPainter(
                        center: center,
                        color: color,
                        turn: _loop.value,
                        strength: dim * (winner == null ? 0.4 : 1),
                      ),
                    ),
                  ),
                  if (mine || winner == null)
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _ConfettiPainter(color: color, t: _loop.value, show: dim),
                      ),
                    ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: center.dy - 120,
                    child: Column(
                      children: [
                        Opacity(
                          opacity: titleIn.clamp(0.0, 1.0),
                          child: Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.skewX(-0.16)
                              ..scaleByDouble(2.4 - 1.4 * titleIn, 2.4 - 1.4 * titleIn, 1, 1),
                            child: Text(
                              title,
                              style: TextStyle(
                                fontSize: 54,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -1.6,
                                height: 1,
                                color: PopColors.white,
                                shadows: [
                                  Shadow(color: color, offset: const Offset(4, 4)),
                                  const Shadow(color: Color(0x99000000), blurRadius: 20),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (winner != null)
                          Opacity(
                            opacity: subtitleIn,
                            child: Text(
                              l10n.battleWinner(widget.cast.teamNames[winner] ?? ''),
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: PopColors.white.withValues(alpha: 0.85),
                              ),
                            ),
                          ),
                        const SizedBox(height: 26),
                        _Survivors(
                          actors: survivors,
                          pokemonId: widget.pokemonId,
                          t: t,
                          loop: _loop.value,
                          width: w,
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _Survivors extends StatelessWidget {
  const _Survivors({
    required this.actors,
    required this.pokemonId,
    required this.t,
    required this.loop,
    required this.width,
  });

  final List<BattleActor> actors;
  final int Function(BattleActor) pokemonId;
  final double t;
  final double loop;
  final double width;

  @override
  Widget build(BuildContext context) {
    if (actors.isEmpty) return const SizedBox.shrink();
    final slot = math.min(96.0, (width - 32) / actors.length);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final (i, actor) in actors.indexed)
          Builder(
            builder: (context) {
              final enter = Curves.easeOutBack.transform(
                ((t - 0.45 - i * 0.07) / 0.3).clamp(0.0, 1.0),
              );
              final hop = math.sin((loop * 3 + i * 0.37) * 2 * math.pi).abs() * 14;
              return SizedBox(
                width: slot,
                height: 120,
                child: Transform.translate(
                  offset: Offset(0, -hop * enter),
                  child: Transform.scale(
                    scale: enter * 1.25,
                    alignment: Alignment.bottomCenter,
                    child: OverflowBox(
                      minWidth: 0,
                      minHeight: 0,
                      maxWidth: double.infinity,
                      maxHeight: double.infinity,
                      alignment: Alignment.bottomCenter,
                      child: BattleSprite(
                        pokemonId: pokemonId(actor),
                        back: false,
                        fallbackSize: 90,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

/// Slowly turning light rays in the winner's color.
class _RaysPainter extends CustomPainter {
  _RaysPainter({
    required this.center,
    required this.color,
    required this.turn,
    required this.strength,
  });

  final Offset center;
  final Color color;
  final double turn;
  final double strength;

  @override
  void paint(Canvas canvas, Size size) {
    if (strength <= 0) return;
    final radius = size.longestSide;
    canvas.drawCircle(
      center,
      radius * 0.35,
      Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: 0.55 * strength),
            color.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius * 0.35)),
    );
    const rays = 14;
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          color.withValues(alpha: 0.32 * strength),
          color.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 0.8));
    for (var i = 0; i < rays; i++) {
      final a = turn * 2 * math.pi / 6 + i * 2 * math.pi / rays;
      const half = math.pi / rays / 2.2;
      canvas.drawPath(
        Path()
          ..moveTo(center.dx, center.dy)
          ..lineTo(center.dx + math.cos(a - half) * radius, center.dy + math.sin(a - half) * radius)
          ..lineTo(center.dx + math.cos(a + half) * radius, center.dy + math.sin(a + half) * radius)
          ..close(),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_RaysPainter old) => old.turn != turn || old.strength != strength;
}

/// Confetti that keeps falling (looping).
class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({required this.color, required this.t, required this.show});

  final Color color;
  final double t;
  final double show;

  @override
  void paint(Canvas canvas, Size size) {
    if (show <= 0) return;
    final random = math.Random(9);
    final colors = [
      color,
      const Color(0xFFFFD166),
      PopColors.white,
      FxColors.heal,
      FxColors.statDown,
    ];
    for (var i = 0; i < 60; i++) {
      final x = random.nextDouble() * size.width;
      final phase = random.nextDouble();
      final speed = 0.8 + random.nextDouble() * 0.7;
      final u = (t * speed + phase) % 1;
      final y = -20 + u * (size.height + 40);
      final sway = math.sin(u * 10 + i) * 16;
      canvas
        ..save()
        ..translate(x + sway, y)
        ..rotate(u * 12 + i)
        ..drawRect(
          Rect.fromCenter(center: Offset.zero, width: 10, height: 5),
          Paint()..color = colors[i % colors.length].withValues(alpha: show),
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t || old.show != show;
}
