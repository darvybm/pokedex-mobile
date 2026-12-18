import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:pokedex/domain/battle/battle_log.dart';
import 'package:pokedex/domain/battle/battle_script.dart';
import 'package:pokedex/l10n/generated/app_localizations.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/screens/battle/battle_narration.dart';
import 'package:pokedex/presentation/screens/battle/scene/battle_effects.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';

/// Colors of the battle screen around the arena.
abstract final class ArenaColors {
  static const wallTop = Color(0xFF121118);
  static const rail = Color(0xFF34313F);
}

/// One battle background and where things are on it, in image pixels.
@immutable
class BattleArena {
  const BattleArena({
    required this.asset,
    required this.size,
    required this.rivalSpot,
    required this.mySpot,
    required this.floor,
    this.crowd,
  });

  final String asset;
  final Size size;

  /// Where each Pokémon's feet go (the middle of its platform).
  final Offset rivalSpot;
  final Offset mySpot;

  /// Color under the image, where the screen is taller than the art.
  final Color floor;

  /// The stands, for the camera flashes; `null` outdoors.
  final Rect? crowd;
}

/// The battle backgrounds. Each battle picks one from its seed, so two
/// phones playing the same battle also see the same place.
abstract final class BattleArenas {
  /// Platforms measured on each image (1024x1536); the user's Pokémon
  /// stands left of the middle of the near platform.

  static const beach = BattleArena(
    asset: 'assets/battle/arena/beach.jpg',
    size: Size(1024, 1536),
    rivalSpot: Offset(753, 684),
    mySpot: Offset(328, 1144),
    floor: Color(0xFFCEC774),
  );

  static const meadow = BattleArena(
    asset: 'assets/battle/arena/meadow.jpg',
    size: Size(1024, 1536),
    rivalSpot: Offset(748, 688),
    mySpot: Offset(328, 1140),
    floor: Color(0xFF66BF44),
  );

  static const forest = BattleArena(
    asset: 'assets/battle/arena/forest.jpg',
    size: Size(1024, 1536),
    rivalSpot: Offset(748, 722),
    mySpot: Offset(328, 1175),
    floor: Color(0xFF3E9047),
  );

  static const desert = BattleArena(
    asset: 'assets/battle/arena/desert.jpg',
    size: Size(1024, 1536),
    rivalSpot: Offset(748, 733),
    mySpot: Offset(328, 1175),
    floor: Color(0xFFDD9341),
  );

  static const snow = BattleArena(
    asset: 'assets/battle/arena/snow.jpg',
    size: Size(1024, 1536),
    rivalSpot: Offset(748, 719),
    mySpot: Offset(328, 1164),
    floor: Color(0xFFA0C8F0),
  );

  static const stadium = BattleArena(
    asset: 'assets/battle/arena/stadium.jpg',
    size: Size(1024, 1536),
    rivalSpot: Offset(742, 733),
    mySpot: Offset(328, 1175),
    floor: Color(0xFF2057B2),
    crowd: Rect.fromLTRB(0, 307, 1024, 568),
  );

  static const cave = BattleArena(
    asset: 'assets/battle/arena/cave.jpg',
    size: Size(1024, 1536),
    rivalSpot: Offset(737, 694),
    mySpot: Offset(328, 1167),
    floor: Color(0xFF49A645),
  );

  static const volcano = BattleArena(
    asset: 'assets/battle/arena/volcano.jpg',
    size: Size(1024, 1536),
    rivalSpot: Offset(748, 733),
    mySpot: Offset(328, 1180),
    floor: Color(0xFF7B5350),
  );

  static const all = [beach, meadow, forest, desert, snow, stadium, cave, volcano];

  static BattleArena forSeed(String seed) {
    var hash = 0x811c9dc5;
    for (final unit in seed.codeUnits) {
      hash = ((hash ^ unit) * 0x01000193) & 0xffffffff;
    }
    return all[hash % all.length];
  }
}

