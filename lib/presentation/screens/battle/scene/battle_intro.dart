// Battle intro: "Clash of types".
// A 1:1 translation of Darvy's prototype, on a 390 x 844 base canvas. Don't
// change its numbers by eye: compare with the reference frames.
//
// Adapted for the app: it can open onto the battle itself, drawn below it
// ([BattleIntro.revealBelow]), it can hold before the field opens until the
// battle is ready ([BattleIntro.holdBeforeOpen]), and its texts come from
// the app's translations.

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Tiempos en milisegundos. Es el único sitio donde se toca el ritmo.
class IntroTiming {
  static const double seam = 120; // aparece la línea de luz
  static const double rush = 380; // entran las olas
  static const double hit = 640; // chocan
  static const double freeze = 110; // fotograma congelado
  static const double reveal = 1900; // se revelan los Pokémon
  static const double open = 3050; // se abre el campo
  static const double land = 3560; // aterrizan
  static const double hud = 3680; // entran los marcadores
  static const double end = 4600;
  static const double opened = open + 560; // el campo ya se abrió (revealBelow)
  static const double impact = hit + freeze;
}

/// Momentos para disparar sonidos desde fuera.
enum IntroCue { rush, hit, reveal, open, land }

class IntroFighter {
  const IntroFighter({
    required this.name,
    required this.types,
    required this.art,
    this.typeIcon,
    this.flipArt = false,
    this.level = 50,
  });

  final String name;

  /// Identificadores de PokéAPI, el principal primero: ['fire', 'flying'].
  final List<String> types;

  /// Arte oficial de 475 px (other/official-artwork), con fondo transparente.
  final ImageProvider art;

  /// Icono blanco del tipo, en PNG. Opcional.
  final ImageProvider? typeIcon;

  /// El arte oficial suele mirar a la izquierda. El jugador debe mirar a la
  /// derecha, así que normalmente va en true para él y en false para el rival.
  final bool flipArt;
  final int level;
}

const Map<String, Color> kTypeColors = {
  'normal': Color(0xFFA8A77A),
  'fire': Color(0xFFEE8130),
  'water': Color(0xFF6390F0),
  'electric': Color(0xFFF7B500),
  'grass': Color(0xFF7AC74C),
  'ice': Color(0xFF96D9D6),
  'fighting': Color(0xFFC22E28),
  'poison': Color(0xFFA33EA1),
  'ground': Color(0xFFE2BF65),
  'flying': Color(0xFFA98FF3),
  'psychic': Color(0xFFF95587),
  'bug': Color(0xFFA6B91A),
  'rock': Color(0xFFB6A136),
  'ghost': Color(0xFF735797),
  'dragon': Color(0xFF6F35FC),
  'dark': Color(0xFF705746),
  'steel': Color(0xFF8E8EA8),
  'fairy': Color(0xFFD685AD),
};

/// Tipos distintos cuyos colores se confunden en pantalla.
const List<Set<String>> _lookAlike = [
  {'fire', 'fighting'},
  {'water', 'ice'},
  {'grass', 'bug'},
  {'flying', 'dragon', 'ghost', 'poison'},
  {'psychic', 'fairy'},
  {'normal', 'ground', 'rock'},
];

class _Side {
  const _Side(this.type, this.negative);
  final String type;

  /// Fondo oscuro y silueta brillante, para cuando los colores coinciden.
  final bool negative;

  Color get color => kTypeColors[type] ?? const Color(0xFFA8A77A);
  Color get lit => type == 'electric'
      ? const Color(0xFFFFD21E)
      : HSLColor.fromColor(
          color,
        ).withLightness((HSLColor.fromColor(color).lightness + 0.08).clamp(0.0, 0.82)).toColor();

  List<Color> get gradient {
    if (negative) {
      return const [Color(0xFF3A3450), Color(0xFF211D30), Color(0xFF0D0B14)];
    }
    if (type == 'electric') {
      return const [Color(0xFFFFE96B), Color(0xFFF7C51E), Color(0xFFD98A00)];
    }
    if (type == 'fire') {
      return const [Color(0xFFFF8A4C), Color(0xFFF4502B), Color(0xFFA81E12)];
    }
    final h = HSLColor.fromColor(color);
    return [
      h.withLightness((h.lightness + 0.14).clamp(0.0, 0.86)).toColor(),
      h.toColor(),
      h.withLightness((h.lightness - 0.22).clamp(0.12, 1.0)).toColor(),
    ];
  }

  Color get streakDark => type == 'electric'
      ? const Color(0xFF965400)
      : type == 'fire'
      ? const Color(0xFF5C0A08)
      : gradient[2];
}

bool _clash(String a, String b) => a == b || _lookAlike.any((g) => g.contains(a) && g.contains(b));

