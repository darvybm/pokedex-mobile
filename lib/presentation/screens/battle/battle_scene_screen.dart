import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pokedex/data/repositories/battle_history_repository.dart';
import 'package:pokedex/domain/battle/battle_engine.dart';
import 'package:pokedex/domain/battle/battle_log.dart';
import 'package:pokedex/domain/battle/shared_team.dart';
import 'package:pokedex/domain/battle/team_code.dart';
import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/domain/pokemon_type.dart';
import 'package:pokedex/domain/sprites.dart';
import 'package:pokedex/presentation/formatters.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/battle_providers.dart';
import 'package:pokedex/presentation/providers/data_providers.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/presentation/screens/battle/battle_narration.dart';
import 'package:pokedex/presentation/screens/battle/scene/battle_arena.dart';
import 'package:pokedex/presentation/screens/battle/scene/battle_effects.dart';
import 'package:pokedex/presentation/screens/battle/scene/battle_intro.dart';
import 'package:pokedex/presentation/screens/battle/scene/battle_scene.dart';
import 'package:pokedex/presentation/screens/battle/scene/battle_sound.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/pokeball_loader.dart';
import 'package:pokedex/presentation/widgets/pop.dart';
import 'package:pokedex/presentation/widgets/state_views.dart';
import 'package:share_plus/share_plus.dart';

/// Who the user's team battles.
sealed class BattleRival {
  const BattleRival();
}

/// Another of the user's own teams.
class OwnTeamRival extends BattleRival {
  const OwnTeamRival(this.teamId);

  final int teamId;
}

/// A team scanned from another phone.
class ScannedRival extends BattleRival {
  const ScannedRival(this.team);

  final SharedTeam team;
}

/// Simulates a battle and plays it as an animated scene, after a short
/// "getting ready" intro while the engine works and the sprites and cries
/// download.
///
/// Every battle played goes to the history; a battle from the history
/// ([BattleSceneScreen.replay]) is the same battle again and is not added
/// twice.
class BattleSceneScreen extends ConsumerStatefulWidget {
  const BattleSceneScreen({super.key, required int this.myTeamId, required this.rival})
    : myTeam = null,
      firstRound = 0,
      replay = false;

  /// A battle from the history, with both teams as they were then.
  BattleSceneScreen.replay({super.key, required BattleHistoryEntry entry})
    : myTeamId = null,
      myTeam = entry.mine,
      rival = ScannedRival(entry.rival),
      firstRound = entry.round,
      replay = true;

  /// One of the user's teams, as it is now...
  final int? myTeamId;

  /// ...or the user's team as it was saved in the history.
  final SharedTeam? myTeam;
  final BattleRival rival;
  final int firstRound;
  final bool replay;

  static Route<void> route({required int myTeamId, required BattleRival rival}) =>
      MaterialPageRoute<void>(
        builder: (_) => BattleSceneScreen(myTeamId: myTeamId, rival: rival),
      );

  static Route<void> replayRoute(BattleHistoryEntry entry) =>
      MaterialPageRoute<void>(builder: (_) => BattleSceneScreen.replay(entry: entry));

  @override
  ConsumerState<BattleSceneScreen> createState() => _BattleSceneScreenState();
}

/// Everything the scene needs, ready.
class _Prepared {
  const _Prepared({
    required this.match,
    required this.record,
    required this.events,
    required this.cast,
    required this.formIds,
    required this.arena,
  });

  final BattleMatch match;
  final BattleRecord record;
  final List<BattleEvent> events;
  final BattleCast cast;
  final Map<String, int> formIds;
  final BattleArena arena;
}

class _BattleSceneScreenState extends ConsumerState<BattleSceneScreen> {
  final _sound = BattleSound();
  late var _round = widget.firstRound;
  BattleMatch? _preparing;
  _Prepared? _prepared;

  /// The poster has opened on the arena: the battle can show.
  var _opened = false;

  @override
  void initState() {
    super.initState();
    _sound.preloadEffects().ignore();
  }

