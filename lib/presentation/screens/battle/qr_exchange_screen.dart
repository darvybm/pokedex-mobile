import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:pokedex/domain/battle/shared_team.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/battle_providers.dart';
import 'package:pokedex/presentation/screens/battle/battle_scene_screen.dart';
import 'package:pokedex/presentation/screens/battle/scene/battle_arena.dart';
import 'package:pokedex/presentation/screens/battle/scene/battle_effects.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/ball_outline.dart';
import 'package:pokedex/presentation/widgets/pop.dart';
import 'package:pokedex/presentation/widgets/state_views.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

/// The user's team as a trainer card with its QR code. Side by side, each
/// phone scans the other's card; far apart, each sends their team through
/// any chat app and pastes the code the rival sends back. Either way both
/// phones end up with both teams and play the same battle, offline.
class QrExchangeScreen extends ConsumerStatefulWidget {
  const QrExchangeScreen({super.key, required this.teamId});

  final int teamId;

  static Route<void> route({required int teamId}) =>
      MaterialPageRoute<void>(builder: (_) => QrExchangeScreen(teamId: teamId));

  @override
  ConsumerState<QrExchangeScreen> createState() => _QrExchangeScreenState();
}

class _QrExchangeScreenState extends ConsumerState<QrExchangeScreen> {
  final _card = GlobalKey();
  var _sharing = false;

  Future<void> _battle(SharedTeam rival) async {
    final navigator = Navigator.of(context);
    await ref.read(rivalsRepositoryProvider).save(rival);
    ref.invalidate(rivalsProvider);
    unawaited(
      navigator.pushReplacement(
        BattleSceneScreen.route(myTeamId: widget.teamId, rival: ScannedRival(rival)),
      ),
    );
  }

  Future<void> _scan() async {
    final rival = await Navigator.of(
      context,
    ).push<SharedTeam>(MaterialPageRoute(builder: (_) => const RivalScannerScreen()));
    if (rival != null) await _battle(rival);
  }

  Future<void> _paste() async {
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    final invalid = context.l10n.battlePasteInvalid;
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final rival = SharedTeam.find(data?.text ?? '');
    if (rival == null) {
      messenger.showSnackBar(SnackBar(content: Text(invalid)));
      return;
    }
    await _battle(rival);
  }

