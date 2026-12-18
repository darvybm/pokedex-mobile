import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:pokedex/domain/battle/battle_engine.dart';
import 'package:pokedex/domain/battle/battle_log.dart';
import 'package:pokedex/domain/pokemon_type.dart';
import 'package:pokedex/domain/sprites.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';

/// Animated battle sprite: the rival from the front, the user's Pokémon from
/// the back, as in the games. Falls back to the official artwork for the few
/// Pokémon without one.
///
/// Sprites come with empty space under the feet (a different amount each),
/// so the widget measures it on the first frame and moves the sprite down:
/// the bottom of the widget is where the feet are.
class BattleSprite extends StatefulWidget {
  const BattleSprite({
    super.key,
    required this.pokemonId,
    required this.back,
    required this.fallbackSize,
    this.baseId,
  });

  final int pokemonId;
  final bool back;
  final double fallbackSize;

  /// The species before a form change (a Mega): its sprite stands in when
  /// the form has no animated sprite of its own.
  final int? baseId;

  /// Perspective: the user's Pokémon (back, near the camera) is drawn at
  /// 2.1x, the rival (front, across the field) at 1.15x.
  static double _scaleOf({required bool back}) => back ? 1 / 2.1 : 1 / 1.15;

  /// Pixel art at the size for its side of the field.
  static ImageProvider provider(int pokemonId, {required bool back}) => CachedNetworkImageProvider(
    Sprites.battle(pokemonId, back: back),
    scale: _scaleOf(back: back),
  );

  /// Starts downloading a sprite; never fails.
  static Future<void> precache(BuildContext context, int pokemonId, {required bool back}) =>
      precacheImage(provider(pokemonId, back: back), context, onError: (_, _) {});

  /// Empty rows under the feet, in image pixels, by sprite URL.
  static final _footGap = <String, int>{};

  @override
  State<BattleSprite> createState() => _BattleSpriteState();
}

class _BattleSpriteState extends State<BattleSprite> {
  ImageStream? _stream;
  ImageStreamListener? _listener;
  int? _gap;

  String get _url => Sprites.battle(widget.pokemonId, back: widget.back);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _measure();
  }

  @override
  void didUpdateWidget(BattleSprite old) {
    super.didUpdateWidget(old);
    if (old.pokemonId != widget.pokemonId || old.back != widget.back) _measure();
  }

  void _measure() {
    _stopListening();
    _gap = BattleSprite._footGap[_url];
    if (_gap != null) return;
    final url = _url;
    final stream = BattleSprite.provider(
      widget.pokemonId,
      back: widget.back,
    ).resolve(createLocalImageConfiguration(context));
    final listener = ImageStreamListener((info, _) {
      _stopListening();
      _footGapOf(info.image).then((gap) {
        BattleSprite._footGap[url] = gap;
        if (mounted && url == _url) setState(() => _gap = gap);
      });
    }, onError: (_, _) => _stopListening());
    _stream = stream..addListener(listener);
    _listener = listener;
  }

  void _stopListening() {
    if (_listener != null) _stream?.removeListener(_listener!);
    _stream = null;
    _listener = null;
  }

  /// Transparent rows at the bottom of the first frame.
  static Future<int> _footGapOf(ui.Image image) async {
    final data = await image.toByteData();
    if (data == null) return 0;
    final width = image.width;
    for (var row = image.height - 1; row >= 0; row--) {
      for (var x = 0; x < width; x++) {
        if (data.getUint8((row * width + x) * 4 + 3) > 24) return image.height - 1 - row;
      }
    }
    return 0;
  }

  @override
  void dispose() {
    _stopListening();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gap = (_gap ?? 0) / BattleSprite._scaleOf(back: widget.back);
    return Transform.translate(
      offset: Offset(0, gap),
      child: Image(
        image: BattleSprite.provider(widget.pokemonId, back: widget.back),
        filterQuality: FilterQuality.none,
        alignment: Alignment.bottomCenter,
        gaplessPlayback: true,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => widget.baseId != null && widget.baseId != widget.pokemonId
            ? BattleSprite(
                pokemonId: widget.baseId!,
                back: widget.back,
                fallbackSize: widget.fallbackSize,
              )
            : Transform.flip(
                // Artwork faces left; the user's Pokémon looks at the rival.
                flipX: widget.back,
                child: CachedNetworkImage(
                  imageUrl: Sprites.officialArtwork(widget.pokemonId),
                  width: widget.fallbackSize,
                  height: widget.fallbackSize,
                  fit: BoxFit.contain,
                  errorWidget: (_, _, _) => SizedBox.square(dimension: widget.fallbackSize),
                ),
              ),
      ),
    );
  }
}