  @override
  void dispose() {
    _sound.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  void _again() => setState(() {
    _round++;
    _prepared = null;
    _preparing = null;
    _opened = false;
  });

  /// Downloads what the first seconds of the scene show, then starts it.
  Future<void> _prepare(
    BattleMatch match,
    BattleRecord record,
    Map<String, List<PokemonSummary>> members,
  ) async {
    _preparing = match;
    final events = BattleLog.parse(record.log);
    final repository = ref.read(pokemonRepositoryProvider);
    final formIds = <String, int>{};
    final arena = BattleArenas.forSeed(match.seed);
    final forms = {for (final e in events.whereType<FormChangeEvent>()) e.pokeApiName};

    Future<void> downloads() async {
      for (final form in forms) {
        final summary = await repository.summaryByName(form);
        if (summary != null) formIds[form] = summary.id;
      }
      if (!mounted) return;
      await Future.wait([
        precacheImage(AssetImage(arena.asset), context),
        for (final side in ['p1', 'p2'])
          for (final summary in members[side]!)
            BattleSprite.precache(context, summary.id, back: side == match.mySide),
        for (final e in events.whereType<FormChangeEvent>())
          if (formIds[e.pokeApiName] case final id?)
            BattleSprite.precache(context, id, back: e.actor.side == match.mySide),
        // The end-of-battle result draws the official artwork.
        for (final id in {
          for (final side in ['p1', 'p2']) ...members[side]!.map((m) => m.id),
          ...formIds.values,
        })
          precacheImage(
            CachedNetworkImageProvider(Sprites.officialArtwork(id)),
            context,
            onError: (_, _) {},
          ),
        _sound.preload([
          ...members['p1']!.map((m) => m.id),
          ...members['p2']!.map((m) => m.id),
          ...formIds.values,
        ]),
      ]);
    }

    await downloads()
        .timeout(const Duration(seconds: 8), onTimeout: () {})
        .catchError((Object _) {});
    if (!mounted || _preparing != match) return;
    if (!widget.replay || match.round != widget.firstRound) {
      unawaited(_remember(match, record, events, members));
    }
    setState(
      () => _prepared = _Prepared(
        match: match,
        record: record,
        events: events,
        cast: BattleCast(
          members: members,
          teamNames: {'p1': match.p1.name, 'p2': match.p2.name},
          mySide: match.mySide,
          airborne: {
            for (final side in ['p1', 'p2'])
              side: [
                for (final (i, member) in match.side(side).members.indexed)
                  BattleIds.of(member.set.ability) == 'levitate' ||
                      (members[side]![i].types.contains(PokemonType.flying)),
              ],
          },
        ),
        formIds: formIds,
        arena: arena,
      ),
    );
  }

  /// Adds the battle to the history.
  Future<void> _remember(
    BattleMatch match,
    BattleRecord record,
    List<BattleEvent> events,
    Map<String, List<PokemonSummary>> members,
  ) async {
    final winner = record.winner;
    final fainted = winner == null
        ? 0
        : events.whereType<FaintEvent>().where((e) => e.actor.side == winner).length;
    try {
      await ref
          .read(battleHistoryRepositoryProvider)
          .add(
            mine: match.mine,
            rival: match.rival,
            round: match.round,
            outcome: switch (winner) {
              null => BattleOutcome.draw,
              final side when side == match.mySide => BattleOutcome.win,
              _ => BattleOutcome.loss,
            },
            turns: record.turns,
            remaining: winner == null ? 0 : math.max(0, members[winner]!.length - fainted),
          );
    } on Object {
      return; // The battle still plays; it just isn't in the history.
    }
    ref
      ..invalidate(battleHistoryProvider)
      ..invalidate(battleTallyProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final mine = switch (widget.myTeam) {
      final team? => AsyncData(team),
      null => ref.watch(sharedTeamProvider(widget.myTeamId!)),
    };
    final rival = switch (widget.rival) {
      OwnTeamRival(:final teamId) => ref.watch(sharedTeamProvider(teamId)),
      ScannedRival(:final team) => AsyncData(team),
    };
    final match = switch ((mine, rival)) {
      (AsyncData(value: final a), AsyncData(value: final b)) => BattleMatch(a, b, round: _round),
      _ => null,
    };
    final record = match == null ? null : ref.watch(battleProvider(match));
    final p1 = match == null ? null : _members(ref, match.p1);
    final p2 = match == null ? null : _members(ref, match.p2);

    final error = mine.error ?? rival.error ?? record?.error;
    final Widget body;
    if (error != null) {
      body = MessageView(
        message: error is BattleEngineException ? l10n.battleFailed : l10n.failureMessage(error),
        actionLabel: l10n.retry,
        onAction: () {
          if (match != null) ref.invalidate(battleProvider(match));
          if (widget.myTeamId case final id?) ref.invalidate(sharedTeamProvider(id));
        },
      );
    } else {
      if (match != null &&
          record?.value != null &&
          p1 != null &&
          p2 != null &&
          _preparing != match) {
        final members = {'p1': p1, 'p2': p2};
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _preparing != match) unawaited(_prepare(match, record!.value!, members));
        });
      }
      final prepared = _prepared != null && _prepared!.match == match ? _prepared : null;
      // The battle sits below the intro, at its start, as soon as it is
      // ready: the intro opens onto it and then goes away.
      body = Stack(
        key: const ValueKey('battle'),
        children: [
          if (prepared != null)
            BattleScenePlayer(
              key: ValueKey(prepared.match),
              record: prepared.record,
              events: prepared.events,
              cast: prepared.cast,
              formIds: prepared.formIds,
              arena: prepared.arena,
              sound: _sound,
              leadsOnField: true,
              waitForIntro: !_opened,
              onAgain: _again,
              onChangeRival: () => Navigator.of(context).maybePop(),
              onFullLog: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => _FullLogScreen(
                    events: prepared.events,
                    cast: prepared.cast,
                    record: prepared.record,
                  ),
                ),
              ),
            ),
          if (!_opened)
            Positioned.fill(
              child: _Intro(
                key: ValueKey(('intro', _round)),
                ready: prepared != null,
                onOpened: () {
                  if (mounted) setState(() => _opened = true);
                },
                sound: _sound,
                mine: match?.mine ?? mine.value,
                rival: match?.rival ?? rival.value,
                mineMembers: match == null ? null : (match.mySide == 'p1' ? p1 : p2),
                rivalMembers: match == null ? null : (match.mySide == 'p1' ? p2 : p1),
              ),
            ),
        ],
      );
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: ArenaColors.wallTop,
        // The scene runs under the status bar; it keeps its own safe areas.
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 450),
          child: error == null ? body : SafeArea(key: const ValueKey('message'), child: body),
        ),
      ),
    );
  }

  /// Catalog entries for a team, one per member even if the catalog misses
  /// one (a team from a phone with newer data).
  static List<PokemonSummary>? _members(WidgetRef ref, SharedTeam team) {
    final found = ref.watch(pokemonSummariesProvider(PokemonIds(team.pokemonIds))).value;
    if (found == null) return null;
    final byId = {for (final s in found) s.id: s};
    return [
      for (final m in team.members)
        byId[m.pokemonId] ??
            PokemonSummary(id: m.pokemonId, name: m.set.species.toLowerCase(), types: const []),
    ];
  }
}

