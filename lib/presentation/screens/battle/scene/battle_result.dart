// Battle end: the winner's color takes over the screen.
// A 1:1 translation of Darvy's prototype, on a 390 x 844 base canvas. Don't
// change its numbers by eye: compare with the reference frames.
//
// Adapted for the app: it can start where the battle ends, drawn over it
// ([BattleResult.overBattle]), with the winner's own animated sprite until
// the impact ([BattleResult.winnerOnStage]); standing members can show as
// animated sprites in the summary ([BattleResult.memberSprite]); the app's
// buttons go where the tap hint was ([BattleResult.footer]); and the texts
// come from the app's translations ([ResultTexts]).

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import 'package:pokedex/presentation/screens/battle/scene/battle_intro.dart' show kTypeColors;

/// Tiempos en milisegundos. Es el único sitio donde se toca el ritmo.
class ResultTiming {
  static const double blow = 120; // último golpe
  static const double faint = 650; // cae el perdedor
  static const double charge = 1120; // el ganador toma impulso
  static const double wave = 1450; // su color barre la pantalla
  static const double hit = 1700;
  static const double freeze = 110; // fotograma congelado
  static const double reveal = 2300; // se revela el ganador
  static const double title = 2430; // letra a letra
  static const double tag = 3080; // nombre del equipo
  static const double card = 3350; // ficha con el resumen
  static const double hint = 4500; // "Toca para continuar"
  static const double impact = hit + freeze;

  /// Where it starts over the app's battle, which has already shown the
  /// last blow and the faint: the world starts to go dark.
  static const double battleEnd = faint + 120;
}

/// The words of the result, translated by the app.
class ResultTexts {
  const ResultTexts({
    this.victory = '¡VICTORIA!',
    this.defeat = 'DERROTA',
    this.wins = _wins,
    this.standing = _standing,
    this.turns = _turns,
    this.mvp = 'Pokémon del combate',
    this.knockedOut = _knockedOut,
    this.hint = 'Toca para continuar',
    this.level = 'Nv.',
    this.summary = _summary,
  });

  final String victory;
  final String defeat;

  /// The rival's team won: "Gana {team}".
  final String Function(String team) wins;
  final String Function(int up, int total) standing;
  final String Function(int turns) turns;
  final String mvp;
  final String Function(int count) knockedOut;
  final String hint;
  final String level;

  /// What a screen reader says.
  final String Function(bool won, String team, int turns, String mvp) summary;

  static String _wins(String team) => 'Gana $team';
  static String _standing(int up, int total) => '$up de $total en pie';
  static String _turns(int turns) => '$turns turnos';
  static String _knockedOut(int count) =>
      count == 1 ? 'Debilitó a 1 rival' : 'Debilitó a $count rivales';
  static String _summary(bool won, String team, int turns, String mvp) =>
      '${won ? 'Victoria' : 'Derrota'}. Gana $team en $turns turnos. '
      'Pokémon del combate: $mvp. Toca para continuar.';
}

/// Momentos para disparar sonidos desde fuera.
/// [hint]: the footer starts to show, the moment the result is settled.
enum ResultCue { blow, faint, charge, hit, reveal, title, card, hint }

class ResultFighter {
  const ResultFighter({
    required this.name,
    required this.types,
    required this.art,
    this.flipArt = false,
    this.level = 50,
    this.hp = 0.28,
  });

  final String name;
  final List<String> types;

  /// Arte oficial de 475 px (other/official-artwork).
  final ImageProvider art;

  /// true para el Pokémon del jugador, que mira a la derecha.
  final bool flipArt;
  final int level;

  /// PS de 0 a 1. En el perdedor, los que tenía antes del último golpe.
  final double hp;
}

class ResultMember {
  const ResultMember({required this.type, required this.art, required this.standing});

  final String type;
  final ImageProvider art;

  /// false si terminó debilitado.
  final bool standing;
}

class BattleResult extends StatefulWidget {
  const BattleResult({
    super.key,
    required this.playerWon,
    required this.winner,
    required this.loser,
    required this.winnerTeam,
    required this.members,
    required this.turns,
    required this.mvpName,
    required this.mvpKos,
    this.onCue,
    this.onContinue,
    this.fontFamily = 'Plus Jakarta Sans',
    this.debugTime,
    this.overBattle = false,
    this.winnerOnStage,
    this.memberSprite,
    this.footer,
    this.texts = const ResultTexts(),
  });

  final bool playerWon;

  /// Los dos Pokémon que estaban en el campo al terminar.
  final ResultFighter winner, loser;
  final String winnerTeam;

  /// Equipo ganador, de 1 a 6, con los que siguen en pie primero.
  final List<ResultMember> members;
  final int turns;
  final String mvpName;
  final int mvpKos;
  final ValueChanged<ResultCue>? onCue;
  final VoidCallback? onContinue;
  final String fontFamily;