/// A Pokémon's animated battle sprite, small and standing on the bottom of
/// a [size] box, for team rows and cards. Falls back to the artwork.
class BattleSpriteIcon extends StatelessWidget {
  const BattleSpriteIcon({super.key, required this.pokemonId, this.size = 40});

  final int pokemonId;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.bottomCenter,
      child: Image(
        image: BattleSprite.provider(pokemonId, back: false),
        filterQuality: FilterQuality.none,
        gaplessPlayback: true,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => CachedNetworkImage(
          imageUrl: Sprites.officialArtwork(pokemonId),
          width: size,
          height: size,
          errorWidget: (_, _, _) => SizedBox.square(dimension: size),
        ),
      ),
    ),
  );
}

/// Colors for effects that don't come from a move's type.
abstract final class FxColors {
  static const heal = Color(0xFF4CC38A);
  static const statUp = Color(0xFFFFB020);
  static const statDown = Color(0xFF7C8CF8);
  static const hpHigh = Color(0xFF4CC38A);
  static const hpMid = Color(0xFFFFB020);
  static const hpLow = Color(0xFFE5484D);
  static const mega = Color(0xFF8B5CF6);

  static Color status(String? status) => switch (status) {
    'brn' => const Color(0xFFFF7A3D),
    'par' => const Color(0xFFF2C21B),
    'psn' || 'tox' => const Color(0xFFA35BD6),
    'slp' => const Color(0xFF8F8CA3),
    'frz' => const Color(0xFF5CC8E8),
    _ => PopColors.muted,
  };

  /// Lasting effects on a Pokémon: Yawn, Curse, confusion…
  static Color volatile(String effect) => switch (effect) {
    'yawn' => status('slp'),
    'curse' => const Color(0xFF6B4FA0),
    'confusion' => const Color(0xFFE879B9),
    'leechseed' => heal,
    'substitute' => shield,
    _ => statDown,
  };

  /// Protect and Substitute.
  static const shield = Color(0xFF6FD3F2);

  static Color hp(double hp) => hp > 0.5 ? hpHigh : (hp > 0.2 ? hpMid : hpLow);
}

/// Draws the effect of the event being shown: bursts in the move's type
/// color, healing sparkles, stat arrows, the Mega Evolution ring, confetti.
class EffectPainter extends CustomPainter {
  EffectPainter({
    required this.event,
    required this.t,
    required this.anchors,
    required this.unit,
    required this.moves,
    required this.colorOf,
  });

  final BattleEvent? event;

  /// Progress of the event, 0–1.
  final double t;

  /// Center of each side's Pokémon (`p1`, `p2`).
  final Map<String, Offset> anchors;

  /// Scale of the stage (1 on a 400-point-wide stage).
  final double unit;
  final Map<String, MoveStyle> moves;
  final Color Function(String side) colorOf;

  static double _window(double t, double from, double to) =>
      ((t - from) / (to - from)).clamp(0.0, 1.0);