// ------------------------------------------------------------------ intro

/// The clash of types ([BattleIntro]) for this battle: the two leads with
/// their type icons and its sounds. It waits just before the field opens
/// until the battle is ready, then opens onto it.
class _Intro extends StatefulWidget {
  const _Intro({
    super.key,
    required this.ready,
    required this.onOpened,
    required this.sound,
    required this.mine,
    required this.rival,
    required this.mineMembers,
    required this.rivalMembers,
  });

  /// The battle is ready, below the intro: the field can open onto it.
  final bool ready;

  /// Called when the field is open: the battle shows.
  final VoidCallback onOpened;
  final BattleSound sound;
  final SharedTeam? mine;
  final SharedTeam? rival;
  final List<PokemonSummary>? mineMembers;
  final List<PokemonSummary>? rivalMembers;

  @override
  State<_Intro> createState() => _IntroState();
}

class _IntroState extends State<_Intro> {
  static const _night = Color(0xFF0E0D12);

  /// Each lead type's white glyph, as a picture (null if it failed).
  final _icons = <PokemonType, ImageProvider?>{};
  final _timers = <Timer>[];
  var _loadingIcons = false;

  /// The intro stopped to wait for the battle.
  var _held = false;

  PokemonSummary? get _myLead => widget.mineMembers?.firstOrNull;
  PokemonSummary? get _rivalLead => widget.rivalMembers?.firstOrNull;
  List<PokemonType> get _types => [?_myLead?.types.firstOrNull, ?_rivalLead?.types.firstOrNull];

