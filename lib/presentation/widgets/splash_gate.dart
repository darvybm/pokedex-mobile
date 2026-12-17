import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/ball_outline.dart';

/// Shows the app name for a moment on launch, over [child], which starts
/// building (and loading data) underneath. The name settles in while the
/// Poké Ball outlines turn a little, then the whole screen fades out.
class SplashGate extends StatefulWidget {
  const SplashGate({super.key, required this.child});

  final Widget child;

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> with TickerProviderStateMixin {
  static const _hold = Duration(milliseconds: 1100);

  late final _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  late final _outro = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
  bool _gone = false;

  @override
  void initState() {
    super.initState();
    _intro.forward();
    Future<void>.delayed(_hold, () async {
      if (!mounted) return;
      await _outro.forward();
      if (mounted) setState(() => _gone = true);
    });
  }

  @override
  void dispose() {
    _intro.dispose();
    _outro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_gone) return widget.child;
    final still = MediaQuery.disableAnimationsOf(context);
    final width = MediaQuery.sizeOf(context).width;
    // The name arrives in the first half; the balls turn for the whole intro.
    final name = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0, 0.5, curve: Curves.easeOutCubic),
    );
    final turn = CurvedAnimation(parent: _intro, curve: Curves.easeOutCubic);

    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        IgnorePointer(
          child: AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.light,
            child: FadeTransition(
              opacity: ReverseAnimation(_outro),
              // Material gives the name the theme's text style; without it,
              // Flutter underlines unstyled text in yellow.
              child: Material(
                color: PopColors.coral,
                child: AnimatedBuilder(
                  animation: _intro,
                  builder: (context, _) {
                    final t = still ? 1.0 : turn.value;
                    final n = still ? 1.0 : name.value;
                    final outline = PopColors.white.withValues(alpha: 0.2);
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned(
                          right: -width * 0.45,
                          bottom: -width * 0.3,
                          child: Transform.rotate(
                            angle: -math.pi / 6 + t * math.pi / 9,
                            child: BallOutline(size: width * 1.25, color: outline),
                          ),
                        ),
                        Positioned(
                          left: -width * 0.28,
                          top: -width * 0.2,
                          child: Transform.rotate(
                            angle: math.pi / 5 - t * math.pi / 9,
                            child: BallOutline(size: width * 0.7, color: outline),
                          ),
                        ),
                        Opacity(
                          opacity: n,
                          child: Transform.scale(
                            scale: 0.9 + 0.1 * n,
                            child: const Text.rich(
                              TextSpan(
                                text: 'Poké',
                                children: [
                                  TextSpan(
                                    text: 'dex',
                                    style: TextStyle(color: PopColors.ink),
                                  ),
                                ],
                              ),
                              style: TextStyle(
                                fontSize: 60,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -2,
                                height: 1,
                                color: PopColors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