/// How an arena image sits on the screen: as wide as needed to fill the
/// screen, with the user's platform just above the controls ([myFeetY]).
/// Whatever is left below the art is the arena's floor color.
class ArenaGeometry {
  factory ArenaGeometry(BattleArena arena, Size screen, {required double myFeetY}) {
    final scale = math.max(screen.width / arena.size.width, myFeetY / arena.mySpot.dy);
    return ArenaGeometry._(
      arena,
      scale,
      Offset((screen.width - arena.size.width * scale) / 2, myFeetY - arena.mySpot.dy * scale),
    );
  }

  const ArenaGeometry._(this.arena, this.scale, this.origin);

  final BattleArena arena;
  final double scale;
  final Offset origin;

  Rect get imageRect => origin & (arena.size * scale);

  Offset map(Offset imagePoint) => origin + imagePoint * scale;

  Rect mapRect(Rect imageRect) =>
      Rect.fromPoints(map(imageRect.topLeft), map(imageRect.bottomRight));

  /// Sprite and effect scale: 1 when the image is 400 points wide.
  double get unit => scale * arena.size.width / 400;
}

/// A Pokémon's shadow: where it stands, how high it is, how visible.
@immutable
class ArenaShadow {
  const ArenaShadow({required this.base, required this.lift, required this.opacity});

  final Offset base;

  /// Height above the ground in points (0 when standing).
  final double lift;
  final double opacity;

  @override
  bool operator ==(Object other) =>
      other is ArenaShadow && other.base == base && other.lift == lift && other.opacity == opacity;

  @override
  int get hashCode => Object.hash(base, lift, opacity);
}

/// What the arena image can't do: the Pokémon's shadows and the crowd's
/// camera flashes on big moments ([flash], 0–1).
class ArenaOverlayPainter extends CustomPainter {
  ArenaOverlayPainter({required this.geometry, required this.shadows, required this.flash});

  final ArenaGeometry geometry;
  final List<ArenaShadow> shadows;
  final double flash;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = geometry.unit;
    for (final shadow in shadows) {
      if (shadow.opacity <= 0) continue;
      if (shadow.lift <= 0) {
        // Standing: a tight contact shadow right under the feet.
        canvas.drawOval(
          Rect.fromCenter(center: shadow.base, width: 74 * unit, height: 13 * unit),
          Paint()
            ..color = Colors.black.withValues(alpha: 0.32 * shadow.opacity)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, 2.5 * unit),
        );
      } else {
        // In the air: smaller and softer the higher it is.
        final k = (1 - shadow.lift / (90 * unit)).clamp(0.4, 1.0);
        canvas.drawOval(
          Rect.fromCenter(center: shadow.base, width: 64 * unit * k, height: 12 * unit * k),
          Paint()
            ..color = Colors.black.withValues(alpha: 0.22 * shadow.opacity * k)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4 * unit),
        );
      }
    }
    final crowd = geometry.arena.crowd;
    if (flash <= 0 || crowd == null) return;
    final stands = geometry.mapRect(crowd);
    final random = math.Random(42);
    for (var i = 0; i < 26; i++) {
      final p = Offset(
        stands.left + random.nextDouble() * stands.width,
        stands.top + random.nextDouble() * stands.height,
      );
      if (random.nextDouble() > flash) continue;
      final r = (2 + random.nextDouble() * 2.5) * unit;
      canvas
        ..drawCircle(
          p,
          r * 3,
          Paint()
            ..color = PopColors.white.withValues(alpha: 0.35 * flash)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 2),
        )
        ..drawCircle(p, r, Paint()..color = PopColors.white.withValues(alpha: 0.95 * flash));
    }
  }

  @override
  bool shouldRepaint(ArenaOverlayPainter old) =>
      old.flash != flash ||
      old.geometry.scale != geometry.scale ||
      !listEquals(old.shadows, shadows);
}

