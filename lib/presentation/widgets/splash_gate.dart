import 'package:flutter/material.dart';

import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';

/// Shows the app name for a moment on launch, over [child], which starts
/// building (and loading data) underneath. The name fades in, then the
/// whole screen fades out.
class SplashGate extends StatefulWidget {
  const SplashGate({super.key, required this.child});

  final Widget child;

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> with TickerProviderStateMixin {
  static const _hold = Duration(milliseconds: 900);

  late final _intro = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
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
    final l10n = context.l10n;
    final still = MediaQuery.disableAnimationsOf(context);
    final intro = CurvedAnimation(parent: _intro, curve: Curves.easeOut);

    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        IgnorePointer(
          child: FadeTransition(
            opacity: ReverseAnimation(_outro),
            child: ColoredBox(
              color: PopColors.white,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  AnimatedBuilder(
                    animation: intro,
                    builder: (context, child) => Opacity(
                      opacity: still ? 1 : intro.value,
                      child: Transform.translate(
                        offset: Offset(0, still ? 0 : 8 * (1 - intro.value)),
                        child: child,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text.rich(
                          TextSpan(
                            text: 'Poké',
                            children: [
                              TextSpan(
                                text: 'dex',
                                style: TextStyle(color: PopColors.coral),
                              ),
                            ],
                          ),
                          style: TextStyle(
                            fontSize: 44,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1.3,
                            height: 1,
                            color: PopColors.ink,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.splashTagline,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: PopColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    bottom: 36 + MediaQuery.paddingOf(context).bottom,
                    child: Text(
                      l10n.splashCredit,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: PopColors.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