  Future<void> _share(SharedTeam team) async {
    setState(() => _sharing = true);
    try {
      await shareTeamCard(context, _card, team);
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final team = ref.watch(sharedTeamProvider(widget.teamId));
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: ArenaColors.wallTop,
        body: switch (team) {
          AsyncData(:final value) => Stack(
            children: [
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          const PopBackButton(dark: false),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              l10n.battleQrTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: PopColors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: CardEntrance(
                                child: RepaintBoundary(
                                  key: _card,
                                  child: TrainerCard(team: value),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Text(
                        l10n.battleQrHint,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          fontWeight: FontWeight.w600,
                          color: PopColors.white.withValues(alpha: 0.7),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _ActionTile(
                              label: l10n.battleScanRival,
                              icon: Icons.qr_code_scanner_rounded,
                              primary: true,
                              onTap: _scan,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _ActionTile(
                              label: l10n.battleShareTeam,
                              icon: Icons.send_rounded,
                              onTap: _sharing ? null : () => _share(value),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _ActionTile(
                              label: l10n.battlePasteCode,
                              icon: Icons.content_paste_rounded,
                              onTap: _paste,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          AsyncError(:final error) => SafeArea(
            child: MessageView(
              message: l10n.failureMessage(error),
              actionLabel: l10n.retry,
              onAction: () => ref.invalidate(sharedTeamProvider(widget.teamId)),
            ),
          ),
          _ => const LoadingView(),
        },
      ),
    );
  }
}

/// Sends the card behind [card] as a picture plus the code as text, so the
/// other phone can scan the picture from another screen or paste the text.
Future<void> shareTeamCard(BuildContext context, GlobalKey card, SharedTeam team) async {
  final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
  final l10n = context.l10n;
  final box = context.findRenderObject() as RenderBox?;
  final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;
  try {
    final boundary = card.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 3);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    await SharePlus.instance.share(
      ShareParams(
        text: l10n.battleShareMessage(team.name, team.encode()),
        files: [
          XFile.fromData(
            bytes!.buffer.asUint8List(),
            mimeType: 'image/png',
            name: 'pokedex-battle-team.png',
          ),
        ],
        sharePositionOrigin: origin,
      ),
    );
  } on Object {
    messenger.showSnackBar(SnackBar(content: Text(l10n.shareFailed)));
  }
}

/// Deals the card in: it rises, untilts and settles, then a gleam crosses
/// it now and then.
class CardEntrance extends StatefulWidget {
  const CardEntrance({super.key, required this.child});

  final Widget child;

  @override
  State<CardEntrance> createState() => _CardEntranceState();
}

class _CardEntranceState extends State<CardEntrance> with TickerProviderStateMixin {
  late final _enter = AnimationController(vsync: this, duration: const Duration(milliseconds: 700))
    ..forward();
  late final _gleam = AnimationController(vsync: this, duration: const Duration(seconds: 4));

  @override
  void initState() {
    super.initState();
    _enter.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) unawaited(_gleam.repeat());
    });
  }

  @override
  void dispose() {
    _enter.dispose();
    _gleam.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    final enter = CurvedAnimation(parent: _enter, curve: Curves.easeOutBack);
    return AnimatedBuilder(
      animation: Listenable.merge([_enter, _gleam]),
      builder: (context, child) {
        final t = enter.value;
        return Opacity(
          opacity: _enter.value.clamp(0, 1),
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.translationValues(0, (1 - t) * 120, 0)
              ..rotateZ((1 - t) * -0.18)
              ..scaleByDouble(0.9 + 0.1 * t, 0.9 + 0.1 * t, 1, 1),
            child: Stack(
              children: [
                child!,
                // The gleam crosses in the first quarter of each loop.
                Positioned.fill(
                  child: IgnorePointer(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(TrainerCard.radius),
                      child: CustomPaint(painter: _GleamPainter(_gleam.value * 4)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}

class _GleamPainter extends CustomPainter {
  _GleamPainter(this.t);

  /// 0 to 1 while crossing; anything above 1 draws nothing.
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final x = -size.width * 0.6 + t * size.width * 2.2;
    final rect = Rect.fromLTWH(x, -size.height * 0.2, size.width * 0.35, size.height * 1.4);
    canvas
      ..save()
      ..translate(rect.center.dx, rect.center.dy)
      ..rotate(0.35)
      ..translate(-rect.center.dx, -rect.center.dy)
      ..drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            colors: [
              PopColors.white.withValues(alpha: 0),
              PopColors.white.withValues(alpha: 0.22),
              PopColors.white.withValues(alpha: 0),
            ],
          ).createShader(rect),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_GleamPainter oldDelegate) => oldDelegate.t != t;
}

/// The team's trainer card: name, the six Pokémon moving, and the code.
/// Solid, so the picture sent from it looks the same in any chat.
class TrainerCard extends StatelessWidget {
  const TrainerCard({super.key, required this.team, this.label});

  final SharedTeam team;

  /// Whose team it is; "Your team" by default.
  final String? label;

  static const radius = 30.0;
  static const width = 320.0;
  static const _color = Color(0xFF26252F);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: _color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: PopColors.white.withValues(alpha: 0.12)),
        boxShadow: const [
          BoxShadow(color: Color(0x80000000), blurRadius: 34, offset: Offset(0, 18)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -80,
            top: -70,
            child: Transform.rotate(
              angle: 0.4,
              child: BallOutline(size: 240, color: PopColors.coral.withValues(alpha: 0.35)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  label ?? l10n.battleYourTeam,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: PopColors.white.withValues(alpha: 0.65),
                  ),
                ),
                Transform(
                  transform: Matrix4.skewX(-0.14),
                  alignment: Alignment.centerLeft,
                  child: Text(
                    team.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.8,
                      height: 1.15,
                      color: PopColors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 50,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final id in team.pokemonIds) BattleSpriteIcon(pokemonId: id, size: 46),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: PopColors.white,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: QrImageView(
                    data: team.encode(),
                    padding: EdgeInsets.zero,
                    semanticsLabel: l10n.battleQrShow,
                    eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: PopColors.ink),
                    dataModuleStyle: const QrDataModuleStyle(
                      dataModuleShape: QrDataModuleShape.square,
                      color: PopColors.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One of the three ways to get the rival's team.
class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.label,
    required this.icon,
    required this.onTap,
    this.primary = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      child: Material(
        color: primary ? PopColors.coral : PopColors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Opacity(
            opacity: enabled ? 1 : 0.45,
            child: SizedBox(
              height: 96,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 28, color: PopColors.white),
                    const SizedBox(height: 8),
                    Text(
                      label,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.2,
                        fontWeight: FontWeight.w800,
                        color: PopColors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The camera, looking for a team code. Pops with the [SharedTeam] it reads.
class RivalScannerScreen extends StatefulWidget {
  const RivalScannerScreen({super.key});

  @override
  State<RivalScannerScreen> createState() => _RivalScannerScreenState();
}

class _RivalScannerScreenState extends State<RivalScannerScreen> {
  final _controller = MobileScannerController(formats: const [BarcodeFormat.qrCode]);
  var _done = false;

  /// What went wrong with the last code read, shown for a moment.
  String? _problem;
  Timer? _hideProblem;

  bool get _invalid => _problem != null;

  @override
  void dispose() {
    _hideProblem?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _flash(String problem) {
    setState(() => _problem = problem);
    _hideProblem?.cancel();
    _hideProblem = Timer(const Duration(milliseconds: 2800), () {
      if (mounted) setState(() => _problem = null);
    });
  }

  /// Pops with the first team code in [capture]; true when there was one.
  bool _accept(BarcodeCapture? capture) {
    if (_done) return true;
    for (final barcode in capture?.barcodes ?? const <Barcode>[]) {
      final team = SharedTeam.find(barcode.rawValue ?? '');
      if (team == null) continue;
      _done = true;
      Navigator.of(context).pop(team);
      return true;
    }
    return false;
  }

  void _onDetect(BarcodeCapture capture) {
    if (!_accept(capture) && capture.barcodes.isNotEmpty) _flash(context.l10n.battleScanInvalid);
  }

  /// Reads the code from a picture, such as the card a rival sent by chat.
  Future<void> _pickImage() async {
    final noCode = context.l10n.battleImageNoCode;
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked == null || !mounted) return;
    BarcodeCapture? capture;
    try {
      capture = await _controller.analyzeImage(picked.path, formats: const [BarcodeFormat.qrCode]);
    } on Object {
      capture = null;
    }
    if (!mounted) return;
    if (!_accept(capture)) _flash(noCode);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: PopColors.ink,
      body: Stack(
        children: [
          Positioned.fill(
            child: MobileScanner(
              controller: _controller,
              onDetect: _onDetect,
              errorBuilder: (context, error) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    error.errorCode == MobileScannerErrorCode.permissionDenied
                        ? l10n.battleCameraDenied
                        : l10n.failureMessage(error),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: PopColors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Center(
            child: SizedBox.square(
              dimension: 250,
              child: CustomPaint(
                painter: _FramePainter(_invalid ? PopColors.coral : PopColors.white),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const PopBackButton(dark: false),
                  const Spacer(),
                  Center(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      decoration: BoxDecoration(
                        color: _invalid ? PopColors.coral : PopColors.white,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        _problem ?? l10n.battleScanHint,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: _invalid ? PopColors.white : PopColors.ink,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: OutlinedButton.icon(
                      onPressed: _pickImage,
                      icon: const Icon(Icons.photo_library_rounded, size: 20),
                      label: Text(l10n.battlePickImage),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: PopColors.white,
                        backgroundColor: PopColors.ink.withValues(alpha: 0.55),
                        side: BorderSide(
                          color: PopColors.white.withValues(alpha: 0.45),
                          width: 1.5,
                        ),
                        minimumSize: const Size(0, 48),
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        shape: const StadiumBorder(),
                        textStyle: const TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Four rounded corner brackets around the scan area.
class _FramePainter extends CustomPainter {
  _FramePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const arm = 46.0;
    const r = 26.0;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    for (var quarter = 0; quarter < 4; quarter++) {
      canvas
        ..save()
        ..translate(size.width / 2, size.height / 2)
        ..rotate(quarter * math.pi / 2)
        ..translate(-size.width / 2, -size.height / 2)
        ..drawPath(
          Path()
            ..moveTo(0, arm)
            ..lineTo(0, r)
            ..arcToPoint(const Offset(r, 0), radius: const Radius.circular(r))
            ..lineTo(arm, 0),
          paint,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_FramePainter oldDelegate) => oldDelegate.color != color;
}
