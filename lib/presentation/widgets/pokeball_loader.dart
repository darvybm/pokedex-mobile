import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:pokedex/presentation/theme/app_theme.dart';

/// Loading indicator: a Poké Ball that wobbles like a capture in progress,
/// then rests while its button blinks. Static when the system asks for
/// reduced motion.
class PokeballLoader extends StatefulWidget {
  const PokeballLoader({super.key, this.size = 44, this.semanticLabel});

  final double size;
  final String? semanticLabel;

  @override
  State<PokeballLoader> createState() => _PokeballLoaderState();
}

class _PokeballLoaderState extends State<PokeballLoader> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  /// Two wobbles in the first 60 % of the loop, then a rest.
  static final _tilt = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0, end: -0.38), weight: 10),
    TweenSequenceItem(tween: Tween(begin: -0.38, end: 0.38), weight: 15),
    TweenSequenceItem(tween: Tween(begin: 0.38, end: -0.2), weight: 13),
    TweenSequenceItem(tween: Tween(begin: -0.2, end: 0), weight: 10),
    TweenSequenceItem(tween: ConstantTween(0), weight: 52),
  ]).chain(CurveTween(curve: Curves.easeInOut));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label:
          widget.semanticLabel ?? MaterialLocalizations.of(context).refreshIndicatorSemanticLabel,
      child: SizedBox.square(
        dimension: widget.size,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = _controller.value;
            // The ball pivots on its base, like it sits on the ground.
            return Transform.rotate(
              angle: _tilt.transform(t),
              origin: Offset(0, widget.size / 2),
              child: CustomPaint(
                painter: PokeballPainter(
                  glow: t > 0.55 ? math.sin((t - 0.55) / 0.45 * math.pi) : 0,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// A flat Poké Ball in the Pop palette. [glow] from 0 to 1 lights the button.
class PokeballPainter extends CustomPainter {
  const PokeballPainter({this.glow = 0, this.top = PopColors.coral});

  final double glow;
  final Color top;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final center = size.center(Offset.zero);
    final r = side / 2;
    final stroke = side * 0.08;
    final ball = Rect.fromCircle(center: center, radius: r - stroke / 2);

    canvas
      ..drawArc(ball, math.pi, math.pi, true, Paint()..color = top)
      ..drawArc(ball, 0, math.pi, true, Paint()..color = PopColors.white);

    final ink = Paint()
      ..color = PopColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas
      ..drawCircle(center, r - stroke / 2, ink)
      ..drawLine(
        Offset(center.dx - r + stroke / 2, center.dy),
        Offset(center.dx + r - stroke / 2, center.dy),
        ink,
      )
      ..drawCircle(center, r * 0.3, Paint()..color = PopColors.ink)
      ..drawCircle(
        center,
        r * 0.3 - stroke,
        Paint()..color = Color.lerp(PopColors.white, const Color(0xFFFFE08A), glow)!,
      );
  }

  @override
  bool shouldRepaint(PokeballPainter oldDelegate) =>
      oldDelegate.glow != glow || oldDelegate.top != top;
}