  @override
  void paint(Canvas canvas, Size size) {
    final event = this.event;
    switch (event) {
      case MoveEvent(:final actor, :final move, :final target):
        final style = moves[move];
        final color = (style?.type ?? PokemonType.normal).color;
        final from = anchors[actor.side];
        final to = anchors[target?.side ?? (actor.side == 'p1' ? 'p2' : 'p1')];
        if (from == null || to == null) return;
        if (style == null || style.isStatus || target == null || target.side == actor.side) {
          _aura(canvas, from, color, t);
        } else {
          if (style.category == 'special') {
            _projectile(canvas, from, to, color, _window(t, 0.1, 0.45));
          }
          _burst(canvas, to, color, _window(t, 0.38, 1), seed: move.hashCode);
        }
      case HpEvent(:final actor, :final change, :final source) when change > 0:
        final at = anchors[actor.side];
        if (at != null) _sparkles(canvas, at, FxColors.heal, t, rising: true);
        if (source != null && at != null) _aura(canvas, at, FxColors.heal, t * 0.6);
      case HpEvent(:final actor, :final source?) when !source.startsWith('item'):
        final at = anchors[actor.side];
        if (at != null) _puffs(canvas, at, FxColors.status(source), t);
      case StatusEvent(:final actor, :final status):
        final at = anchors[actor.side];
        if (at != null) _aura(canvas, at, FxColors.status(status), t);
      case BoostEvent(:final actor, :final stages):
        final at = anchors[actor.side];
        if (at != null) _arrows(canvas, at, up: stages > 0, t: t);
      case MegaEvent(:final actor) || FormChangeEvent(:final actor):
        final at = anchors[actor.side];
        if (at != null) _megaRing(canvas, at, t);
      case SwitchEvent(:final actor):
        final at = anchors[actor.side];
        if (at != null) {
          _burst(canvas, at, colorOf(actor.side), _window(t, 0.05, 0.6), seed: 7, small: true);
        }
      case WinEvent(:final side?):
        _confetti(canvas, size, colorOf(side), t);
      case VolatileEvent(:final actor, :final effect, started: true):
        final at = anchors[actor.side];
        if (at != null) _aura(canvas, at, FxColors.volatile(effect), t);
      case ProtectEvent(:final actor) || SubstituteHitEvent(:final actor):
        final at = anchors[actor.side];
        if (at != null) _aura(canvas, at, FxColors.shield, t);
      case ChargeEvent(:final actor, :final move):
        final at = anchors[actor.side];
        final color = (moves[move]?.type ?? PokemonType.normal).color;
        if (at != null) _aura(canvas, at, color, t);
      case AbilityEvent(:final actor):
        final at = anchors[actor.side];
        if (at != null) _aura(canvas, at, colorOf(actor.side), t * 0.8);
      case ItemEvent(:final actor, change: ItemChange.eaten || ItemChange.used):
        final at = anchors[actor.side];
        if (at != null) _sparkles(canvas, at, FxColors.statUp, t, rising: true);
      case SideConditionEvent(:final side, started: true):
        final at = anchors[side];
        if (at != null) _puffs(canvas, at, PopColors.muted, t);
      default:
        break;
    }
  }

  void _burst(
    Canvas canvas,
    Offset at,
    Color color,
    double u, {
    required int seed,
    bool small = false,
  }) {
    if (u <= 0 || u >= 1) return;
    final ease = Curves.easeOutCubic.transform(u);
    final fade = 1 - u;
    final reach = (small ? 52 : 78) * unit;
    canvas.drawCircle(
      at,
      10 + ease * reach,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7 * unit * fade
        ..color = color.withValues(alpha: 0.85 * fade),
    );
    if (!small) {
      canvas.drawCircle(
        at,
        26 * unit * (1 - ease * 0.6),
        Paint()..color = PopColors.white.withValues(alpha: 0.7 * fade),
      );
    }
    final random = math.Random(seed);
    final count = small ? 10 : 16;
    for (var i = 0; i < count; i++) {
      final angle = i * 2 * math.pi / count + random.nextDouble() * 0.5;
      final distance = ease * reach * (0.6 + random.nextDouble() * 0.6);
      final p = at + Offset(math.cos(angle), math.sin(angle)) * distance;
      canvas.drawCircle(
        p,
        (small ? 4 : 6.5) * unit * fade + 1,
        Paint()
          ..color = (i.isEven ? color : Color.lerp(color, PopColors.white, 0.5)!).withValues(
            alpha: fade,
          ),
      );
    }
  }

  void _projectile(Canvas canvas, Offset from, Offset to, Color color, double u) {
    if (u <= 0 || u >= 1) return;
    for (var i = 0; i < 6; i++) {
      final k = (u - i * 0.05).clamp(0.0, 1.0);
      final p = Offset.lerp(from, to, Curves.easeIn.transform(k))!;
      canvas.drawCircle(
        p,
        (13 - i * 1.8) * unit,
        Paint()..color = color.withValues(alpha: 0.9 - i * 0.13),
      );
    }
  }