/// Name, status, HP gauge and team count of one side's active Pokémon,
/// drawn straight on the arena (no panel).
class BattleHud extends StatelessWidget {
  const BattleHud({
    super.key,
    required this.side,
    required this.field,
    required this.cast,
    required this.speed,
    required this.alignEnd,
  });

  final String side;
  final BattleField field;
  final BattleCast cast;
  final double speed;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final view = field.side(side);
    final slot = view.active;
    final team = cast.members[side] ?? const [];
    if (slot == null) return const SizedBox.shrink();
    final mon = view.mon(slot);
    final actor = BattleActor(side: side, slot: slot);
    final status = _statusLabel(context.l10n, mon.status);
    const shadow = [
      Shadow(color: Color(0xB3000000), blurRadius: 8),
      Shadow(color: Color(0x80000000), offset: Offset(0, 1)),
    ];

    final name = Flexible(
      child: Text(
        cast.nameOf(actor),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.2,
          height: 1.1,
          color: PopColors.white,
          shadows: shadow,
        ),
      ),
    );
    final tag = status == null
        ? null
        : Container(
            margin: const EdgeInsets.symmetric(horizontal: 6),
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
            decoration: BoxDecoration(
              color: FxColors.status(mon.status),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              status,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.4,
                color: PopColors.white,
              ),
            ),
          );

    // A Mega keeps a mark even when it has no sprite of its own.
    final mega = (mon.form?.contains('-mega') ?? false)
        ? Container(
            margin: EdgeInsets.only(left: alignEnd ? 0 : 6, right: alignEnd ? 6 : 0),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(color: FxColors.mega, borderRadius: BorderRadius.circular(4)),
            child: Text(
              context.l10n.battleMegaTag,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.6,
                color: PopColors.white,
              ),
            ),
          )
        : null;

    return Column(
      crossAxisAlignment: alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: alignEnd ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: alignEnd ? [?tag, ?mega, name] : [name, ?mega, ?tag],
        ),
        const SizedBox(height: 7),
        HpGauge(hp: mon.hp, speed: speed, alignEnd: alignEnd),
        const SizedBox(height: 7),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < team.length; i++)
              Padding(
                padding: EdgeInsets.only(left: alignEnd ? 4 : 0, right: alignEnd ? 0 : 4),
                child: CustomPaint(
                  size: const Size.square(15),
                  painter: _BallPainter(fainted: view.mons[i]?.fainted ?? false),
                ),
              ),
          ],
        ),
      ],
    );
  }

  static String? _statusLabel(AppLocalizations l10n, String? status) => switch (status) {
    'brn' => l10n.battleStatusBrn,
    'par' => l10n.battleStatusPar,
    'psn' || 'tox' => l10n.battleStatusPsn,
    'slp' => l10n.battleStatusSlp,
    'frz' => l10n.battleStatusFrz,
    _ => null,
  };
}

/// One team member in the HUD: a Poké Ball, greyed out once it fainted.
class _BallPainter extends CustomPainter {
  const _BallPainter({required this.fainted});

  final bool fainted;

  static const _red = Color(0xFFEE4035);
  static const _ink = Color(0xFF1C1B22);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.width / 2;
    final circle = Rect.fromCircle(center: center, radius: r - 0.75);
    final top = fainted ? const Color(0xFF8C8A96) : _red;
    final bottom = fainted ? const Color(0xFFB9B7C2) : PopColors.white;
    final alpha = fainted ? 0.55 : 1.0;
    canvas
      ..drawArc(circle, math.pi, math.pi, true, Paint()..color = top.withValues(alpha: alpha))
      ..drawArc(circle, 0, math.pi, true, Paint()..color = bottom.withValues(alpha: alpha))
      ..drawCircle(
        center,
        r - 0.75,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = _ink.withValues(alpha: alpha),
      )
      ..drawLine(
        Offset(center.dx - r + 1, center.dy),
        Offset(center.dx + r - 1, center.dy),
        Paint()
          ..strokeWidth = 1.5
          ..color = _ink.withValues(alpha: alpha),
      )
      ..drawCircle(center, r * 0.34, Paint()..color = _ink.withValues(alpha: alpha))
      ..drawCircle(center, r * 0.2, Paint()..color = bottom.withValues(alpha: alpha));
  }

  @override
  bool shouldRepaint(_BallPainter old) => old.fainted != fainted;
}