  /// Congela la animación en un milisegundo concreto. Solo para comparar.
  final double? debugTime;

  /// Drawn over the app's battle, which already showed the last blow: it
  /// starts at [ResultTiming.battleEnd], lets the battle show through until
  /// the impact and draws neither its own field nor its own HUDs.
  final bool overBattle;

  /// The winner as the battle shows it, laid out on a screen of the given
  /// size; it stays lit while the world goes dark, until the impact.
  final Widget Function(Size size)? winnerOnStage;

  /// An animated sprite for a standing member of the summary (by index),
  /// instead of its artwork.
  final Widget Function(int index)? memberSprite;

  /// Shown where the tap hint was, instead of it.
  final Widget? footer;
  final ResultTexts texts;

  @override
  State<BattleResult> createState() => _BattleResultState();
}

class _BattleResultState extends State<BattleResult> with SingleTickerProviderStateMixin {
  final ValueNotifier<double> _t = ValueNotifier<double>(0);
  // Created up front: made lazily, it would be created in dispose().
  late final Ticker _ticker;
  final Set<ResultCue> _fired = {};
  late double _base = widget.overBattle ? ResultTiming.battleEnd : 0;
  List<ui.Image?>? _images;
  bool _loading = false;

  static const Map<ResultCue, double> _cueAt = {
    ResultCue.blow: ResultTiming.blow,
    ResultCue.faint: ResultTiming.faint,
    ResultCue.charge: ResultTiming.charge,
    ResultCue.hit: ResultTiming.hit,
    ResultCue.reveal: ResultTiming.reveal,
    ResultCue.title: ResultTiming.title,
    ResultCue.card: ResultTiming.card,
    ResultCue.hint: ResultTiming.hint,
  };

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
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
    final images = await Future.wait<ui.Image?>([
      _resolve(widget.winner.art, config),
      _resolve(widget.loser.art, config),
      for (final m in widget.members) _resolve(m.art, config),
    ]);
    if (!mounted) {
      for (final i in images) {
        i?.dispose();
      }
      return;
    }
    setState(() => _images = images);
    final fixed = widget.debugTime;
    if (fixed != null) {
      _t.value = fixed;
    } else {
      unawaited(_ticker.start());
    }
  }

  Future<ui.Image?> _resolve(ImageProvider p, ImageConfiguration config) {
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
    // A picture that never arrives must not hold the whole result back.
    return done.future.timeout(
      const Duration(seconds: 4),
      onTimeout: () {
        stream.removeListener(l);
        return null;
      },
    );
  }

  void _onTick(Duration elapsed) {
    final t = _base + elapsed.inMicroseconds / 1000;
    _t.value = t;
    _cueAt.forEach((cue, at) {
      if (t < at || !_fired.add(cue)) return;
      // A skip jumps past cues; only the last one still matters.
      if (t - at > 150 && cue != ResultCue.hint) return;
      widget.onCue?.call(cue);
      if (cue == ResultCue.hit || cue == ResultCue.reveal) {
        HapticFeedback.heavyImpact();
      } else if (cue == ResultCue.blow) {
        HapticFeedback.mediumImpact();
      }
    });
  }

  /// Primer toque: salta al resumen. Con el resumen visible: continúa.
  void _tap() {
    if (_images == null || widget.debugTime != null) return;
    if (_t.value < ResultTiming.card) {
      _ticker.stop();
      _base = ResultTiming.card;
      _ticker.start();
    } else if (_t.value > ResultTiming.card + 500) {
      widget.onContinue?.call();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _t.dispose();
    for (final i in _images ?? const <ui.Image?>[]) {
      i?.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final images = _images;
    if (images == null) {
      // Over the battle, the field stays in view while the art loads.
      return widget.overBattle
          ? const SizedBox.expand()
          : const ColoredBox(color: Color(0xFF0E0D12));
    }
    Widget paint(_Layer layer) => CustomPaint(
      size: Size.infinite,
      painter: _ResultPainter(
        clock: _t,
        data: widget,
        images: images,
        calm: MediaQuery.of(context).disableAnimations,
        layer: layer,
      ),
    );
    final layered =
        widget.winnerOnStage != null || widget.memberSprite != null || widget.footer != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _tap,
      child: Semantics(
        button: true,
        label: widget.texts.summary(
          widget.playerWon,
          widget.winnerTeam,
          widget.turns,
          widget.mvpName,
        ),
        child: RepaintBoundary(
          child: !layered
              ? paint(_Layer.all)
              : LayoutBuilder(
                  builder: (context, constraints) => Stack(
                    children: [
                      Positioned.fill(child: paint(_Layer.below)),
                      ..._overlays(constraints.biggest),
                      // Flashes only: taps go through to the buttons.
                      Positioned.fill(child: IgnorePointer(child: paint(_Layer.above))),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  /// The app's widgets on the canvas: the winner on the battlefield until
  /// the impact, the summary's standing members, and the footer.
  List<Widget> _overlays(Size size) {
    final scale = math.max(size.width / _ResultPainter._w, size.height / _ResultPainter._h);
    final origin = Offset(
      (size.width - _ResultPainter._w * scale) / 2,
      (size.height - _ResultPainter._h * scale) / 2,
    );
    Offset at(Offset p) => origin + p * scale;
    double k(double t, double a, double b) => _ResultPainter._cl((t - a) / (b - a));
    final winner = widget.winnerOnStage;
    final member = widget.memberSprite;
    final footer = widget.footer;
    return [
      if (winner != null)
        Positioned.fill(
          child: ValueListenableBuilder<double>(
            valueListenable: _t,
            builder: (context, t, child) {
              if (t >= ResultTiming.hit) return const SizedBox.shrink();
              // The canvas' slow push-in, around its center.
              final zoom =
                  1 + 0.05 * _ResultPainter._io(k(t, ResultTiming.faint, ResultTiming.wave));
              return Transform.scale(scale: zoom, child: child);
            },
            child: Stack(children: [winner(size)]),
          ),
        ),
      if (member != null)
        for (final (i, m) in widget.members.indexed)
          if (m.standing)
            Positioned.fill(
              child: ValueListenableBuilder<double>(
                valueListenable: _t,
                builder: (context, t, child) {
                  const start = ResultTiming.card;
                  final s0 = start + 260 + i * 80;
                  if (t < s0) return const SizedBox.shrink();
                  final n = widget.members.length;
                  final y = _ResultPainter._mix(
                    _ResultPainter._h + 20,
                    582,
                    _ResultPainter._back(k(t, start, start + 450)),
                  );
                  final center = at(Offset(_ResultPainter._cx + (i - (n - 1) / 2) * 56, y + 78));
                  final side = 42 * scale;
                  return Stack(
                    children: [
                      Positioned(
                        left: center.dx - side / 2,
                        top: center.dy - side / 2,
                        width: side,
                        height: side,
                        child: Transform.scale(
                          scale: _ResultPainter._back(k(t, s0, s0 + 300)),
                          child: child,
                        ),
                      ),
                    ],
                  );
                },
                child: member(i),
              ),
            ),
      if (footer != null)
        Positioned(
          left: 0,
          right: 0,
          // Under the card, but never under the system's navigation bar.
          top: math.min(
            at(const Offset(0, 786)).dy,
            size.height - MediaQuery.paddingOf(context).bottom - 52,
          ),
          child: ValueListenableBuilder<double>(
            valueListenable: _t,
            builder: (context, t, child) {
              final p = k(t, ResultTiming.hint, ResultTiming.hint + 300);
              return IgnorePointer(
                ignoring: p < 1,
                child: Opacity(opacity: p, child: child),
              );
            },
            child: Center(child: footer),
          ),
        ),
    ];
  }
}

/// What a painter draws: everything, or the part under the app's widgets
/// (the scene) or over them (the frozen impact frame and the flashes).
enum _Layer { all, below, above }

typedef _Span = double Function(double a, double b);

class _ResultPainter extends CustomPainter {
  _ResultPainter({
    required this.clock,
    required this.data,
    required this.images,
    required this.calm,
    this.layer = _Layer.all,
  }) : super(repaint: clock);

  final ValueNotifier<double> clock;
  final BattleResult data;
  final List<ui.Image?> images;

  /// Accesibilidad: sin destellos, sin sacudida y sin fotograma congelado.
  final bool calm;
  final _Layer layer;

  bool get _over => data.overBattle;
  ResultTexts get _say => data.texts;

  static const double _w = 390, _h = 844, _cx = 195, _cy = 422;
  static const double _ang = -0.42, _tau = math.pi * 2, _l = 1100;
  static const Color _ink = Color(0xFF1C1B22);
  static const Color _night = Color(0xFF0E0D12);
  static const Color _dark = Color(0xFF121117);
  static const Color _white = Color(0xFFFFFFFF);
  static const Color _soft = Color(0xFF4A4857);
  static const Offset _feetMe = Offset(112, 612), _feetFoe = Offset(282, 372);

  final Map<String, TextPainter> _texts = {};

  int get _side => data.playerWon ? 1 : -1;
  late final List<Color> _grad = _gradient(data.winner.types.first);

  // ---------- utilidades ----------
  static List<Color> _gradient(String type) {
    if (type == 'electric') {
      return const [Color(0xFFFFE96B), Color(0xFFF7C51E), Color(0xFFD98A00)];
    }
    if (type == 'fire') {
      return const [Color(0xFFFF8A4C), Color(0xFFE8452A), Color(0xFF8E170E)];
    }
    final h = HSLColor.fromColor(kTypeColors[type] ?? const Color(0xFFA8A77A));
    return [
      h.withLightness((h.lightness + 0.14).clamp(0.0, 0.86)).toColor(),
      h.toColor(),
      h.withLightness((h.lightness - 0.22).clamp(0.12, 1.0)).toColor(),
    ];
  }

  static double _cl(double x) => x < 0 ? 0 : (x > 1 ? 1 : x);
  static double _mix(double a, double b, double p) => a + (b - a) * p;
  static double _inX(double p) => p * p * p * p;
  static double _outX(double p) => 1 - math.pow(1 - p, 4).toDouble();
  static double _io(double p) =>
      p < 0.5 ? 4 * p * p * p : 1 - math.pow(-2 * p + 2, 3).toDouble() / 2;
  static double _back(double p) =>
      1 + 2.4 * math.pow(p - 1, 3).toDouble() + 1.4 * math.pow(p - 1, 2).toDouble();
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
  static Paint _line(Color c, double w) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..color = c;
  static Rect _oval(Offset c, double rx, double ry) =>
      Rect.fromCenter(center: c, width: rx * 2, height: ry * 2);

  static void _box(Canvas g, double x, double y, double w, double h, double r, Color c) {
    g.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)), _fill(c));
  }

  TextPainter _text(String s, double size, FontWeight w, Color c, {bool italic = false}) {
    return _texts.putIfAbsent(
      '$s|$size|${c.hashCode}|${w.hashCode}|$italic',
      () => TextPainter(
        text: TextSpan(
          text: s,
          style: TextStyle(
            fontFamily: data.fontFamily,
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

  /// align: 0 izquierda, 0.5 centro, 1 derecha. y es el centro de la línea.
  void _write(Canvas g, TextPainter tp, double x, double y, double align) =>
      tp.paint(g, Offset(x - tp.width * align, y - tp.height / 2));

  void _sprite(
    Canvas g,
    ui.Image? img,
    Offset at,
    double s,
    bool flip, {
    Color? tint,
    double alpha = 1,
    bool gray = false,
  }) {
    if (img == null || alpha <= 0) return;
    final paint = Paint()
      ..isAntiAlias = true
      ..filterQuality = FilterQuality.medium
      ..color = _a(_white, tint == null && !gray ? alpha : 1);
    if (tint != null) {
      paint.colorFilter = ColorFilter.mode(_a(tint, alpha), BlendMode.srcIn);
    } else if (gray) {
      paint.colorFilter = ColorFilter.matrix(<double>[
        0.30, 0.59, 0.11, 0, 0, //
        0.30, 0.59, 0.11, 0, 0, //
        0.30, 0.59, 0.11, 0, 0, //
        0, 0, 0, alpha, 0, //
      ]);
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

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock.value;
    final scale = math.max(size.width / _w, size.height / _h);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    // Over the battle, it shows through until the impact.
    if (layer != _Layer.above && (!_over || t >= ResultTiming.impact)) {
      canvas.drawRect(Offset.zero & size, _fill(_night));
    }
    canvas.translate((size.width - _w * scale) / 2, (size.height - _h * scale) / 2);
    canvas.scale(scale);
    _scene(canvas, t);
    canvas.restore();
  }

  void _scene(Canvas g, double t) {
    double k(double a, double b) => _cl((t - a) / (b - a));
    const imp = ResultTiming.impact;
    final sinceHit = t - imp, sinceRev = t - ResultTiming.reveal;
    final letters = (data.playerWon ? _say.victory : _say.defeat).split('');

    var sh = 0.0;
    if (!calm) {
      sh =
          9 * _dec(t - ResultTiming.blow, 260) +
          22 * _dec(sinceHit, 520) +
          13 * _dec(sinceRev, 380);
      for (var i = 0; i < letters.length; i++) {
        sh += 3.5 * _dec(t - ResultTiming.title - i * 55 - 150, 110);
      }
    }
    final f = (t / 28).floorToDouble();
    final zoom =
        1 +
        0.10 * _dec(sinceHit, 600) +
        0.08 * _dec(sinceRev, 480) +
        (t < imp ? 0.05 * _io(k(ResultTiming.faint, ResultTiming.wave)) : 0);

    if (layer == _Layer.above) {
      _flashes(g, t, sinceHit, sinceRev, imp);
      return;
    }
    g.save();
    g.translate(_cx + (_rnd(f) - 0.5) * 2 * sh, _cy + (_rnd(f + 99) - 0.5) * 2 * sh);
    g.rotate((_rnd(f + 7) - 0.5) * sh * 0.0022);
    g.scale(zoom);
    g.translate(-_cx, -_cy);
    if (t < imp) {
      if (!_over) _arena(g);
      _lastBlow(g, t, k);
    } else {
      _triumph(g, t, k, sinceHit, sinceRev, letters);
    }
    g.restore();

    if (t < imp && !_over) _huds(g, t, k);
    _card(g, t, k);
    if (data.footer == null) _hint(g, t, k);

    if (layer == _Layer.all) _flashes(g, t, sinceHit, sinceRev, imp);
  }

  void _flashes(Canvas g, double t, double sinceHit, double sinceRev, double imp) {
    if (calm) return;
    if (t >= ResultTiming.hit && t < imp) _impactFrame(g);
    final fl = math.max(0.85 * _dec(sinceHit, 170), 0.7 * _dec(sinceRev, 150));
    if (fl > 0) {
      g.drawRect(const Rect.fromLTWH(0, 0, _w, _h), _fill(_a(_white, fl)));
    }
  }

  void _arena(Canvas g) {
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
    void platform(Offset q, double r) {
      g.drawOval(_oval(q.translate(0, 9), r, r * 0.31), _fill(const Color(0xFF5FA646)));
      g.drawOval(_oval(q, r, r * 0.31), _fill(const Color(0xFFC6EFAE)));
      g.drawOval(_oval(q, r * 0.72, r * 0.21), _line(_a(_white, 0.75), 3));
    }

    platform(_feetFoe, 96);
    platform(_feetMe, 128);
  }

  void _lastBlow(Canvas g, double t, _Span k) {
    final ws = _side, ls = -_side;
    final wFeet = ws > 0 ? _feetMe : _feetFoe;
    final lFeet = ls > 0 ? _feetMe : _feetFoe;
    final wSize = ws > 0 ? 214.0 : 208.0, lSize = ls > 0 ? 214.0 : 208.0;
    final wBase = ws > 0 ? 0.40 : 0.36, lBase = ls > 0 ? 0.40 : 0.36;
    void shade(Offset q, double s, double a) =>
        g.drawOval(_oval(q, s * 0.32, s * 0.06), _fill(_a(const Color(0xFF16330C), 0.22 * a)));

    // Cae el último rival.
    final p = k(ResultTiming.faint, ResultTiming.faint + 520);
    if (p < 1 && !_over) {
      final fall = p * p;
      final jolt = _dec(t - ResultTiming.blow, 320);
      shade(lFeet, lSize, 1 - p);
      g.save();
      g.translate(lFeet.dx + ls * 10 * jolt * math.sin(t / 14), lFeet.dy + 46 * fall);
      g.rotate(-ls * 0.16 * fall);
      g.scale(1 + 0.08 * fall, 1 - 0.3 * fall);
      final at = Offset(0, -lSize * lBase);
      _sprite(g, images[1], at, lSize, data.loser.flipArt, alpha: 1 - fall);
      if (!calm) {
        _sprite(
          g,
          images[1],
          at,
          lSize,
          data.loser.flipArt,
          tint: _white,
          alpha: _dec(t - ResultTiming.blow, 200),
        );
      }
      g.restore();
    }

    // Se apaga el mundo y solo queda el ganador.
    g.drawRect(
      const Rect.fromLTWH(-80, -80, _w + 160, _h + 160),
      _fill(_a(_night, 0.66 * _io(k(ResultTiming.faint + 120, ResultTiming.wave - 120)))),
    );
    final center = wFeet.translate(0, -wSize * wBase);
    for (var i = 0; i < 3; i++) {
      final q = k(ResultTiming.charge + i * 90, ResultTiming.charge + 260 + i * 90);
      if (q <= 0 || q >= 1) continue;
      g.drawCircle(center, _mix(300, 40, q * q), _line(_a(_grad[0], q), 2 + 6 * q));
    }

    // Ola del color del ganador.
    if (t >= ResultTiming.wave) {
      final front = ws * _mix(660, -660, _inX(k(ResultTiming.wave, ResultTiming.hit)));
      g.save();
      g.translate(_cx, _cy);
      g.rotate(_ang);
      void band(double o, Color c) {
        final y = front - ws * o;
        g.drawRect(Rect.fromLTWH(-_l, ws > 0 ? y : y - 2 * _l, 2 * _l, 2 * _l), _fill(c));
      }

      band(44, _grad[2]);
      band(20, _white);
      band(0, _grad[1]);
      g.restore();
    }
    final squat =
        _io(k(ResultTiming.charge, ResultTiming.wave)) *
        (1 - k(ResultTiming.wave, ResultTiming.wave + 90));
    if (_over) return;
    if (t < ResultTiming.wave) shade(wFeet, wSize, 1);
    g.save();
    g.translate(wFeet.dx, wFeet.dy);
    g.scale(1 + 0.10 * squat, 1 - 0.14 * squat);
    _sprite(g, images[0], Offset(0, -wSize * wBase), wSize, data.winner.flipArt);
    g.restore();
  }

  void _triumph(
    Canvas g,
    double t,
    _Span k,
    double sinceHit,
    double sinceRev,
    List<String> letters,
  ) {
    const imp = ResultTiming.impact;
    final small = _io(k(ResultTiming.card, ResultTiming.card + 450));
    final hy = _mix(430, 388, small);

    // Fondo.
    g.save();
    g.translate(_cx, _cy);
    g.rotate(_ang);
    g.drawRect(
      const Rect.fromLTWH(-_l, -_l, 2 * _l, 2 * _l),
      Paint()
        ..shader = ui.Gradient.linear(const Offset(0, -520), const Offset(0, 520), _grad, const [
          0,
          0.5,
          1,
        ]),
    );
    final quiet = _mix(1, 0.4, k(ResultTiming.reveal, ResultTiming.reveal + 900));
    final streak = _fill(_a(_white, 0.22 * quiet));
    for (var n = 0; n < 30; n++) {
      final i = n.toDouble();
      final len = 90 + _rnd(i + 5) * 260;
      final v = 1.1 + _rnd(i + 9) * 1.9;
      final x = ((_rnd(i) * 1300 + t * v * 0.5) % 1300) - 650;
      final y = (_rnd(i + 40) - 0.5) * 1000;
      final h = 1.5 + _rnd(i + 70) * 5;
      g.drawPath(
        Path()
          ..moveTo(x, y)
          ..lineTo(x - len * 0.5, y - h)
          ..lineTo(x - len, y)
          ..lineTo(x - len * 0.5, y + h)
          ..close(),
        streak,
      );
    }
    g.restore();

    final burst = _outX(k(ResultTiming.reveal, ResultTiming.reveal + 500));
    if (burst > 0) {
      final rays = Path();
      for (var i = 0; i < 14; i++) {
        final a = i / 14 * _tau, r = 900 * burst;
        rays
          ..moveTo(0, 0)
          ..lineTo(math.cos(a - 0.11) * r, math.sin(a - 0.11) * r)
          ..lineTo(math.cos(a + 0.11) * r, math.sin(a + 0.11) * r)
          ..close();
      }
      g.save();
      g.translate(_cx, hy);
      g.rotate(t * 0.00014);
      g.drawPath(rays, _fill(_a(_white, data.playerWon ? 0.17 : 0.08)));
      g.restore();
    }
    const radii = [215.0, 160.0, 104.0];
    for (var i = 0; i < 3; i++) {
      g.drawCircle(
        Offset(_cx, hy),
        radii[i] * (1 + 0.03 * math.sin(t / 300 + i)),
        _fill(_a(_white, 0.15)),
      );
    }
    _confetti(g, t, sinceRev, hy, false);

    // El ganador, enorme.
    final img = images[0];
    final flip = data.winner.flipArt;
    final inn = _outX(k(imp + 40, imp + 420));
    final rev = t >= ResultTiming.reveal;
    final punch = rev ? 0.16 * _dec(sinceRev, 420) : 0.0;
    final s = (rev ? _mix(410, 352, small) : 486 + (t - imp) * 0.03) * (1 + punch);
    final y =
        hy +
        _side * (1 - inn) * 560 +
        (rev
            ? math.sin(sinceRev / 420) * 5 * k(ResultTiming.reveal, ResultTiming.reveal + 600)
            : 0.0);
    if (rev) {
      _sprite(g, img, Offset(_cx + 11, y + 8), s, flip, tint: _dark);
      _sprite(g, img, Offset(_cx, y), s, flip);
      if (!calm) {
        _sprite(g, img, Offset(_cx, y), s, flip, tint: _white, alpha: _dec(sinceRev, 200));
      }
    } else {
      _sprite(g, img, Offset(_cx - 5, y - 4), s, flip, tint: _white, alpha: 0.92);
      _sprite(g, img, Offset(_cx, y), s, flip, tint: _dark);
    }
    _confetti(g, t, sinceRev, hy, true);

    void ring(double q, double d, double r, double w) {
      if (q <= 0 || q >= d) return;
      final left = 1 - q / d;
      g.drawCircle(Offset(_cx, hy), r * _outX(q / d), _line(_a(_white, left), w * left + 1));
    }

    ring(sinceHit, 620, 520, 34);
    ring(sinceHit - 90, 620, 420, 12);
    ring(sinceRev, 520, 480, 24);
    _title(g, k, letters);
    _teamTag(g, k);
  }

  void _confetti(Canvas g, double t, double since, double hy, bool front) {
    if (!data.playerWon || since < 0) return;
    const colors = [
      Color(0xFFFF6A47),
      _white,
      Color(0xFF9DBBFF),
      Color(0xFF7AC74C),
      Color(0xFFFFB3C7),
      _ink,
    ];
    for (var n = front ? 1 : 0; n < 72; n += 2) {
      final i = n.toDouble();
      final v = 0.10 + _rnd(i + 2) * 0.13;
      final z = (front ? 5.0 : 3.5) + _rnd(i + 3) * 5;
      double x, y;
      if (n < 30) {
        // Estallido inicial.
        final q = since / 1500;
        if (q >= 1) continue;
        final a = -math.pi / 2 + (_rnd(i + 4) - 0.5) * 3.6;
        final d = _outX(q) * (180 + _rnd(i + 6) * 260);
        x = _cx + math.cos(a) * d;
        y = hy + math.sin(a) * d + q * q * 420;
      } else {
        // Lluvia continua.
        final d = (since - 250) * v - _rnd(i + 8) * 620;
        if (d < 0) continue;
        y = (d % 900) - 30;
        x = _rnd(i + 10) * _w + math.sin(t / 420 + i) * 16;
      }
      g.save();
      g.translate(x, y);
      g.rotate(_rnd(i + 12) * 6 + t * 0.002 * (_rnd(i + 14) - 0.5) * 4);
      g.scale(1, math.cos(t / 150 + i));
      final paint = _fill(colors[n % 6]);
      if (n % 3 != 0) {
        g.drawRect(Rect.fromLTWH(-z, -z * 0.6, z * 2, z * 1.2), paint);
      } else {
        g.drawCircle(Offset.zero, z * 0.8, paint);
      }
      g.restore();
    }
  }

  void _title(Canvas g, _Span k, List<String> letters) {
    final faces = [for (final c in letters) _text(c, 66, FontWeight.w800, _white)];
    final total = faces.fold<double>(0, (a, tp) => a + tp.width);
    final fit = math.min(1.0, 336 / total);
    var pen = -total / 2;
    for (var i = 0; i < letters.length; i++) {
      final tp = faces[i];
      final x = pen + tp.width / 2;
      pen += tp.width;
      final start = ResultTiming.title + i * 55;
      final p = k(start, start + 200);
      if (p <= 0) continue;
      final z = _mix(2.8, 1, _outX(p));
      // Opacidad en tres pasos: evita crear una capa por letra.
      final o = (_cl(p * 3) * 3).ceil() / 3;
      final base = tp.computeDistanceToActualBaseline(TextBaseline.alphabetic);
      g.save();
      g.translate(_cx, 138);
      g.scale(fit);
      g.skew(-0.16, 0);
      g.translate(x, -24);
      g.scale(z);
      _text(
        letters[i],
        66,
        FontWeight.w800,
        _a(_ink, o),
      ).paint(g, Offset(5 - tp.width / 2, 30 - base));
      _text(
        letters[i],
        66,
        FontWeight.w800,
        _a(_white, o),
      ).paint(g, Offset(-tp.width / 2, 24 - base));
      g.restore();
    }
  }

  void _teamTag(Canvas g, _Span k) {
    final p = _outX(k(ResultTiming.tag, ResultTiming.tag + 340));
    if (p <= 0) return;
    final s = data.playerWon ? data.winnerTeam : _say.wins(data.winnerTeam);
    final tp = _text(s, 20, FontWeight.w800, _white);
    final w = tp.width + 44;
    g.save();
    g.translate(_mix(-w - 30, _cx - w / 2, p) + 4, 156);
    g.skew(-0.16, 0);
    _box(g, 0, 0, w, 42, 12, _ink);
    _write(g, tp, w / 2, 22, 0.5);
    g.restore();
  }

  void _huds(Canvas g, double t, _Span k) {
    final out = _inX(k(ResultTiming.charge, ResultTiming.wave - 60));
    void hud(ResultFighter who, bool lost, int side) {
      const w = 206.0;
      final x = (side < 0 ? 16.0 : _w - 222) + side * 260 * out;
      final y = side < 0 ? 96.0 : 640.0;
      final v = lost ? who.hp * (1 - _outX(k(ResultTiming.blow, ResultTiming.blow + 420))) : who.hp;
      _box(g, x, y + 5, w, 66, 22, _a(_ink, 0.16));
      _box(g, x, y, w, 66, 22, _white);
      _write(g, _text(who.name, 17, FontWeight.w800, _ink), x + 16, y + 23, 0);
      _write(
        g,
        _text('${_say.level} ${who.level}', 13, FontWeight.w700, _soft),
        x + w - 16,
        y + 23,
        1,
      );
      _box(g, x + 16, y + 41, w - 32, 10, 5, const Color(0xFFE4E2EC));
      if (v > 0.03) {
        final c = v < 0.25
            ? const Color(0xFFD7401C)
            : v < 0.5
            ? const Color(0xFFF0A400)
            : const Color(0xFF4FB83A);
        _box(g, x + 16, y + 41, (w - 32) * v, 10, 5, c);
      }
    }

    hud(data.winner, false, _side);
    hud(data.loser, true, -_side);
  }

  void _card(Canvas g, double t, _Span k) {
    const start = ResultTiming.card;
    final p = k(start, start + 450);
    if (p <= 0) return;
    final y = _mix(_h + 20, 582, _back(p));
    _box(g, 16, y + 6, 358, 194, 30, _a(_ink, 0.18));
    _box(g, 16, y, 358, 194, 30, _white);
    final n = data.members.length;
    final up = data.members.where((m) => m.standing).length;
    _write(g, _text(_say.standing(up, n), 17, FontWeight.w800, _ink), 36, y + 28, 0);
    _write(g, _text(_say.turns(data.turns), 14, FontWeight.w700, _soft), 354, y + 28, 1);
    for (var i = 0; i < n; i++) {
      final s0 = start + 260 + i * 80;
      if (t < s0) continue;
      final m = data.members[i];
      g.save();
      g.translate(_cx + (i - (n - 1) / 2) * 56, y + 78);
      g.scale(_back(k(s0, s0 + 300)));
      final base = kTypeColors[m.type] ?? const Color(0xFFA8A77A);
      g.drawCircle(
        Offset.zero,
        25,
        _fill(m.standing ? Color.lerp(base, _white, 0.5)! : const Color(0xFFE4E2EC)),
      );
      // A standing member may be the app's animated sprite instead.
      if (!m.standing || data.memberSprite == null) {
        _sprite(
          g,
          images[i + 2],
          Offset.zero,
          42,
          false,
          gray: !m.standing,
          alpha: m.standing ? 1 : 0.5,
        );
      }
      g.restore();
    }
    final a = _outX(k(start + 700, start + 1000));
    if (a <= 0) return;
    if (a < 1) {
      g.saveLayer(Rect.fromLTWH(30, y + 118, 330, 62), Paint()..color = _a(_white, a));
    } else {
      g.save();
    }
    _box(g, 30, y + 118, 330, 62, 22, const Color(0xFFFFF1B3));
    final star = Path();
    for (var i = 0; i < 10; i++) {
      final r = i.isOdd ? 5.0 : 11.5;
      final q = -math.pi / 2 + i / 10 * _tau;
      final px = 58 + math.cos(q) * r, py = y + 149 + math.sin(q) * r;
      i == 0 ? star.moveTo(px, py) : star.lineTo(px, py);
    }
    star.close();
    g.drawPath(star, _fill(_ink));
    _write(g, _text(_say.mvp, 12, FontWeight.w600, _soft), 82, y + 139, 0);
    _write(g, _text(data.mvpName, 17, FontWeight.w800, _ink), 82, y + 159, 0);
    _write(g, _text(_say.knockedOut(data.mvpKos), 14, FontWeight.w800, _ink), 344, y + 149, 1);
    g.restore();
  }

  void _hint(Canvas g, double t, _Span k) {
    final p = k(ResultTiming.hint, ResultTiming.hint + 300);
    if (p <= 0) return;
    final o = p * (0.8 + 0.2 * math.cos((t - ResultTiming.hint) / 400));
    final tp = _text(_say.hint, 14, FontWeight.w700, _white);
    final w = tp.width + 32;
    g.saveLayer(Rect.fromLTWH(_cx - w / 2, 790, w, 34), Paint()..color = _a(_white, o));
    _box(g, _cx - w / 2, 790, w, 34, 17, _ink);
    _write(g, tp, _cx, 807, 0.5);
    g.restore();
  }

  /// Fotograma congelado del impacto, con la silueta del ganador.
  void _impactFrame(Canvas g) {
    g.drawRect(const Rect.fromLTWH(0, 0, _w, _h), _fill(_white));
    g.save();
    g.translate(_cx, 430);
    final rays = Path();
    for (var n = 0; n < 60; n++) {
      final i = n.toDouble();
      final a = i / 60 * _tau + _rnd(i) * 0.09;
      final r0 = 110 + _rnd(i + 4) * 130;
      final w = 0.012 + _rnd(i + 8) * 0.036;
      rays
        ..moveTo(math.cos(a) * r0, math.sin(a) * r0)
        ..lineTo(math.cos(a - w) * 700, math.sin(a - w) * 700)
        ..lineTo(math.cos(a + w) * 700, math.sin(a + w) * 700)
        ..close();
    }
    g.drawPath(rays, _fill(_night));
    _sprite(g, images[0], Offset.zero, 250, data.winner.flipArt, tint: _dark);
    g.restore();
  }

  @override
  bool shouldRepaint(_ResultPainter old) =>
      old.images != images || old.data != data || old.calm != calm || old.layer != layer;
}