  void _aura(Canvas canvas, Offset at, Color color, double t) {
    for (var i = 0; i < 3; i++) {
      final u = (t * 1.4 - i * 0.2).clamp(0.0, 1.0);
      if (u <= 0 || u >= 1) continue;
      canvas.drawCircle(
        at,
        (24 + u * 70) * unit,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5 * unit * (1 - u)
          ..color = color.withValues(alpha: 0.8 * (1 - u)),
      );
    }
    _sparkles(canvas, at, color, t, rising: true);
  }

  void _sparkles(Canvas canvas, Offset at, Color color, double t, {required bool rising}) {
    final random = math.Random(11);
    for (var i = 0; i < 10; i++) {
      final delay = random.nextDouble() * 0.4;
      final u = ((t - delay) / 0.6).clamp(0.0, 1.0);
      if (u <= 0 || u >= 1) continue;
      final x = (random.nextDouble() - 0.5) * 110 * unit;
      final y = (rising ? -1 : 1) * u * 70 * unit + 30 * unit;
      final p = at + Offset(x, y);
      final r = 5 * unit * math.sin(u * math.pi);
      final paint = Paint()..color = color.withValues(alpha: 0.9);
      canvas
        ..drawRect(Rect.fromCenter(center: p, width: r * 0.7, height: r * 2.6), paint)
        ..drawRect(Rect.fromCenter(center: p, width: r * 2.6, height: r * 0.7), paint);
    }
  }

  void _puffs(Canvas canvas, Offset at, Color color, double t) {
    final random = math.Random(5);
    for (var i = 0; i < 7; i++) {
      final u = (t * 1.3 - i * 0.06).clamp(0.0, 1.0);
      if (u <= 0 || u >= 1) continue;
      final p = at + Offset((random.nextDouble() - 0.5) * 80 * unit, -u * 50 * unit + 20 * unit);
      canvas.drawCircle(
        p,
        (8 + u * 10) * unit,
        Paint()..color = color.withValues(alpha: 0.55 * (1 - u)),
      );
    }
  }

  void _arrows(Canvas canvas, Offset at, {required bool up, required double t}) {
    final color = up ? FxColors.statUp : FxColors.statDown;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5 * unit
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (var column = -1; column <= 1; column++) {
      for (var row = 0; row < 3; row++) {
        final u = (t * 1.2 - row * 0.12 - column.abs() * 0.08).clamp(0.0, 1.0);
        if (u <= 0 || u >= 1) continue;
        final dy = (up ? -1 : 1) * (u * 80 - 30) * unit;
        final c = at + Offset(column * 34 * unit, dy);
        final h = 9 * unit * (up ? 1 : -1);
        paint.color = color.withValues(alpha: math.sin(u * math.pi));
        canvas.drawPath(
          Path()
            ..moveTo(c.dx - 11 * unit, c.dy + h)
            ..lineTo(c.dx, c.dy)
            ..lineTo(c.dx + 11 * unit, c.dy + h),
          paint,
        );
      }
    }
  }

  void _megaRing(Canvas canvas, Offset at, double t) {
    final u = Curves.easeOut.transform(t);
    final radius = (30 + u * 110) * unit;
    final rect = Rect.fromCircle(center: at, radius: radius);
    canvas.drawCircle(
      at,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10 * unit * (1 - t) + 1
        ..shader = SweepGradient(
          transform: GradientRotation(t * math.pi * 2),
          colors: const [
            Color(0xFFFF6A47),
            Color(0xFFFFD166),
            Color(0xFF4CC38A),
            Color(0xFF4F7DF0),
            FxColors.mega,
            Color(0xFFFF6A47),
          ],
        ).createShader(rect),
    );
    final flash = math.sin(t * math.pi);
    canvas.drawCircle(
      at,
      60 * unit,
      Paint()..color = PopColors.white.withValues(alpha: 0.55 * flash),
    );
    for (var i = 0; i < 12; i++) {
      final angle = i * math.pi / 6 + t * 2;
      final a = at + Offset(math.cos(angle), math.sin(angle)) * radius * 0.55;
      final b = at + Offset(math.cos(angle), math.sin(angle)) * radius * 0.85;
      canvas.drawLine(
        a,
        b,
        Paint()
          ..strokeWidth = 3 * unit
          ..strokeCap = StrokeCap.round
          ..color = FxColors.mega.withValues(alpha: 0.7 * (1 - t)),
      );
    }
  }