/// HP gauge with a damage trail: on a hit the bar drops at once and the lost
/// part lingers in white before draining, so it reads how hard the hit was.
class HpGauge extends StatefulWidget {
  const HpGauge({super.key, required this.hp, required this.speed, required this.alignEnd});

  final double hp;
  final double speed;
  final bool alignEnd;

  @override
  State<HpGauge> createState() => _HpGaugeState();
}

class _HpGaugeState extends State<HpGauge> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  late double _from = widget.hp;
  late double _fill = widget.hp;
  late double _trail = widget.hp;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_tick);
  }

  @override
  void didUpdateWidget(HpGauge old) {
    super.didUpdateWidget(old);
    if (widget.hp == old.hp) return;
    _from = _fill;
    _trail = math.max(_trail, _fill);
    _controller
      ..duration = Duration(milliseconds: (1000 / widget.speed).round())
      ..forward(from: 0);
  }

  void _tick() {
    final t = _controller.value;
    final to = widget.hp;
    setState(() {
      if (to < _from) {
        _fill = _from + (to - _from) * Curves.easeOutCubic.transform((t / 0.3).clamp(0.0, 1.0));
        _trail =
            _trail +
            (to - _trail) * Curves.easeInOut.transform(((t - 0.45) / 0.55).clamp(0.0, 1.0));
      } else {
        _fill = _from + (to - _from) * Curves.easeOutCubic.transform(t);
        _trail = _fill;
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final percent = Text(
      context.formatPercent(_fill, decimals: 0),
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w800,
        color: PopColors.white,
        fontFeatures: [FontFeature.tabularFigures()],
        shadows: [
          Shadow(color: Color(0xB3000000), blurRadius: 8),
          Shadow(color: Color(0x80000000), offset: Offset(0, 1)),
        ],
      ),
    );
    final bar = SizedBox(
      width: 150,
      height: 8,
      child: CustomPaint(
        painter: _GaugePainter(fill: _fill, trail: _trail, alignEnd: widget.alignEnd),
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: widget.alignEnd
          ? [percent, const SizedBox(width: 8), bar]
          : [bar, const SizedBox(width: 8), percent],
    );
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter({required this.fill, required this.trail, required this.alignEnd});

  final double fill;
  final double trail;
  final bool alignEnd;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = Radius.circular(size.height / 3);
    Rect part(double value) {
      final width = size.width * value.clamp(0.0, 1.0);
      return alignEnd
          ? Rect.fromLTWH(size.width - width, 0, width, size.height)
          : Rect.fromLTWH(0, 0, width, size.height);
    }

    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(Offset.zero & size, radius),
        Paint()..color = const Color(0x66000000),
      )
      ..drawRRect(
        RRect.fromRectAndRadius(part(trail), radius),
        Paint()..color = PopColors.white.withValues(alpha: 0.75),
      )
      ..drawRRect(RRect.fromRectAndRadius(part(fill), radius), Paint()..color = FxColors.hp(fill));
    // A lighter top edge gives the bar some body.
    canvas.drawRect(
      Rect.fromLTWH(part(fill).left, 0, part(fill).width, size.height * 0.35),
      Paint()..color = PopColors.white.withValues(alpha: 0.22),
    );
    // Quarter marks.
    final tick = Paint()..color = const Color(0x55000000);
    for (final q in [0.25, 0.5, 0.75]) {
      canvas.drawRect(Rect.fromLTWH(size.width * q - 0.5, 0, 1, size.height), tick);
    }
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.fill != fill || old.trail != trail || old.alignEnd != alignEnd;
}
