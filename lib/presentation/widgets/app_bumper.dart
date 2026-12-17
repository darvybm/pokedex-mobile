// Bumper de inicio: "el carrete". Aparece el nombre, las páginas de Pokémon
// pasan a toda velocidad, frenan en el Pokémon del día y su página se encoge
// hasta convertirse en la tarjeta real de Inicio.
// Traducción 1:1 del prototipo (referencia/prototipo.html). Lienzo base 390 x 844.
// Sin paquetes externos.

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Tiempos en milisegundos. Es el único sitio donde se toca el ritmo.
class BumperTiming {
  const BumperTiming({
    required this.word,
    required this.launch,
    required this.land,
    required this.morph,
    required this.end,
  });

  final double word; // aparece el nombre
  final double launch; // arranca el carrete
  final double land; // frena en el Pokémon del día
  final double morph; // la página se encoge
  final double end;

  static const full = BumperTiming(word: 60, launch: 560, land: 1860, morph: 2420, end: 3000);
  static const quick = BumperTiming(word: 0, launch: 320, land: 1060, morph: 1500, end: 2080);
}

/// Momentos para disparar sonidos desde fuera. `page` suena en cada página.
enum BumperCue { launch, page, land, morph }

class BumperPage {
  const BumperPage({required this.id, required this.art, required this.color});

  /// Número de la Pokédex nacional.
  final int id;

  /// Arte oficial, SIEMPRE desde assets locales.
  final ImageProvider art;
  final Color color;
}

/// Fondos con un brillo muy parecido entre sí, para que el giro no parpadee.
/// No los cambies por colores más oscuros o saturados.
const List<Color> kBumperColors = [
  Color(0xFFA9C8FF),
  Color(0xFFFFB3C7),
  Color(0xFF9BDB7A),
  Color(0xFFFFC29A),
  Color(0xFFD9C8FF),
  Color(0xFFF7D02C),
  Color(0xFF8FDCC8),
  Color(0xFFFFB3C7),
  Color(0xFFA9C8FF),
];

/// Envuelve la pantalla de Inicio, que se construye debajo desde el principio.
class AppBumper extends StatefulWidget {
  const AppBumper({
    super.key,
    required this.child,
    required this.pages,
    required this.featured,
    required this.featuredName,
    this.cardKey,
    this.titleKey,
    this.name = 'Pokédex',
    this.featuredLabel = 'Pokémon del día',
    this.homeColor = const Color(0xFFFFFFFF),
    this.quick = false,
    this.onCue,
    this.onFinished,
    this.fontFamily = 'Plus Jakarta Sans',
    this.debugTime,
  });

  final Widget child;

  /// Las páginas que pasan de largo, en orden (9 en el prototipo).
  final List<BumperPage> pages;

  /// Pokémon del día. Su color debe ser el de la tarjeta de Inicio.
  final BumperPage featured;
  final String featuredName;

  /// Clave de la tarjeta del Pokémon del día en Inicio.
  final GlobalKey? cardKey;

  /// Clave del rótulo pequeño "Pokédex" de Inicio.
  final GlobalKey? titleKey;
  final String name;
  final String featuredLabel;
  final Color homeColor;

  /// true para la versión corta.
  final bool quick;
  final ValueChanged<BumperCue>? onCue;
  final VoidCallback? onFinished;
  final String fontFamily;

  /// Congela la animación en un milisegundo concreto. Solo para comparar.
  final double? debugTime;

  @override
  State<AppBumper> createState() => _AppBumperState();
}