/// 1) tipo principal, 2) segundo tipo del rival, 3) rival en negativo.
_Side _rivalSide(IntroFighter player, IntroFighter rival) {
  final mine = player.types.first;
  for (final t in rival.types) {
    if (!_clash(mine, t)) return _Side(t, false);
  }
  return _Side(rival.types.first, true);
}

class BattleIntro extends StatefulWidget {
  const BattleIntro({
    super.key,
    required this.player,
    required this.rival,
    this.onCue,
    this.onFinished,
    this.showHud = true,
    this.fontFamily = 'Plus Jakarta Sans',
    this.debugTime,
    this.revealBelow = false,
    this.holdBeforeOpen = false,
    this.onHold,
    this.semanticLabel,
    this.startMessage = '¡Comienza el combate!',
    this.levelLabel = 'Nv.',
  });

  final IntroFighter player;
  final IntroFighter rival;
  final ValueChanged<IntroCue>? onCue;
  final VoidCallback? onFinished;

  /// Ponlo en false si la pantalla de batalla ya dibuja sus marcadores.
  final bool showHud;
  final String fontFamily;

  /// Congela la animación en un milisegundo concreto. Solo para comparar.
  final double? debugTime;

  /// When the field opens, the colors part onto whatever is drawn below
  /// the intro (the battle, at its start), taking their Pokémon with them,
  /// instead of landing them on the prototype's field. It finishes once
  /// the field is open ([IntroTiming.opened]).
  final bool revealBelow;

  /// Stops just before the field opens until this goes false (the battle
  /// isn't ready yet).
  final bool holdBeforeOpen;

  /// Called when the intro stops to wait.
  final VoidCallback? onHold;
  final String? semanticLabel;
  final String startMessage;
  final String levelLabel;

  @override
  State<BattleIntro> createState() => _BattleIntroState();
}

class _BattleIntroState extends State<BattleIntro> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: IntroTiming.end.round()),
  );
  _IntroImages? _images;
  final Set<IntroCue> _fired = {};
  bool _loading = false;

  static const Map<IntroCue, double> _cueAt = {
    IntroCue.rush: IntroTiming.rush - 100,
    IntroCue.hit: IntroTiming.hit,
    IntroCue.reveal: IntroTiming.reveal,
    IntroCue.open: IntroTiming.open,
    IntroCue.land: IntroTiming.land,
  };

  @override
  void initState() {
    super.initState();
    _c.addListener(_onTick);
    _c.addStatusListener((s) {
      if (s == AnimationStatus.completed && !_done) {
        _done = true;
        widget.onFinished?.call();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loading) return;
    _loading = true;
    _load();
  }

  Future<void> _load() async {
    final config = createLocalImageConfiguration(context);
    final r = await Future.wait<ui.Image?>([
      _resolve(widget.player.art, config),
      _resolve(widget.rival.art, config),
      _resolve(widget.player.typeIcon, config),
      _resolve(widget.rival.typeIcon, config),
    ]);
    final images = _IntroImages(r[0], r[1], r[2], r[3]);
    if (!mounted) {
      images.dispose();
      return;
    }
    setState(() => _images = images);
    final fixed = widget.debugTime;
    if (fixed != null) {
      _c.value = fixed / IntroTiming.end;
    } else {
      unawaited(_c.forward(from: 0));
    }
  }

  Future<ui.Image?> _resolve(ImageProvider? p, ImageConfiguration config) {
    if (p == null) return Future<ui.Image?>.value();
    final done = Completer<ui.Image?>();
    final stream = p.resolve(config);
    late final ImageStreamListener l;
    l = ImageStreamListener(
      (info, _) {
        if (!done.isCompleted) done.complete(info.image.clone());
        info.dispose();
        stream.removeListener(l);
      },
      onError: (_, _) {
        if (!done.isCompleted) done.complete(null);
        stream.removeListener(l);
      },
    );
    stream.addListener(l);
    return done.future.timeout(
      const Duration(seconds: 5),
      onTimeout: () {
        stream.removeListener(l);
        return null;
      },
    );
  }

  /// Where the intro waits for the battle: just before the field opens.
  static const _holdAt = (IntroTiming.open - 40) / IntroTiming.end;
  var _done = false;

  @override
  void didUpdateWidget(BattleIntro oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.holdBeforeOpen &&
        !widget.holdBeforeOpen &&
        _images != null &&
        widget.debugTime == null &&
        !_c.isAnimating &&
        !_c.isCompleted) {
      _c.forward();
    }
  }

  void _onTick() {
    if (widget.debugTime != null) return;
    if (widget.holdBeforeOpen && _c.isAnimating && _c.value >= _holdAt) {
      _c.stop();
      widget.onHold?.call();
    }
    final t = _c.value * IntroTiming.end;
    if (widget.revealBelow && t >= IntroTiming.opened && !_done) {
      _done = true;
      _c.stop();
      widget.onFinished?.call();
      return;
    }
    _cueAt.forEach((cue, at) {
      if (widget.revealBelow && cue == IntroCue.land) return;
      if (t < at || !_fired.add(cue)) return;
      // Al saltar la entrada no se disparan de golpe los avisos atrasados.
      if (t - at > 150) return;
      widget.onCue?.call(cue);
      if (cue == IntroCue.hit || cue == IntroCue.reveal) {
        HapticFeedback.heavyImpact();
      } else if (cue == IntroCue.land) {
        HapticFeedback.mediumImpact();
      }
    });
  }

  void _skip() {
    if (_images == null || widget.debugTime != null || widget.holdBeforeOpen) return;
    const from = IntroTiming.open / IntroTiming.end;
    if (_c.value < from) _c.forward(from: from);
  }

  @override
  void dispose() {
    _c.dispose();
    _images?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final images = _images;
    if (images == null) return const ColoredBox(color: Color(0xFF0E0D12));
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _skip,
      child: Semantics(
        label:
            widget.semanticLabel ??
            'Comienza el combate: ${widget.player.name} contra '
                '${widget.rival.name}',
        child: RepaintBoundary(
          child: CustomPaint(
            size: Size.infinite,
            painter: _IntroPainter(
              clock: _c,
              images: images,
              player: widget.player,
              rival: widget.rival,
              showHud: widget.showHud,
              font: widget.fontFamily,
              calm: MediaQuery.of(context).disableAnimations,
              revealBelow: widget.revealBelow,
              startMessage: widget.startMessage,
              levelLabel: widget.levelLabel,
            ),
          ),
        ),
      ),
    );
  }
}