  @override
  void initState() {
    super.initState();
    unawaited(_loadIcons());
  }

  @override
  void didUpdateWidget(_Intro oldWidget) {
    super.didUpdateWidget(oldWidget);
    unawaited(_loadIcons());
  }

  @override
  void dispose() {
    for (final timer in _timers) {
      timer.cancel();
    }
    super.dispose();
  }

  Future<void> _loadIcons() async {
    final missing = _types.where((type) => !_icons.containsKey(type)).toSet();
    if (missing.isEmpty || _loadingIcons) return;
    _loadingIcons = true;
    for (final type in missing) {
      _icons[type] = await _typeIcon(type);
    }
    _loadingIcons = false;
    if (!mounted) return;
    setState(() {});
    unawaited(_loadIcons());
  }

  /// The type's white glyph from the app's icons, drawn into a picture.
  static Future<ImageProvider?> _typeIcon(PokemonType type) async {
    try {
      final info = await vg.loadPicture(
        SvgAssetLoader('assets/images/types/${type.name}.svg'),
        null,
      );
      const side = 96;
      final recorder = ui.PictureRecorder();
      Canvas(recorder)
        ..scale(side / info.size.width, side / info.size.height)
        ..drawPicture(info.picture);
      info.picture.dispose();
      final picture = recorder.endRecording();
      final image = await picture.toImage(side, side);
      picture.dispose();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      return bytes == null ? null : MemoryImage(bytes.buffer.asUint8List());
    } on Object {
      return null; // The tag just shows its color.
    }
  }

  void _after(int milliseconds, VoidCallback action) => _timers.add(
    Timer(Duration(milliseconds: milliseconds), () {
      if (mounted) action();
    }),
  );

  void _cue(IntroCue cue) {
    final sound = widget.sound;
    switch (cue) {
      case IntroCue.rush:
        sound.play(Sfx.whoosh, volume: 0.55);
        _after(90, () => sound.play(Sfx.whoosh, volume: 0.55));
      case IntroCue.hit:
        sound.play(Sfx.vs, volume: 0.95);
        _after(260, () => sound.play(Sfx.charge, volume: 0.45));
      case IntroCue.reveal:
        if (_rivalLead case final lead?) sound.cry(lead.id);
        _after(650, () {
          if (_myLead case final lead?) sound.cry(lead.id);
        });
      case IntroCue.open:
        sound.play(Sfx.whoosh, volume: 0.8);
      case IntroCue.land:
        break; // It opens onto the battle; nothing lands.
    }
  }