  void _confetti(Canvas canvas, Size size, Color color, double t) {
    final random = math.Random(3);
    final colors = [
      color,
      const Color(0xFFFFD166),
      PopColors.white,
      Color.lerp(color, PopColors.ink, 0.3)!,
    ];
    for (var i = 0; i < 46; i++) {
      final x = random.nextDouble() * size.width;
      final delay = random.nextDouble() * 0.35;
      final speed = 0.7 + random.nextDouble() * 0.6;
      final u = ((t - delay) * speed).clamp(0.0, 1.0);
      if (u <= 0) continue;
      final y = -20 + u * (size.height + 40);
      final sway = math.sin(u * 8 + i) * 14 * unit;
      canvas
        ..save()
        ..translate(x + sway, y)
        ..rotate(u * 9 + i)
        ..drawRect(
          Rect.fromCenter(center: Offset.zero, width: 9 * unit, height: 5 * unit),
          Paint()..color = colors[i % colors.length],
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(EffectPainter old) =>
      old.t != t || old.event != event || old.anchors != anchors;
}

/// Rain, harsh sun, sand or snow over the whole stage, looping.
class WeatherPainter extends CustomPainter {
  WeatherPainter({required this.weather, required this.loop, required this.unit});

  final BattleWeather? weather;

  /// Loop progress, 0–1.
  final double loop;
  final double unit;

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(21);
    switch (weather) {
      case null:
        return;
      case BattleWeather.sun:
        final pulse = 0.25 + 0.1 * math.sin(loop * 2 * math.pi);
        canvas.drawRect(
          Offset.zero & size,
          Paint()
            ..shader = RadialGradient(
              center: const Alignment(0.9, -1),
              radius: 1.2,
              colors: [
                const Color(0xFFFFD166).withValues(alpha: pulse + 0.15),
                const Color(0x00FFD166),
              ],
            ).createShader(Offset.zero & size),
        );
      case BattleWeather.rain:
        final paint = Paint()
          ..strokeWidth = 2 * unit
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFF4F7DF0).withValues(alpha: 0.4);
        canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0x144F7DF0));
        for (var i = 0; i < 46; i++) {
          final x0 = random.nextDouble() * (size.width + 60);
          final phase = random.nextDouble();
          final u = (loop * 1.6 + phase) % 1;
          final p = Offset(x0 - u * 60, -20 + u * (size.height + 40));
          canvas.drawLine(p, p + Offset(-6 * unit, 16 * unit), paint);
        }
      case BattleWeather.sand:
        canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0x22C9A15C));
        for (var i = 0; i < 60; i++) {
          final y = random.nextDouble() * size.height;
          final phase = random.nextDouble();
          final u = (loop + phase) % 1;
          final p = Offset(-10 + u * (size.width + 20), y + math.sin(u * 12 + i) * 6);
          canvas.drawCircle(
            p,
            (1.5 + random.nextDouble() * 2) * unit,
            Paint()..color = const Color(0xAAB5884A),
          );
        }
      case BattleWeather.snow:
        for (var i = 0; i < 44; i++) {
          final x = random.nextDouble() * size.width;
          final phase = random.nextDouble();
          final u = (loop * 0.7 + phase) % 1;
          final p = Offset(x + math.sin(u * 6 + i) * 10 * unit, -10 + u * (size.height + 20));
          canvas.drawCircle(
            p,
            (2 + random.nextDouble() * 2.5) * unit,
            Paint()..color = PopColors.white.withValues(alpha: 0.9),
          );
        }
    }
  }

  @override
  bool shouldRepaint(WeatherPainter old) => old.loop != loop || old.weather != weather;
}