class _AppBumperState extends State<AppBumper> with SingleTickerProviderStateMixin {
  late final BumperTiming _time = widget.quick ? BumperTiming.quick : BumperTiming.full;
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _time.end.round()),
  );
  final GlobalKey _overlay = GlobalKey();
  final Map<String, TextPainter> _texts = {};
  late final List<_Slot> _slots;
  int _lastPage = 0;
  bool _launched = false, _landed = false, _morphed = false;
  bool _started = false, _done = false;
  Rect? _card, _title;

  @override
  void initState() {
    super.initState();
    // En la versión corta solo pasan las cuatro últimas.
    final pages = widget.quick && widget.pages.length > 4
        ? widget.pages.sublist(widget.pages.length - 4)
        : widget.pages;
    _slots = [
      _Slot(null, const Color(0xFFF7D02C)),
      for (final p in [...pages, widget.featured]) _Slot(p, p.color),
    ];
    _c.addListener(_onTick);
    _c.addStatusListener((s) {
      if (s != AnimationStatus.completed || widget.debugTime != null) return;
      setState(() => _done = true);
      widget.onFinished?.call();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (widget.debugTime == null && MediaQuery.of(context).disableAnimations) {
      // Con "reducir movimiento" activado se entra directamente en Inicio.
      _done = true;
      final finished = widget.onFinished;
      WidgetsBinding.instance.addPostFrameCallback((_) => finished?.call());
      return;
    }
    final config = createLocalImageConfiguration(context);
    final loads = [
      for (final s in _slots)
        if (s.page != null) _resolve(s, config),
    ];
    final fixed = widget.debugTime;
    if (fixed != null) {
      Future.wait(loads).then((_) {
        if (!mounted) return;
        _measure();
        _c.value = fixed / _time.end;
      });
      return;
    }
    // No espera a las imágenes: el nombre da medio segundo para cargarlas.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _c.forward(from: 0);
    });
  }

  Future<void> _resolve(_Slot slot, ImageConfiguration config) {
    final done = Completer<void>();
    final stream = slot.page!.art.resolve(config);
    late final ImageStreamListener l;
    void finish() {
      stream.removeListener(l);
      if (!done.isCompleted) done.complete();
    }

    l = ImageStreamListener((info, _) {
      if (mounted && slot.image == null) slot.image = info.image.clone();
      info.dispose();
      finish();
    }, onError: (_, _) => finish());
    stream.addListener(l);
    return done.future;
  }

  /// Dónde están la tarjeta y el rótulo reales, en coordenadas del bumper.
  void _measure() {
    Rect? find(GlobalKey? key) {
      final base = _overlay.currentContext?.findRenderObject();
      final box = key?.currentContext?.findRenderObject();
      if (base is! RenderBox || box is! RenderBox) return null;
      if (!base.hasSize || !box.hasSize) return null;
      return box.localToGlobal(Offset.zero) - base.localToGlobal(Offset.zero) & box.size;
    }

    _card = find(widget.cardKey);
    _title = find(widget.titleKey);
  }

  void _cue(BumperCue cue) => widget.onCue?.call(cue);

  void _onTick() {
    if (widget.debugTime != null) return;
    final t = _c.value * _time.end;
    if (!_launched && t >= _time.launch) {
      _launched = true;
      _cue(BumperCue.launch);
    }
    if (!_landed) {
      final page = _reel(t, _time, _slots.length - 1).round();
      if (page != _lastPage && t < _time.land) {
        _lastPage = page;
        _cue(BumperCue.page);
        HapticFeedback.selectionClick();
      }
      if (t >= _time.land) {
        _landed = true;
        if (t < _time.morph) {
          _cue(BumperCue.land);
          HapticFeedback.mediumImpact();
        }
      }
    }
    if (!_morphed && t >= _time.morph) {
      _morphed = true;
      _measure();
      _cue(BumperCue.morph);
    }
  }

  void _skip() {
    if (widget.debugTime != null) return;
    final from = _time.morph / _time.end;
    if (_c.value < from) _c.forward(from: from);
  }

  @override
  void dispose() {
    _c.dispose();
    for (final s in _slots) {
      s.image?.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // La estructura no cambia al terminar: así Inicio conserva su estado.
    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeSemantics(excluding: !_done && widget.debugTime == null, child: widget.child),
        if (!_done)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _skip,
            child: Semantics(
              label: widget.name,
              child: RepaintBoundary(
                key: _overlay,
                child: CustomPaint(
                  size: Size.infinite,
                  painter: _BumperPainter(clock: _c, host: this),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Slot {
  _Slot(this.page, this.color);
  final BumperPage? page;
  final Color color;
  ui.Image? image;
}

double _cl(double x) => x < 0 ? 0 : (x > 1 ? 1 : x);
double _mix(double a, double b, double p) => a + (b - a) * p;
double _outX(double p) => 1 - math.pow(1 - p, 4).toDouble();
double _io(double p) => p < 0.5 ? 4 * p * p * p : 1 - math.pow(-2 * p + 2, 3).toDouble() / 2;
double _back(double p) =>
    1 + 2.4 * math.pow(p - 1, 3).toDouble() + 1.4 * math.pow(p - 1, 2).toDouble();
double _dec(double s, double d) => (s < 0 || s > d) ? 0 : math.pow(1 - s / d, 2).toDouble();

/// Giro: acelera el primer tercio y frena el resto.
double _spin(double p) {
  const a = 0.32;
  if (p <= 0) return 0;
  if (p >= 1) return 1;
  return p < a ? p * p / a : 1 - (1 - p) * (1 - p) / (1 - a);
}

/// Página visible en el instante t. Se pasa un poco y vuelve a su sitio.
double _reel(double t, BumperTiming time, int n) {
  if (t < time.land) {
    return _spin((t - time.launch) / (time.land - time.launch)) * (n + 0.06);
  }
  return n + 0.06 * (1 - _io(_cl((t - time.land) / 200)));
}

class _BumperPainter extends CustomPainter {
  _BumperPainter({required this.clock, required this.host}) : super(repaint: clock);

  final Animation<double> clock;
  final _AppBumperState host;

  static const double _w = 390, _h = 844;
  static const Color _ink = Color(0xFF1C1B22);
  static const Color _white = Color(0xFFFFFFFF);

  static Color _a(Color c, double o) => c.withAlpha((_cl(o) * 255).round());
  static Paint _fill(Color c) => Paint()
    ..color = c
    ..isAntiAlias = true;
  static Paint _line(Color c, double w) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..color = c;

  TextPainter _text(String s, double size, FontWeight w, Color c, [double spacing = 0]) {
    return host._texts.putIfAbsent(
      '$s|$size|${w.hashCode}|${c.hashCode}',
      () => TextPainter(
        text: TextSpan(
          text: s,
          style: TextStyle(
            fontFamily: host.widget.fontFamily,
            fontSize: size,
            fontWeight: w,
            letterSpacing: spacing,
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
    final time = host._time;
    final t = clock.value * time.end;
    // Solo en el último tramo, para que no quede rastro al quitar la capa.
    final leave = 1 - _cl((t - (time.end - 120)) / 120);
    if (leave <= 0) return;
    final scale = math.max(size.width / _w, size.height / _h);
    final ox = (size.width - _w * scale) / 2;
    final oy = (size.height - _h * scale) / 2;
    Rect toDesign(Rect r) => Rect.fromLTWH(
      (r.left - ox) / scale,
      (r.top - oy) / scale,
      r.width / scale,
      r.height / scale,
    );

    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.translate(ox, oy);
    canvas.scale(scale);
    final card = host._card, title = host._title;
    if (leave < 1) {
      canvas.saveLayer(
        const Rect.fromLTWH(-200, -200, _w + 400, _h + 400),
        Paint()..color = _a(_white, leave),
      );
    }
    _scene(
      canvas,
      t,
      time,
      1 / scale,
      card == null ? const Rect.fromLTWH(20, 235, 350, 230) : toDesign(card),
      title == null ? const Rect.fromLTWH(20, 56, 54, 18) : toDesign(title),
      toDesign(Offset.zero & size),
    );
    if (leave < 1) canvas.restore();
    canvas.restore();
  }

  /// u: tamaño de un píxel lógico real en unidades del lienzo base.
  void _scene(Canvas g, double t, BumperTiming time, double u, Rect card, Rect title, Rect screen) {
    double k(double a, double b) => _cl((t - a) / (b - a));
    final slots = host._slots;
    final n = slots.length - 1;
    final pos = _reel(t, time, n);
    final vel = t < time.land
        ? _reel(math.min(t + 8, time.land - 0.01), time, n) - _reel(t - 8, time, n)
        : 0.0;
    final since = t - time.land;
    final m = _io(k(time.morph, time.end - 40));

    // Velo del color de Inicio, que se levanta mientras la página se encoge.
    if (t >= time.morph) {
      final veil = 1 - _io(k(time.morph + 270, time.end - 30));
      g.drawRect(screen, _fill(_a(host.widget.homeColor, veil)));
      if (host.widget.titleKey != null) {
        g.drawRect(title.inflate(4 * u), _fill(host.widget.homeColor));
      }
    }

    // Páginas: a pantalla completa y, al final, dentro de la tarjeta.
    final frame = Rect.lerp(screen, card, m)!;
    g.save();
    g.clipRRect(RRect.fromRectAndRadius(frame, Radius.circular(32 * u * math.min(1, m * 1.6))));
    final tilt = 34 * math.min(1.0, vel.abs() * 9);
    final blur = math.min(1.0, vel.abs() * 5);
    for (var i = 0; i <= n; i++) {
      final y = (i - pos) * _h;
      if (y > _h + 60 || (i < n && y < -_h - 60)) continue;
      final last = i == n;
      final e = last ? m : 0.0;
      g.drawPath(
        Path()
          ..moveTo(-200, y + tilt)
          ..lineTo(_w + 200, y - tilt)
          ..lineTo(_w + 200, y + _h + 200)
          ..lineTo(-200, y + _h + 200)
          ..close(),
        _fill(slots[i].color),
      );
      final grow = i == 0 ? math.max(0.0, _back(k(time.word, time.word + 420))) : 1.0;
      final at = Offset(_mix(195, card.left + 260 * u, e), y + _mix(440, card.top + 138 * u, e));
      final s = _mix(340, 200 * u, e) * (last ? 1 + 0.10 * _dec(since, 420) : 1);
      g.drawCircle(
        Offset(at.dx, y + _mix(440, card.top + 100 * u, e)),
        _mix(236, 130 * u, e) * grow,
        _fill(_a(_white, _mix(0.30, 0.28, e))),
      );
      g.drawCircle(
        Offset(_mix(195, card.left + 241 * u, e), y + _mix(440, card.top + 119 * u, e)),
        _mix(150, 72 * u, e) * grow,
        _line(_a(_white, _mix(0.34, 0.22, e)), _mix(20, 14 * u, e)),
      );
      final img = slots[i].image;
      if (img == null) continue;
      if (blur > 0.08) {
        for (final o in const [-1.0, -0.5, 0.5, 1.0]) {
          _sprite(g, img, at.translate(0, o * 90 * blur), s, 0.16 * blur);
        }
        _sprite(g, img, at, s, 1 - 0.35 * blur);
      } else {
        _sprite(g, img, at, s, 1);
      }
    }
    void ring(double q, double r, double w) {
      if (q <= 0 || q >= 560) return;
      final left = 1 - q / 560;
      g.drawCircle(
        const Offset(195, 440),
        r * _outX(q / 560),
        _line(_a(_white, left), w * left + 1),
      );
    }

    ring(since, 560, 30);
    ring(since - 110, 420, 12);
    g.restore();

    _caption(g, t, time, u, card, pos, since, m, k);
    _word(g, t, time, u, title, m, k);
  }

  void _sprite(Canvas g, ui.Image img, Offset at, double s, double alpha) {
    g.drawImageRect(
      img,
      Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
      Rect.fromCenter(center: at, width: s, height: s),
      Paint()
        ..isAntiAlias = true
        ..filterQuality = FilterQuality.medium
        ..color = _a(_white, alpha),
    );
  }

  /// Escribe con x a la izquierda e y en el centro de la línea.
  void _write(Canvas g, TextPainter tp, double x, double y, double scale) {
    g.save();
    g.translate(x, y);
    g.scale(scale);
    tp.paint(g, Offset(0, -tp.height / 2));
    g.restore();
  }

  /// Número, nombre y etiqueta: viajan hasta su sitio en la tarjeta.
  void _caption(
    Canvas g,
    double t,
    BumperTiming time,
    double u,
    Rect card,
    double pos,
    double since,
    double m,
    double Function(double, double) k,
  ) {
    final slots = host._slots;
    final n = slots.length - 1;
    final page = slots[pos.round().clamp(0, n)].page;
    final left = card.left + 20 * u;
    if (page != null && t > time.launch) {
      final tp = _text('#${page.id.toString().padLeft(4, '0')}', 30, FontWeight.w800, _ink);
      final hit = 1 + 0.25 * _dec(since, 260);
      _write(
        g,
        tp,
        _mix(195 - tp.width * hit / 2, left, m),
        _mix(708, card.top + 129 * u, m),
        _mix(hit, 14 / 30 * u, m),
      );
    }
    final np = k(time.land + 40, time.land + 340);
    if (np > 0) {
      final tp = _text(host.widget.featuredName, 46, FontWeight.w800, _ink, -0.92);
      // Los nombres largos se reducen para que quepan.
      final fit = math.min(1.0, 340 / tp.width);
      _write(
        g,
        tp,
        _mix(195 - tp.width * fit / 2, left, m),
        // 157.5, the 29 px pill and the 0.25 spacing below match the app's card.
        _mix(752 + (1 - _back(np)) * 60, card.top + 157.5 * u, m),
        _mix(fit, 32 / 46 * u, m),
      );
    }
    final pp = k(time.land + 160, time.land + 440);
    if (pp > 0) {
      final tp = _text(host.widget.featuredLabel, 12, FontWeight.w700, _white, 0.25);
      final w = tp.width + 24;
      final z = _mix(1.3, u, m);
      g.save();
      g.translate(
        _mix(195 - w * z / 2, left, m),
        _mix(640 + (1 - _back(pp)) * 40, card.top + 20 * u, m),
      );
      g.scale(z * (0.6 + 0.4 * _cl(pp * 3)));
      g.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, w, 29), const Radius.circular(14.5)),
        _fill(_ink),
      );
      tp.paint(g, Offset(12, 15.6 - tp.height / 2));
      g.restore();
    }
  }

  /// Nombre de la app: cae, sube y acaba como rótulo de Inicio.
  void _word(
    Canvas g,
    double t,
    BumperTiming time,
    double u,
    Rect title,
    double m,
    double Function(double, double) k,
  ) {
    const size = 78.0;
    // Sin rótulo en Inicio, el nombre se queda arriba y se desvanece.
    final lands = host.widget.titleKey != null;
    final fade = lands ? 1.0 : 1 - _io(_cl(m * 1.6));
    if (fade <= 0) return;
    // Color en ocho pasos, para no crear textos nuevos en cada fotograma.
    final step = lands ? (m * 8).round() / 8 : 0.0;
    final color = Color.lerp(_ink, const Color(0xFFD7401C), step)!;
    final letters = host.widget.name.characters.toList();
    final faces = [for (final c in letters) _text(c, size, FontWeight.w800, color)];
    final total = faces.fold<double>(0, (a, tp) => a + tp.width - 2.6);
    final fit = math.min(1.0, 340 / total);
    final up = _io(k(time.launch - 60, time.launch + 320));
    final risen = _mix(1, 0.74, up) * fit;
    final scale = lands ? _mix(risen, title.width / total, m) : risen;
    final x0 = lands ? _mix(195 - total * scale / 2, title.left, m) : 195 - total * scale / 2;
    final y0 = lands ? _mix(_mix(434, 138, up), title.center.dy, m) : _mix(434, 138, up) - 40 * m;
    if (fade < 1) {
      g.saveLayer(null, Paint()..color = _a(_white, fade));
    }
    var pen = 0.0;
    for (var i = 0; i < letters.length; i++) {
      final tp = faces[i];
      final w = tp.width - 2.6;
      final x = pen + w / 2;
      pen += w;
      final start = time.word + i * 32;
      final p = k(start, start + 280);
      if (p <= 0) continue;
      final q = _back(p);
      if (q <= 0) continue;
      g.save();
      g.translate(x0, y0);
      g.scale(scale);
      g.translate(x, (1 - q) * 90);
      g.rotate((1 - q) * (i.isOdd ? 0.25 : -0.25));
      g.scale(q);
      tp.paint(g, Offset(-tp.width / 2, -tp.height / 2));
      g.restore();
    }
    if (fade < 1) g.restore();
  }

  @override
  bool shouldRepaint(_BumperPainter old) => old.host != host;
}