  IntroFighter _fighter(PokemonSummary lead, SharedTeam? team, {required bool player}) {
    final type = lead.types.firstOrNull;
    return IntroFighter(
      name: Formatters.displayName(lead.name),
      types: lead.types.isEmpty ? const ['normal'] : [for (final t in lead.types) t.name],
      art: CachedNetworkImageProvider(Sprites.officialArtwork(lead.id)),
      typeIcon: type == null ? null : _icons[type],
      // The artwork faces left; the user's Pokémon faces the rival.
      flipArt: player,
      level: team?.members.firstOrNull?.set.level ?? 50,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final padding = MediaQuery.paddingOf(context);
    final mine = _myLead;
    final rival = _rivalLead;
    final canStart = mine != null && rival != null && _types.every(_icons.containsKey);
    final player = canStart ? _fighter(mine, widget.mine, player: true) : null;
    final foe = canStart ? _fighter(rival, widget.rival, player: false) : null;
    return Stack(
      children: [
        Positioned.fill(
          child: player == null || foe == null
              ? const ColoredBox(color: _night)
              : BattleIntro(
                  player: player,
                  rival: foe,
                  fontFamily: AppTheme.fontFamily,
                  showHud: false,
                  revealBelow: true,
                  holdBeforeOpen: !widget.ready,
                  onHold: () {
                    if (mounted) setState(() => _held = true);
                  },
                  onCue: _cue,
                  onFinished: widget.onOpened,
                  semanticLabel: l10n.battleIntroLabel(player.name, foe.name),
                  startMessage: l10n.battleStartMessage,
                ),
        ),
        // Hidden while the intro plays, so it covers none of its texts;
        // there while nothing moves yet or while the battle gets ready.
        Positioned(
          left: 20,
          top: padding.top + 12,
          child: IgnorePointer(
            ignoring: player != null && !(_held && !widget.ready),
            child: AnimatedOpacity(
              opacity: player == null || (_held && !widget.ready) ? 1 : 0,
              duration: const Duration(milliseconds: 200),
              child: const PopBackButton(dark: false),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: padding.bottom + 22,
          child: IgnorePointer(
            child: Center(
              child: AnimatedOpacity(
                opacity: _held && !widget.ready ? 1 : 0,
                duration: const Duration(milliseconds: 250),
                child: const _Preparing(),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// "Getting the battle ready", shown only if the intro has to wait for it.
class _Preparing extends StatelessWidget {
  const _Preparing();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: ArenaColors.wallTop.withValues(alpha: 0.85),
      borderRadius: BorderRadius.circular(999),
    ),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 18, 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const PokeballLoader(size: 24),
          const SizedBox(width: 10),
          Text(
            context.l10n.battlePreparing,
            style: const TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: PopColors.white,
              decoration: TextDecoration.none,
            ),
          ),
        ],
      ),
    ),
  );
}

// ---------------------------------------------------------------- full log

class _FullLogScreen extends ConsumerWidget {
  const _FullLogScreen({required this.events, required this.cast, required this.record});

  final List<BattleEvent> events;
  final BattleCast cast;
  final BattleRecord record;

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.battleExportFailed;
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;
    final text = battleLogText(
      context,
      ref,
      events: events,
      cast: cast,
      turns: record.turns,
      winner: record.winner,
    );
    final stamp = DateTime.now()
        .toIso8601String()
        .substring(0, 16)
        .replaceAll(RegExp('[^0-9]'), '');
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              utf8.encode(text),
              mimeType: 'text/plain',
              name: 'dexlab-battle-$stamp.txt',
            ),
          ],
          sharePositionOrigin: origin,
        ),
      );
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final mine = cast.mySide;
    final rival = mine == 'p1' ? 'p2' : 'p1';
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            ScreenHeader(
              title: l10n.battleFullLog,
              subtitle: l10n.battleVersus(cast.teamNames[mine] ?? '', cast.teamNames[rival] ?? ''),
              trailing: Builder(
                builder: (context) => RoundButton(
                  icon: Icons.ios_share_rounded,
                  tooltip: l10n.battleExportLog,
                  onPressed: () => _export(context, ref),
                ),
              ),
            ),
            const SizedBox(height: 8),
            BattleLogList(events: events, cast: cast),
          ],
        ),
      ),
    );
  }
}