class _IntroImages {
  _IntroImages(this.player, this.rival, this.playerIcon, this.rivalIcon);
  final ui.Image? player, rival, playerIcon, rivalIcon;

  void dispose() {
    player?.dispose();
    rival?.dispose();
    playerIcon?.dispose();
    rivalIcon?.dispose();
  }
}

class _IntroPainter extends CustomPainter {
  _IntroPainter({
    required this.clock,
    required this.images,
    required this.player,
    required this.rival,
    required this.showHud,
    required this.font,
    required this.calm,
    required this.revealBelow,
    required this.startMessage,
    required this.levelLabel,
  }) : me = _Side(player.types.first, false),
       foe = _rivalSide(player, rival),
       super(repaint: clock);

  final Animation<double> clock;
  final _IntroImages images;
  final IntroFighter player, rival;
  final bool showHud;
  final String font;

  /// Accesibilidad: sin destellos, sin sacudida y sin fotograma congelado.
  final bool calm;
  final _Side me, foe;
  final bool revealBelow;
  final String startMessage;
  final String levelLabel;

  static const double _w = 390, _h = 844, _cx = 195, _cy = 422;
  static const double _ang = -0.42, _tau = math.pi * 2, _l = 1100;
  static const Color _ink = Color(0xFF1C1B22);
  static const Color _night = Color(0xFF0E0D12);
  static const Color _white = Color(0xFFFFFFFF);
  static const Offset _feetMe = Offset(112, 612), _feetFoe = Offset(282, 372);

  final Map<String, TextPainter> _texts = {};

  // ---------- utilidades ----------
  static double _cl(double x) => x < 0 ? 0 : (x > 1 ? 1 : x);
  static double _mix(double a, double b, double p) => a + (b - a) * p;
  static double _inX(double p) => p * p * p * p;
  static double _outX(double p) => 1 - math.pow(1 - p, 4).toDouble();
  static double _io(double p) =>
      p < 0.5 ? 4 * p * p * p : 1 - math.pow(-2 * p + 2, 3).toDouble() / 2;
  static double _back(double p) =>
      1 + 2.4 * math.pow(p - 1, 3).toDouble() + 1.4 * math.pow(p - 1, 2).toDouble();

  /// Ruido determinista: el mismo fotograma sale siempre igual.
  static double _rnd(double n) {
    final x = math.sin(n * 127.1 + 311.7) * 43758.5453;
    return x - x.floorToDouble();
  }

  static double _dec(double s, double d) =>
      (s < 0 || s > d) ? 0 : math.pow(1 - s / d, 2).toDouble();
  static Color _a(Color c, double o) => c.withAlpha((_cl(o) * 255).round());
  static Paint _fill(Color c) => Paint()
    ..color = c
    ..isAntiAlias = true;

  TextPainter _text(String s, double size, Color c, FontWeight w, {bool italic = false}) {
    return _texts.putIfAbsent(
      '$s|$size|${c.hashCode}|${w.hashCode}|$italic',
      () => TextPainter(
        text: TextSpan(
          text: s,
          style: TextStyle(
            fontFamily: font,
            fontSize: size,
            fontWeight: w,
            fontStyle: italic ? FontStyle.italic : FontStyle.normal,
            color: c,
            height: 1,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout(),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock.value * IntroTiming.end;
    final scale = math.max(size.width / _w, size.height / _h);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    // Once the field opens onto the battle below, nothing covers it.
    if (!revealBelow || t < IntroTiming.open) {
      canvas.drawRect(Offset.zero & size, _fill(_night));
    }
    canvas.translate((size.width - _w * scale) / 2, (size.height - _h * scale) / 2);
    canvas.scale(scale);
    _scene(canvas, t);
    canvas.restore();
  }

  void _scene(Canvas g, double t) {
    double k(double a, double b) => _cl((t - a) / (b - a));
    const hitEnd = IntroTiming.impact;
    final sinceHit = t - hitEnd;
    final sinceRev = t - IntroTiming.reveal;
    final sinceLand = t - IntroTiming.land;
    final open = _io(k(IntroTiming.open, IntroTiming.open + 520));

    // Cámara: sacudida que se apaga y empujón de zoom.
    final f = (t / 28).floorToDouble();
    final sh = calm
        ? 0.0
        : 22 * _dec(sinceHit, 520) + 13 * _dec(sinceRev, 380) + 7 * _dec(sinceLand, 260);
    final zoom = 1 + 0.10 * _dec(sinceHit, 600) + 0.09 * _dec(sinceRev, 480);

    g.save();
    g.translate(_cx + (_rnd(f) - 0.5) * 2 * sh, _cy + (_rnd(f + 99) - 0.5) * 2 * sh);
    g.rotate((_rnd(f + 7) - 0.5) * sh * 0.0022);
    g.scale(zoom);
    g.translate(-_cx, -_cy);

    if (t >= IntroTiming.open && !revealBelow) _arena(g, k);
    if (t < IntroTiming.hit) _tension(g, k);

    final rush = _inX(k(IntroTiming.rush, IntroTiming.hit));
    final recoil = 16 * math.sin(math.pi * k(hitEnd, hitEnd + 300));
    if (t >= IntroTiming.rush && open < 1) {
      _slab(g, t, -1, foe, rush, recoil, open);
      _slab(g, t, 1, me, rush, recoil, open);
    }
    if (t >= IntroTiming.reveal + 60 && open < 1) {
      final p = _outX(k(IntroTiming.reveal + 60, IntroTiming.reveal + 400));
      _title(g, t, rival.name.toUpperCase(), -1, p, open);
      _title(g, t, player.name.toUpperCase(), 1, p, open);
    }
    if (t >= hitEnd) {
      _fighter(g, t, k, -1);
      _fighter(g, t, k, 1);
      _seam(g, t, k, sinceHit, sinceRev);
      _debris(g, t, sinceHit, open);
    }
    _ring(g, sinceHit, 620, 520, 34);
    _ring(g, sinceHit - 90, 620, 420, 12);
    _ring(g, sinceRev, 480, 460, 20);
    if (!revealBelow) _dust(g, sinceLand);
    _versus(g, k, open);
    g.restore();

    _tag(g, k, rival.name, images.rivalIcon, foe.color, -1);
    _tag(g, k, player.name, images.playerIcon, me.color, 1);
    if (showHud) {
      _hud(g, t, k, rival, -1, 0);
      _hud(g, t, k, player, 1, 90);
      _message(g, k);
    }

    if (calm) return;
    if (t >= IntroTiming.hit && t < hitEnd) _impactFrame(g);
    final fl = math.max(0.85 * _dec(sinceHit, 170), 0.7 * _dec(sinceRev, 150));
    if (fl > 0) {
      g.drawRect(const Rect.fromLTWH(0, 0, _w, _h), _fill(_a(_white, fl)));
    }
  }

  void _arena(Canvas g, double Function(double, double) k) {
    final pull = _mix(1.18, 1, _outX(k(IntroTiming.open, IntroTiming.land + 300)));
    g.save();
    g.translate(_cx, _cy);
    g.scale(pull);
    g.translate(-_cx, -_cy);
    g.drawRect(const Rect.fromLTWH(-60, -60, _w + 120, 420), _fill(const Color(0xFF9DBBFF)));
    g.drawCircle(const Offset(300, 190), 170, _fill(_a(_white, 0.28)));
    g.drawCircle(const Offset(300, 190), 105, _fill(_a(_white, 0.28)));
    g.drawPath(
      Path()
        ..moveTo(-60, 330)
        ..quadraticBezierTo(60, 215, 190, 305)
        ..quadraticBezierTo(310, 225, 460, 320)
        ..lineTo(460, 420)
        ..lineTo(-60, 420)
        ..close(),
      _fill(const Color(0xFF6FA8C9)),
    );
    g.drawRect(const Rect.fromLTWH(-60, 322, _w + 120, 620), _fill(const Color(0xFF9BDB7A)));
    for (var i = 0; i < 6; i++) {
      g.drawRect(
        Rect.fromLTWH(-60, 340.0 + i * i * 17 + i * 20, _w + 120, 9.0 + i * 7),
        _fill(const Color(0xFF8ACD68)),
      );
    }
    final gr = _back(k(IntroTiming.open + 120, IntroTiming.land));
    void platform(Offset q, double r) {
      Rect oval(Offset c, double m) =>
          Rect.fromCenter(center: c, width: 2 * r * m * gr, height: 2 * r * 0.31 * m * gr);
      g.drawOval(oval(q.translate(0, 9), 1), _fill(const Color(0xFF5FA646)));
      g.drawOval(oval(q, 1), _fill(const Color(0xFFC6EFAE)));
      g.drawOval(
        Rect.fromCenter(center: q, width: 2 * r * 0.72 * gr, height: 2 * r * 0.21 * gr),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = _a(_white, 0.75),
      );
    }

    platform(_feetFoe, 96);
    platform(_feetMe, 128);
    g.restore();
  }

  void _tension(Canvas g, double Function(double, double) k) {
    final p = _outX(k(IntroTiming.seam, IntroTiming.rush + 60));
    if (p <= 0) return;
    g.save();
    g.translate(_cx, _cy);
    g.rotate(_ang);
    final r = Rect.fromLTWH(-330 * p, -1.2, 660 * p, 2.4);
    g.drawRect(r, _fill(_white)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9));
    g.drawRect(r, _fill(_a(_white, 0.95)));
    g.restore();
  }

  void _slab(Canvas g, double t, int side, _Side look, double rush, double recoil, double open) {
    final top = side < 0;
    g.save();
    g.translate(_cx, _cy);
    g.rotate(_ang);
    g.translate(-side * open * 900, side * ((1 - rush) * 640 + recoil + open * 120));
    g.clipRect(Rect.fromLTWH(-_l, top ? -_l : 0, 2 * _l, _l));
    g.drawRect(
      const Rect.fromLTWH(-_l, -_l, 2 * _l, 2 * _l),
      Paint()
        ..shader = ui.Gradient.linear(Offset.zero, Offset(0, side * 520.0), look.gradient, const [
          0,
          0.45,
          1,
        ]),
    );
    // Círculos de la app.
    final c = Offset(top ? 60 : -60, side * 215.0);
    final ringColor = look.negative ? _a(look.lit, 0.11) : _a(_white, 0.13);
    const radii = [250.0, 180.0, 112.0];
    for (var i = 0; i < 3; i++) {
      g.drawCircle(c, radii[i] * (1 + 0.04 * math.sin(t / 260 + i)), _fill(ringColor));
    }
    // Líneas de velocidad.
    for (var n = 0; n < 34; n++) {
      final i = n.toDouble();
      final len = 90 + _rnd(i + 5) * 260;
      final v = 1.1 + _rnd(i + 9) * 1.9;
      final x = ((_rnd(i) * 1300 + t * v * 0.62) % 1300) - 650;
      final y = side * (14 + _rnd(i + 40) * 500);
      final h = 1.5 + _rnd(i + 70) * 5;
      final Color color;
      if (look.negative) {
        color = n % 3 != 0 ? _a(look.lit, 0.34) : _a(_white, 0.16);
      } else {
        color = n % 3 != 0 ? _a(_white, 0.20) : _a(look.streakDark, 0.29);
      }
      g.drawPath(
        Path()
          ..moveTo(-side * x, y)
          ..lineTo(-side * (x - len * 0.5), y - h)
          ..lineTo(-side * (x - len), y)
          ..lineTo(-side * (x - len * 0.5), y + h)
          ..close(),
        _fill(color),
      );
    }
    g.restore();
  }

  void _title(Canvas g, double t, String s, int side, double p, double open) {
    final top = side < 0;
    final tp = _text(s, 92, _a(_white, 0.20), FontWeight.w800);
    final base = tp.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    final dr = (t - IntroTiming.reveal) * 0.028;
    g.save();
    g.translate(_cx, _cy);
    g.rotate(_ang);
    g.translate(-side * open * 900, 0);
    g.clipRect(Rect.fromLTWH(-_l, top ? -_l : 0, 2 * _l, _l));
    g.skew(-0.16, 0);
    for (var i = 0; i < 3; i++) {
      final x = side * (40 - dr * 1.6) * (i.isOdd ? -1 : 1) + side * (1 - p) * 500;
      final y = side * (top ? 128.0 + i * 104 : 200.0 + i * 104);
      tp.paint(g, Offset(x - tp.width / 2, y - base));
    }
    g.restore();
  }

  void _sprite(
    Canvas g,
    ui.Image? img,
    Offset at,
    double s,
    bool flip, {
    Color? tint,
    double alpha = 1,
  }) {
    if (img == null || alpha <= 0) return;
    final paint = Paint()
      ..isAntiAlias = true
      ..filterQuality = FilterQuality.medium;
    if (tint != null) {
      paint.colorFilter = ColorFilter.mode(_a(tint, alpha), BlendMode.srcIn);
    }
    g.save();
    g.translate(at.dx, at.dy);
    if (flip) g.scale(-1, 1);
    g.drawImageRect(
      img,
      Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
      Rect.fromCenter(center: Offset.zero, width: s, height: s),
      paint,
    );
    g.restore();
  }

  void _fighter(Canvas g, double t, double Function(double, double) k, int side) {
    const hitEnd = IntroTiming.impact;
    const dark = Color(0xFF121117);
    final top = side < 0;
    final img = top ? images.rival : images.player;
    final flip = (top ? rival : player).flipArt;
    final look = top ? foe : me;
    final sinceRev = t - IntroTiming.reveal;
    final sinceLand = t - IntroTiming.land;

    final inn = _outX(k(hitEnd + 40, hitEnd + 420));
    final drift = (math.min(t, IntroTiming.open) - hitEnd) * 0.011;
    final rev = t >= IntroTiming.reveal;
    final punch = rev ? 0.16 * _dec(sinceRev, 420) : 0.0;
    var x = (top ? 262.0 : 128.0) - side * (1 - inn) * 460 + side * drift;
    var y = (top ? 238.0 : 640.0) - side * (1 - inn) * 60;
    var s = (top ? 404.0 : 400.0) * (rev ? 1 : 1.2) * (1 + punch + drift * 0.0022);

    // Viaje hasta la plataforma y rebote al caer.
    final q = top ? _feetFoe : _feetMe;
    final fs = top ? 208.0 : 214.0;
    final trip = revealBelow ? 0.0 : k(IntroTiming.open, IntroTiming.land);
    if (revealBelow && t >= IntroTiming.open) {
      // The same way out as its color (see _slab), on the turned axes.
      final o = _io(k(IntroTiming.open, IntroTiming.open + 520));
      final along = -side * o * 900, across = side * o * 120;
      x += along * math.cos(_ang) - across * math.sin(_ang);
      y += along * math.sin(_ang) + across * math.cos(_ang);
    }
    final e = _io(trip);
    var sx = 1.0, sy = 1.0;
    if (trip > 0) {
      final base = fs * (top ? 0.36 : 0.40);
      x = _mix(x, q.dx, e);
      y = _mix(y, q.dy - base, e) - math.sin(math.pi * trip) * 70;
      s = _mix(s, fs, e);
      final sq = sinceLand > 0 ? math.exp(-sinceLand / 110) * math.cos(sinceLand / 48) * 0.2 : 0.0;
      sx = 1 + sq;
      sy = 1 - sq;
      y += (1 - sy) * base;
    }
    if (sinceLand > 400) {
      y += math.sin((sinceLand - 400) / 330 + (top ? 1 : 0)) * 1.6;
    }

    g.save();
    g.translate(x, y);
    g.scale(sx, sy);
    if (trip >= 1) {
      g.drawOval(
        Rect.fromCenter(
          center: Offset(0, (top ? 0.37 : 0.41) * s),
          width: s * 0.64,
          height: s * 0.12,
        ),
        _fill(_a(const Color(0xFF16330C), 0.22)),
      );
    }
    if (trip < 1) {
      // Contorno de luz (silueta) o sombra dura (revelado).
      final o = 7 * (1 - e);
      _sprite(
        g,
        img,
        Offset(side * o * (rev ? 1.6 : 0.7), rev ? o : -o * 0.5),
        s,
        flip,
        tint: rev ? (look.negative ? look.lit : dark) : _white,
        alpha: rev ? 1 : 0.92,
      );
    }
    _sprite(g, img, Offset.zero, s, flip, tint: rev ? null : (look.negative ? look.lit : dark));
    if (rev && !calm) {
      _sprite(g, img, Offset.zero, s, flip, tint: _white, alpha: _dec(sinceRev, 200));
    }
    g.restore();
  }

  void _seam(
    Canvas g,
    double t,
    double Function(double, double) k,
    double sinceHit,
    double sinceRev,
  ) {
    final seam = 1 - k(IntroTiming.open, IntroTiming.open + 200);
    if (seam <= 0) return;
    final pw = 1 + 2.2 * _dec(sinceHit, 420) + 1.8 * _dec(sinceRev, 360);
    final b = (t / 55).floorToDouble();
    Path bolt(double seed, double amp) {
      final p = Path();
      for (var i = 0; i <= 26; i++) {
        final x = -325.0 + i * 25;
        final y = (_rnd(seed + i * 3.7) - 0.5) * amp;
        i == 0 ? p.moveTo(x, y) : p.lineTo(x, y);
      }
      return p;
    }

    void stroke(Path p, double w, Color c, Color glow, double sigma) {
      Paint line(Color color) => Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = w
        ..color = color;
      g.drawPath(p, line(_a(glow, seam))..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma));
      g.drawPath(p, line(_a(c, seam)));
    }

    g.save();
    g.translate(_cx, _cy);
    g.rotate(_ang);
    const pale = Color(0xFFFFF6BF), gold = Color(0xFFFFD21E);
    final wide = math.min(pw, 1.6);
    stroke(bolt(b * 13, 15), 7 * pw, _white, const Color(0xFFFFF3A8), 13);
    stroke(bolt(b * 17 + 3, 62 * wide), 2, pale, gold, 5);
    stroke(bolt(b * 23 + 8, 40 * wide), 2, pale, gold, 5);
    g.restore();
  }

  void _debris(Canvas g, double t, double sinceHit, double open) {
    final ca = math.cos(_ang), sa = math.sin(_ang);
    final colors = [_white, me.gradient[0], foe.gradient[0], _ink];
    if (sinceHit > 0 && sinceHit < 1100) {
      for (var n = 0; n < 46; n++) {
        final i = n.toDouble();
        final p = sinceHit / (500 + _rnd(i) * 600);
        if (p >= 1) continue;
        final a = _rnd(i + 20) * _tau;
        final d = _outX(p) * (120 + _rnd(i + 31) * 330);
        final along = (_rnd(i + 12) - 0.5) * 300;
        final z = (4 + _rnd(i + 50) * 12) * (1 - p);
        g.save();
        g.translate(
          _cx + ca * along + math.cos(a) * d,
          _cy + sa * along + math.sin(a) * d + p * p * 90,
        );
        g.rotate(a + p * 7);
        g.drawPath(
          Path()
            ..moveTo(z * 1.5, 0)
            ..lineTo(-z * 0.6, z * 0.6)
            ..lineTo(-z * 0.4, -z * 0.7)
            ..close(),
          _fill(colors[n % 4]),
        );
        g.restore();
      }
    }
    if (open >= 1) return;
    for (var n = 0; n < 22; n++) {
      final i = n.toDouble();
      final life = 900 + _rnd(i) * 900;
      final p = ((t + _rnd(i + 3) * 2000) % life) / life;
      final x = _rnd(i + 60) * _w + math.sin(p * 6 + i) * 12;
      final y = _mix(400, -20, p) - (x - _cx) * 0.45;
      g.drawCircle(
        Offset(x, y),
        1.2 + _rnd(i + 80) * 2.4,
        _fill(_a(n.isOdd ? const Color(0xFFFFD98A) : _white, (1 - p) * (1 - open) * 0.9)),
      );
    }
  }

  void _ring(Canvas g, double s, double d, double r, double w) {
    if (s <= 0 || s >= d) return;
    final left = 1 - s / d;
    g.drawCircle(
      const Offset(_cx, _cy),
      r * _outX(s / d),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * left + 1
        ..color = _a(_white, left),
    );
  }

  void _dust(Canvas g, double s) {
    if (s <= 0 || s >= 420) return;
    final p = s / 420;
    void puff(Offset q, double r0, double size) {
      for (var i = 0; i < 10; i++) {
        final a = i / 10 * _tau;
        final r = r0 * (0.55 + 0.6 * _outX(p));
        g.drawCircle(
          Offset(q.dx + math.cos(a) * r, q.dy + math.sin(a) * r * 0.3 - p * 12),
          size * (1 - p),
          _fill(_a(_white, 1 - p)),
        );
      }
    }

    puff(_feetFoe, 96, 7);
    puff(_feetMe, 128, 9);
  }

  void _versus(Canvas g, double Function(double, double) k, double open) {
    final vs = k(IntroTiming.reveal + 180, IntroTiming.reveal + 400);
    if (vs <= 0 || open >= 1) return;
    final z = _mix(3.4, 1, _outX(vs)) * (1 - _io(k(IntroTiming.open, IntroTiming.open + 260)));
    if (z <= 0.001) return;
    final alpha = _cl(vs * 3);
    g.save();
    g.translate(_cx, _cy);
    g.rotate(_ang * 0.35);
    g.scale(z);
    final star = Path();
    for (var i = 0; i < 24; i++) {
      final r = i.isOdd ? 43.0 : 56.0;
      final a = i / 24 * _tau;
      final x = math.cos(a) * r, y = math.sin(a) * r;
      i == 0 ? star.moveTo(x, y) : star.lineTo(x, y);
    }
    star.close();
    g.drawPath(star, _fill(_a(_white, alpha)));
    g.drawCircle(Offset.zero, 39, _fill(_a(_ink, alpha)));
    if (alpha >= 0.5) {
      g.skew(-0.16, 0);
      final tp = _text('VS', 36, _white, FontWeight.w800);
      tp.paint(g, Offset(-tp.width / 2, 2 - tp.height / 2));
    }
    g.restore();
  }

  void _tag(
    Canvas g,
    double Function(double, double) k,
    String name,
    ui.Image? icon,
    Color color,
    int side,
  ) {
    final p = _outX(k(IntroTiming.reveal + 240, IntroTiming.reveal + 560));
    final q = _inX(k(IntroTiming.open - 60, IntroTiming.open + 160));
    if (p <= 0 || q >= 1) return;
    final top = side < 0;
    final tp = _text(name, 27, _white, FontWeight.w800);
    final w = tp.width + 84;
    final x = top ? _mix(-w - 20, 16, p) - q * 420 : _mix(_w + 20, _w - w - 16, p) + q * 420;
    final y = top ? 40.0 : 752.0;
    g.save();
    g.translate(x + 6, y);
    g.skew(-0.16, 0);
    g.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, w, 52), const Radius.circular(14)),
      _fill(_ink),
    );
    g.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(7, 7, 38, 38), const Radius.circular(10)),
      _fill(color),
    );
    g.restore();
    if (icon != null) {
      g.drawImageRect(
        icon,
        Rect.fromLTWH(0, 0, icon.width.toDouble(), icon.height.toDouble()),
        Rect.fromLTWH(x + 20, y + 16, 20, 20),
        Paint()..filterQuality = FilterQuality.medium,
      );
    }
    g.save();
    g.translate(x + 58, y + 27);
    g.skew(-0.16, 0);
    tp.paint(g, Offset(0, -tp.height / 2));
    g.restore();
  }

  void _hud(
    Canvas g,
    double t,
    double Function(double, double) k,
    IntroFighter who,
    int side,
    double delay,
  ) {
    final start = IntroTiming.hud + delay;
    if (t < start) return;
    final p = _back(k(start, start + 380));
    final top = side < 0;
    const w = 206.0;
    final x = top ? _mix(-230, 16, p) : _mix(_w + 20, _w - w - 16, p);
    final y = top ? 96.0 : 640.0;
    RRect box(double l, double tt, double ww, double h, double r) =>
        RRect.fromRectAndRadius(Rect.fromLTWH(l, tt, ww, h), Radius.circular(r));
    g.drawRRect(box(x, y + 5, w, 66, 22), _fill(_a(_ink, 0.16)));
    g.drawRRect(box(x, y, w, 66, 22), _fill(_white));
    final name = _text(who.name, 17, _ink, FontWeight.w800);
    name.paint(g, Offset(x + 16, y + 23 - name.height / 2));
    final lv = _text('$levelLabel ${who.level}', 13, const Color(0xFF4A4857), FontWeight.w700);
    lv.paint(g, Offset(x + w - 16 - lv.width, y + 23 - lv.height / 2));
    g.drawRRect(box(x + 16, y + 41, w - 32, 10, 5), _fill(const Color(0xFFE4E2EC)));
    final v = _outX(k(start + 200, start + 700));
    if (v > 0.06) {
      g.drawRRect(box(x + 16, y + 41, (w - 32) * v, 10, 5), _fill(const Color(0xFF4FB83A)));
    }
  }

  void _message(Canvas g, double Function(double, double) k) {
    final m = _outX(k(IntroTiming.hud + 160, IntroTiming.hud + 520));
    if (m <= 0) return;
    final y = _mix(_h + 20, 748, m);
    g.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(16, y, _w - 32, 72), const Radius.circular(24)),
      _fill(_ink),
    );
    final tp = _text(startMessage, 18, _white, FontWeight.w800);
    tp.paint(g, Offset(38, y + 37 - tp.height / 2));
  }

  /// Fotograma congelado del impacto, en blanco y negro.
  void _impactFrame(Canvas g) {
    g.drawRect(const Rect.fromLTWH(0, 0, _w, _h), _fill(_white));
    g.save();
    g.translate(_cx, _cy);
    g.rotate(_ang);
    final rays = Path();
    for (var n = 0; n < 54; n++) {
      final i = n.toDouble();
      final a = i / 54 * _tau + _rnd(i) * 0.09;
      final r0 = 70 + _rnd(i + 4) * 120 + math.cos(a).abs() * 90;
      final w = 0.012 + _rnd(i + 8) * 0.04;
      rays
        ..moveTo(math.cos(a) * r0, math.sin(a) * r0 * 0.6)
        ..lineTo(math.cos(a - w) * 700, math.sin(a - w) * 700)
        ..lineTo(math.cos(a + w) * 700, math.sin(a + w) * 700)
        ..close();
    }
    rays
      ..moveTo(-330, 0)
      ..lineTo(0, -9)
      ..lineTo(330, 0)
      ..lineTo(0, 9)
      ..close();
    g.drawPath(rays, _fill(_night));
    g.restore();
  }

  @override
  bool shouldRepaint(_IntroPainter old) =>
      old.images != images ||
      old.player != player ||
      old.rival != rival ||
      old.showHud != showHud ||
      old.calm != calm ||
      old.revealBelow != revealBelow;
}
