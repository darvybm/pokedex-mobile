import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:pokedex/domain/battle/battle_engine.dart';
import 'package:pokedex/domain/battle/battle_log.dart';
import 'package:pokedex/domain/battle/battle_script.dart';
import 'package:pokedex/domain/pokemon_type.dart';
import 'package:pokedex/domain/sprites.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/screens/battle/battle_narration.dart';
import 'package:pokedex/presentation/screens/battle/scene/battle_arena.dart';
import 'package:pokedex/presentation/screens/battle/scene/battle_effects.dart';
import 'package:pokedex/presentation/screens/battle/scene/battle_result.dart';
import 'package:pokedex/presentation/screens/battle/scene/battle_sound.dart';
import 'package:pokedex/presentation/screens/battle/scene/battle_victory.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/pop.dart';

/// Plays a simulated battle as an animated scene: the rival on top, the
/// user's Pokémon from the back below, with cries, hit effects in the move's
/// type color and a line of commentary per event. Pause (or tap the scene),
/// four speeds, a turn back or forward, and skip to the result; the full
/// written log is one tap away at the end.
class BattleScenePlayer extends ConsumerStatefulWidget {
  const BattleScenePlayer({
    super.key,
    required this.record,
    required this.events,
    required this.cast,
    required this.formIds,
    required this.arena,
    required this.sound,
    required this.onAgain,
    required this.onChangeRival,
    required this.onFullLog,
    this.leadsOnField = false,
    this.waitForIntro = false,
  });

  final BattleRecord record;
  final List<BattleEvent> events;
  final BattleCast cast;

  /// Pokédex ids of the forms the battle switches to (Megas), by API name.
  final Map<String, int> formIds;
  final BattleArena arena;
  final BattleSound sound;
  final VoidCallback onAgain;
  final VoidCallback onChangeRival;
  final VoidCallback onFullLog;

  /// The intro already sent the leads out: the battle starts with them on
  /// the field instead of playing their switch-ins.
  final bool leadsOnField;

  /// The intro still covers the battle: it starts once this goes false.
  final bool waitForIntro;

  /// Room the controls (or the result) take at the bottom.
  static const bottomPanel = 196.0;

  @override
  ConsumerState<BattleScenePlayer> createState() => _BattleScenePlayerState();
}

class _BattleScenePlayerState extends ConsumerState<BattleScenePlayer>
    with TickerProviderStateMixin {
  late final BattleScript _script = BattleScript(widget.events);
  late final AnimationController _beat = AnimationController(vsync: this)
    ..addStatusListener(_onBeatStatus);
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..repeat();

  var _index = -1;
  var _field = BattleField();
  var _paused = false;
  var _speed = 1.0;

  /// Playback speeds the speed button cycles through.
  static const _speeds = [1.0, 2.0, 4.0, 0.5];
  var _finished = false;

  /// The last event with a line of commentary, and its index.
  BattleEvent? _spoken;
  var _spokenIndex = -1;

  String get _mySide => widget.cast.mySide;
  String get _rivalSide => _mySide == 'p1' ? 'p2' : 'p1';

  @override
  void initState() {
    super.initState();
    if (widget.leadsOnField) {
      var leads = 0;
      while (leads < _script.length && _script.events[leads] is SwitchEvent) {
        leads++;
      }
      if (leads > 0) {
        _field = _script.fieldAfter(leads);
        _index = leads - 1;
      }
    }
    if (!widget.waitForIntro) _start();
  }

  @override
  void didUpdateWidget(BattleScenePlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.waitForIntro && !widget.waitForIntro) _start();
  }

  /// Plays the first event after a short beat.
  void _start() {
    final first = _index;
    Future<void>.delayed(const Duration(milliseconds: 350), () {
      if (mounted && _index == first && !_paused) _advance();
    });
  }

  @override
  void dispose() {
    widget.sound.stop();
    _beat.dispose();
    _loop.dispose();
    super.dispose();
  }

  void _onBeatStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && !_paused && mounted) _advance();
  }

  void _advance() {
    if (_index + 1 >= _script.length) {
      setState(() => _finished = true);
      return;
    }
    final event = _script.events[++_index];
    _field.apply(event);
    if (event is WinEvent && event.side != null) {
      // The result animation picks up from here, with its own sounds.
      setState(() => _finished = true);
      return;
    }
    _react(event);
    setState(() {
      if (event is! TurnEvent && event is! FormChangeEvent && event is! CureStatusEvent) {
        _spoken = event;
        _spokenIndex = _index;
      }
    });
    _beat
      ..duration = BattleScript.durationOf(event) * (1 / _speed)
      ..forward(from: 0);
  }

  int _pokemonId(BattleActor actor) {
    final form = _field.side(actor.side).mon(actor.slot).form;
    return widget.formIds[form] ?? widget.cast.summaryOf(actor)?.id ?? 0;
  }

  /// Category of the last move used (`physical`, `special`, `status`).
  String? _lastCategory;

  void _later(int milliseconds, VoidCallback action) =>
      Future<void>.delayed(Duration(milliseconds: (milliseconds / _speed).round()), () {
        if (mounted) action();
      });

  /// Sound and vibration for an event.
  void _react(BattleEvent event) {
    final sound = widget.sound;
    switch (event) {
      case TurnEvent():
        sound.play(Sfx.turn, volume: 0.35);
      case SwitchEvent(:final actor):
        sound.play(Sfx.ball, volume: 0.6);
        // It lands at 38% of the switch (1250 ms).
        _later(475, () {
          sound.play(Sfx.hitWeak, volume: 0.55);
          HapticFeedback.lightImpact();
        });
        _later(620, () => sound.cry(_pokemonId(actor)));
      case MoveEvent(:final move):
        final style = widget.record.moves[move];
        _lastCategory = style?.category;
        sound.play(switch (style?.category) {
          'physical' => Sfx.whoosh,
          'special' => Sfx.charge,
          _ => Sfx.statusMove,
        }, volume: 0.55);
      case HpEvent(:final change, :final source) when change < 0:
        final effect = _script.effectivenessAfter(_index);
        sound.play(switch (effect) {
          _ when source != null => Sfx.hitWeak,
          Effectiveness.superEffective => Sfx.hitSuper,
          Effectiveness.resisted => Sfx.hitWeak,
          _ when _lastCategory == 'special' => Sfx.hitSpecial,
          _ => Sfx.hit,
        }, volume: source != null ? 0.4 : 0.8);
      case HpEvent(:final change) when change > 0:
        sound.play(Sfx.heal, volume: 0.5);
      case MissEvent():
        sound.play(Sfx.whoosh, volume: 0.6);
      case StatusEvent():
        sound.play(Sfx.status, volume: 0.6);
      case BoostEvent(:final stages):
        sound.play(stages > 0 ? Sfx.statUp : Sfx.statDown, volume: 0.5);
      case FaintEvent(:final actor):
        sound.cry(_pokemonId(actor), fainting: true);
        _later(380, () => sound.play(Sfx.faint, volume: 0.5));
        HapticFeedback.mediumImpact();
      case MegaEvent(:final actor):
        sound.play(Sfx.mega);
        _later(950, () => sound.cry(_pokemonId(actor)));
        HapticFeedback.heavyImpact();
      case CritEvent():
        sound.play(Sfx.crit);
        HapticFeedback.heavyImpact();
      case EffectivenessEvent(effectiveness: Effectiveness.superEffective):
        HapticFeedback.lightImpact();
      case WinEvent(:final side):
        sound.play(side == _mySide ? Sfx.win : Sfx.lose);
        HapticFeedback.mediumImpact();
      case VolatileEvent(started: true) || AbilityEvent():
        sound.play(Sfx.status, volume: 0.5);
      case SideConditionEvent(started: true) || FieldEvent(started: true):
        sound.play(Sfx.statusMove, volume: 0.55);
      case ChargeEvent():
        sound.play(Sfx.charge, volume: 0.55);
      case ItemEvent(change: ItemChange.eaten || ItemChange.used):
        sound.play(Sfx.heal, volume: 0.4);
      case ProtectEvent() || SubstituteHitEvent():
        sound.play(Sfx.hitWeak, volume: 0.45);
      case FailEvent():
        sound.play(Sfx.whoosh, volume: 0.45);
      default:
        break;
    }
  }

  void _togglePause() {
    if (_finished) return;
    setState(() => _paused = !_paused);
    if (_paused) {
      _beat.stop();
    } else if (_beat.isCompleted || _beat.duration == null) {
      _advance();
    } else {
      _beat.forward();
    }
  }

  void _toggleSpeed() {
    setState(() => _speed = _speeds[(_speeds.indexOf(_speed) + 1) % _speeds.length]);
    if (_index >= 0 && _beat.isAnimating) {
      _beat
        ..duration = BattleScript.durationOf(_script.events[_index]) * (1 / _speed)
        ..forward();
    }
  }

  /// Indexes of the events that start each turn.
  late final List<int> _turnStarts = [
    for (var i = 0; i < _script.length; i++)
      if (_script.events[i] is TurnEvent) i,
  ];

  /// Shows the battle as it stands right after event [index], paused there.
  void _jumpTo(int index) {
    _beat.stop();
    widget.sound.stop();
    setState(() {
      _paused = true;
      _index = index;
      _field = _script.fieldAfter(index + 1);
      // The commentary of the turn's last event so far, if it has one.
      _spoken = null;
      _spokenIndex = -1;
      for (var i = index; i >= 0; i--) {
        final event = _script.events[i];
        if (event is TurnEvent) break;
        if (event is! FormChangeEvent && event is! CureStatusEvent) {
          _spoken = event;
          _spokenIndex = i;
          break;
        }
      }
    });
    // Marks the beat done, so resuming plays the next event.
    _beat.value = 1;
  }

  /// Back to the start of this turn or, right at it, of the one before.
  void _previousTurn() {
    final start = _turnStarts.where((i) => i < _index).lastOrNull;
    if (start != null) _jumpTo(start);
  }

  /// On to the start of the next turn, or to the end after the last one.
  void _nextTurn() {
    final next = _turnStarts.where((i) => i > _index).firstOrNull;
    if (next == null) {
      _skip();
    } else {
      _jumpTo(next);
    }
  }

  void _toggleSound() {
    setState(() => widget.sound.enabled = !widget.sound.enabled);
    if (!widget.sound.enabled) widget.sound.stop();
  }

  /// A side won: the result animation covers the end of the battle.
  bool get _showsResult => _finished && _field.winner != null;

  /// The result animation is done: its buttons, the back button and the
  /// narration show again.
  bool _resultSettled = false;

  void _onResultCue(ResultCue cue) {
    final sound = widget.sound;
    final winner = _field.winner;
    switch (cue) {
      case ResultCue.charge:
        sound.play(Sfx.charge, volume: 0.6);
      case ResultCue.hit:
        sound.play(Sfx.vs);
      case ResultCue.reveal:
        final slot = winner == null ? null : _field.side(winner).active;
        if (slot != null) sound.cry(_pokemonId(BattleActor(side: winner!, slot: slot)));
      case ResultCue.title:
        sound.play(winner == _mySide ? Sfx.win : Sfx.lose);
      case ResultCue.card:
        sound.play(Sfx.statUp, volume: 0.35);
      case ResultCue.hint:
        if (mounted) setState(() => _resultSettled = true);
      case ResultCue.blow || ResultCue.faint:
        break;
    }
  }

  /// Who knocked out the most rivals on [side]: each faint is credited to
  /// the Pokémon facing the one that fell. Ties go to one still standing.
  ({int slot, int kos}) _mvpOf(String side) {
    final replay = BattleField();
    final kos = <int, int>{};
    for (final event in _script.events) {
      if (event is FaintEvent && event.actor.side != side) {
        final slot = replay.side(side).active;
        if (slot != null) kos[slot] = (kos[slot] ?? 0) + 1;
      }
      replay.apply(event);
    }
    final view = _field.side(side);
    var best = view.active ?? 0;
    int score(int slot) => (kos[slot] ?? 0) * 2 + (view.mon(slot).fainted ? 0 : 1);
    for (final slot in kos.keys) {
      if (score(slot) > score(best)) best = slot;
    }
    return (slot: best, kos: kos[best] ?? 0);
  }

  ResultFighter _fighter(BattleActor actor) {
    final summary = widget.cast.summaryOf(actor);
    return ResultFighter(
      name: widget.cast.nameOf(actor),
      types: [for (final type in summary?.types ?? const <PokemonType>[]) type.name],
      art: CachedNetworkImageProvider(Sprites.officialArtwork(_pokemonId(actor))),
      flipArt: actor.side == _mySide,
      hp: _field.side(actor.side).mon(actor.slot).hp,
    );
  }

  Widget _result(BuildContext context) {
    final l10n = context.l10n;
    final winner = _field.winner!;
    final loser = winner == 'p1' ? 'p2' : 'p1';
    final winnerActor = BattleActor(side: winner, slot: _field.side(winner).active ?? 0);
    final loserActor = BattleActor(side: loser, slot: _field.side(loser).active ?? 0);
    final team = widget.cast.members[winner] ?? const [];
    // Standing members first, as the summary card lines them up.
    final slots = [for (var i = 0; i < team.length; i++) i]
      ..sort((a, b) {
        final fa = _field.side(winner).mon(a).fainted ? 1 : 0;
        final fb = _field.side(winner).mon(b).fainted ? 1 : 0;
        return fa != fb ? fa - fb : a - b;
      });
    final mvp = _mvpOf(winner);
    final mvpName = widget.cast.nameOf(BattleActor(side: winner, slot: mvp.slot));
    final teamName = widget.cast.teamNames[winner] ?? '';
    final stage = _stageFor(context, finished: true);
    return BattleResult(
      overBattle: true,
      playerWon: winner == _mySide,
      winner: _fighter(winnerActor),
      loser: _fighter(loserActor),
      winnerTeam: teamName,
      members: [
        for (final slot in slots)
          ResultMember(
            type: team[slot].types.firstOrNull?.name ?? 'normal',
            art: CachedNetworkImageProvider(
              Sprites.officialArtwork(_pokemonId(BattleActor(side: winner, slot: slot))),
            ),
            standing: !_field.side(winner).mon(slot).fainted,
          ),
      ],
      turns: widget.record.turns,
      mvpName: mvpName,
      mvpKos: mvp.kos,
      fontFamily: AppTheme.fontFamily,
      onCue: _onResultCue,
      winnerOnStage: (size) => Positioned.fill(
        child: AnimatedBuilder(
          animation: _loop,
          builder: (context, _) => Stack(
            children: [
              ?stage
                  .withLoop(_loop.value)
                  .spriteOf(winner, size, reduceMotion: MediaQuery.disableAnimationsOf(context)),
            ],
          ),
        ),
      ),
      memberSprite: (index) => FittedBox(
        child: BattleSpriteIcon(
          pokemonId: _pokemonId(BattleActor(side: winner, slot: slots[index])),
          size: 48,
        ),
      ),
      footer: _ResultActions(
        onAgain: widget.onAgain,
        onFullLog: widget.onFullLog,
        onChangeRival: widget.onChangeRival,
      ),
      texts: ResultTexts(
        victory: l10n.battleResultVictory,
        defeat: l10n.battleResultDefeat,
        wins: l10n.battleResultWins,
        standing: l10n.battleResultStanding,
        turns: l10n.battleResultTurns,
        mvp: l10n.battleResultMvp,
        knockedOut: l10n.battleResultKnockedOut,
        level: l10n.battleIntroLevel,
        summary: (won, team, turns, mvp) => won
            ? l10n.battleResultSummaryWon(team, turns, mvp)
            : l10n.battleResultSummaryLost(team, turns, mvp),
      ),
    );
  }

  _Stage _stageFor(BuildContext context, {required bool finished}) {
    final padding = MediaQuery.paddingOf(context);
    return _Stage(
      field: _field,
      // Nothing plays until the first beat: with the leads already
      // out, the last switch-in must not pose them mid-entrance.
      event: _index >= 0 && !_finished && _beat.duration != null ? _script.events[_index] : null,
      t: _beat.value,
      loop: _loop.value,
      cast: widget.cast,
      moves: widget.record.moves,
      arena: widget.arena,
      topInset: padding.top + _header,
      bottomInset: padding.bottom + _bottomPanel,
      pokemonId: _pokemonId,
      speed: _speed,
      finished: finished,
      // The result lifts the winner off the field.
      hidden: _showsResult ? _field.winner : null,
    );
  }

  void _skip() {
    _beat.stop();
    widget.sound.stop();
    setState(() {
      _index = _script.length - 1;
      _field = _script.fieldAfter(_script.length);
      _spoken = _script.events.lastOrNull;
      _spokenIndex = _index;
      _finished = true;
      _paused = false;
    });
  }

  static const _bottomPanel = BattleScenePlayer.bottomPanel;

  /// Room the header takes at the top.
  static const _header = 72.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final padding = MediaQuery.paddingOf(context);
    return Stack(
      children: [
        Positioned.fill(
          child: AnimatedBuilder(
            animation: Listenable.merge([_beat, _loop]),
            builder: (context, _) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _finished ? null : _togglePause,
              child: _stageFor(context, finished: _finished),
            ),
          ),
        ),
        // Shows the battle is paused, over the scene.
        Positioned.fill(
          child: IgnorePointer(
            child: Center(
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 180),
                opacity: _paused && !_finished ? 1 : 0,
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: const Color(0xA6121118),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: const Icon(Icons.pause_rounded, size: 40, color: PopColors.white),
                ),
              ),
            ),
          ),
        ),
        // Darkens the top of the arena so the header and the rival's HUD read
        // on bright skies.
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: padding.top + _header + 120,
          child: const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x8C121118), Color(0x40121118), Color(0x00121118)],
                  stops: [0, 0.55, 1],
                ),
              ),
            ),
          ),
        ),
        // Darkens the bottom of the arena so the commentary reads.
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: padding.bottom + _bottomPanel + 40,
          child: const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x00121118), Color(0xD9121118), Color(0xF2121118)],
                  stops: [0, 0.35, 1],
                ),
              ),
            ),
          ),
        ),
        if (_finished && !_showsResult)
          Positioned.fill(
            child: BattleVictory(
              field: _field,
              cast: widget.cast,
              pokemonId: _pokemonId,
              topInset: padding.top + _header,
              bottomInset: padding.bottom + _bottomPanel,
            ),
          ),
        SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
                child: Row(
                  children: [
                    const PopBackButton(dark: false),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.battleTitle,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              height: 1.1,
                              color: PopColors.white,
                            ),
                          ),
                          Text(
                            l10n.battleVersus(
                              widget.cast.teamNames[_mySide] ?? '',
                              widget.cast.teamNames[_rivalSide] ?? '',
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: PopColors.white.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_field.turn > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: ArenaColors.rail,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          l10n.battleLogTurn(_field.turn),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: PopColors.white,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const Spacer(),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _showsResult
                    ? _Settled(
                        key: const ValueKey('ending'),
                        visible: _resultSettled,
                        child: _Narration(event: _spoken, index: _spokenIndex, cast: widget.cast),
                      )
                    : _finished
                    ? _ResultPanel(
                        key: const ValueKey('result'),
                        record: widget.record,
                        field: _field,
                        cast: widget.cast,
                        onAgain: widget.onAgain,
                        onChangeRival: widget.onChangeRival,
                        onFullLog: widget.onFullLog,
                      )
                    : Column(
                        key: const ValueKey('playing'),
                        children: [
                          _Narration(event: _spoken, index: _spokenIndex, cast: widget.cast),
                          const SizedBox(height: 6),
                          _Controls(
                            paused: _paused,
                            speed: _speed,
                            soundOn: widget.sound.enabled,
                            progress: _script.length == 0 ? 0 : (_index + 1) / _script.length,
                            onPause: _togglePause,
                            onSpeed: _toggleSpeed,
                            onSound: _toggleSound,
                            onSkip: _skip,
                            onPreviousTurn: _turnStarts.any((i) => i < _index)
                                ? _previousTurn
                                : null,
                            onNextTurn: _nextTurn,
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
        if (_showsResult) ...[
          Positioned.fill(child: _result(context)),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
              child: _Settled(visible: _resultSettled, child: const PopBackButton(dark: false)),
            ),
          ),
        ],
      ],
    );
  }
}

/// Hidden while an animation plays over the battle, then quickly back.
class _Settled extends StatelessWidget {
  const _Settled({super.key, required this.visible, required this.child});

  final bool visible;
  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: !visible,
    child: AnimatedOpacity(
      opacity: visible ? 1 : 0,
      duration: const Duration(milliseconds: 200),
      child: child,
    ),
  );
}

/// What to do once the result is on screen: compact ink pills that sit
/// under the summary card.
class _ResultActions extends StatelessWidget {
  const _ResultActions({
    required this.onAgain,
    required this.onFullLog,
    required this.onChangeRival,
  });

  final VoidCallback onAgain;
  final VoidCallback onFullLog;
  final VoidCallback onChangeRival;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget pill(String label, VoidCallback onPressed, {bool primary = false}) => Expanded(
      flex: primary ? 5 : 4,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: primary ? PopColors.white : const Color(0xFF1C1B22),
            foregroundColor: primary ? const Color(0xFF1C1B22) : PopColors.white,
            minimumSize: const Size.fromHeight(44),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            shape: const StadiumBorder(),
            textStyle: const TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          child: FittedBox(child: Text(label, maxLines: 1)),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 13),
      child: Row(
        children: [
          pill(l10n.battleAgain, onAgain, primary: true),
          pill(l10n.battleChangeRival, onChangeRival),
          pill(l10n.battleLogShort, onFullLog),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ stage

class _Stage extends StatelessWidget {
  const _Stage({
    required this.field,
    required this.event,
    required this.t,
    required this.loop,
    required this.cast,
    required this.moves,
    required this.arena,
    required this.topInset,
    required this.bottomInset,
    required this.pokemonId,
    required this.speed,
    required this.finished,
    this.hidden,
  });

  /// A side whose Pokémon is drawn elsewhere (the result's winner).
  final String? hidden;

  _Stage withLoop(double loop) => _Stage(
    field: field,
    event: event,
    t: t,
    loop: loop,
    cast: cast,
    moves: moves,
    arena: arena,
    topInset: topInset,
    bottomInset: bottomInset,
    pokemonId: pokemonId,
    speed: speed,
    finished: finished,
  );

  /// Where each Pokémon stands (on its platform), and where moves aim.
  ({Map<String, Offset> bases, Map<String, Offset> anchors}) _spots(ArenaGeometry geometry) {
    final unit = geometry.unit;
    final mine = cast.mySide;
    final rival = mine == 'p1' ? 'p2' : 'p1';
    final bases = {rival: geometry.map(arena.rivalSpot), mine: geometry.map(arena.mySpot)};
    return (
      bases: bases,
      anchors: {
        rival: bases[rival]! - Offset(0, 46 * unit),
        mine: bases[mine]! - Offset(0, 92 * unit),
      },
    );
  }

  /// [side]'s Pokémon alone, exactly where the stage draws it.
  Widget? spriteOf(String side, Size size, {required bool reduceMotion}) {
    final geometry = ArenaGeometry(arena, size, myFeetY: size.height - bottomInset - 6);
    final spots = _spots(geometry);
    return _sprite(
      side,
      spots.bases[side]!,
      spots.anchors,
      geometry.unit,
      back: side == cast.mySide,
      reduceMotion: reduceMotion,
    )?.sprite;
  }

  final BattleField field;
  final BattleEvent? event;
  final double t;
  final double loop;
  final BattleCast cast;
  final Map<String, MoveStyle> moves;
  final BattleArena arena;

  /// Screen space taken by the header and by the controls.
  final double topInset;
  final double bottomInset;
  final int Function(BattleActor) pokemonId;
  final double speed;
  final bool finished;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        final geometry = ArenaGeometry(arena, Size(w, h), myFeetY: h - bottomInset - 6);
        final unit = geometry.unit;
        final mine = cast.mySide;
        final rival = mine == 'p1' ? 'p2' : 'p1';
        final (:bases, :anchors) = _spots(geometry);

        var shake = Offset.zero;
        if (!reduceMotion && t < 0.6) {
          final strength = switch (event) {
            CritEvent() => 9.0,
            EffectivenessEvent(effectiveness: Effectiveness.superEffective) => 6.0,
            MegaEvent() => 4.0,
            _ => 0.0,
          };
          shake = Offset(math.sin(t * 70) * strength * (1 - t / 0.6) * unit, 0);
        }
        // The crowd's cameras go off on big moments.
        final flash = switch (event) {
          CritEvent() ||
          EffectivenessEvent(effectiveness: Effectiveness.superEffective) ||
          FaintEvent() ||
          MegaEvent() ||
          WinEvent() => math.sin(math.pi * t),
          _ => 0.0,
        };

        final poses = [
          for (final side in [rival, mine])
            if (side != hidden)
              ?_sprite(
                side,
                bases[side]!,
                anchors,
                unit,
                back: side == mine,
                reduceMotion: reduceMotion,
              ),
        ];

        return Transform.translate(
          offset: shake,
          child: ClipRect(
            child: Stack(
              children: [
                Positioned.fill(child: ColoredBox(color: arena.floor)),
                Positioned.fromRect(
                  rect: geometry.imageRect,
                  child: Image.asset(arena.asset, fit: BoxFit.fill, excludeFromSemantics: true),
                ),
                Positioned.fill(
                  child: CustomPaint(
                    painter: ArenaOverlayPainter(
                      geometry: geometry,
                      shadows: [for (final pose in poses) pose.shadow],
                      flash: flash,
                    ),
                  ),
                ),
                for (final pose in poses) pose.sprite,
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: WeatherPainter(weather: field.weather, loop: loop, unit: unit),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: EffectPainter(
                        event: event,
                        t: t,
                        anchors: anchors,
                        unit: unit,
                        moves: moves,
                        colorOf: cast.colorOf,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 18,
                  top: topInset + 6,
                  width: math.min(w * 0.56, 240),
                  child: BattleHud(
                    side: rival,
                    field: field,
                    cast: cast,
                    speed: speed,
                    alignEnd: false,
                  ),
                ),
                // The user's HUD sits low on the right, clear of both
                // Pokémon (the user's stands on the left).
                Positioned(
                  right: 18,
                  bottom: bottomInset + 14,
                  width: math.min(w * 0.5, 230),
                  child: BattleHud(
                    side: mine,
                    field: field,
                    cast: cast,
                    speed: speed,
                    alignEnd: true,
                  ),
                ),
                if (_banner(context) case (final text, final color))
                  Positioned(
                    left: 0,
                    right: 0,
                    top: h * 0.36,
                    child: Center(
                      child: _Banner(text: text, color: color, t: t),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  (String, Color)? _banner(BuildContext context) {
    final l10n = context.l10n;
    return switch (event) {
      CritEvent() => (l10n.battleLogCrit, PopColors.coral),
      EffectivenessEvent(effectiveness: Effectiveness.superEffective) => (
        l10n.battleLogSuper,
        FxColors.statUp,
      ),
      MegaEvent() => (l10n.battleMegaBanner, FxColors.mega),
      _ => null,
    };
  }

  /// The active Pokémon of [side] and its shadow, posed for the current
  /// event. Standing Pokémon keep their feet on the platform (they breathe
  /// instead of bobbing); flying or levitating ones hover over a soft shadow.
  ({Widget sprite, ArenaShadow shadow})? _sprite(
    String side,
    Offset base,
    Map<String, Offset> anchors,
    double unit, {
    required bool back,
    required bool reduceMotion,
  }) {
    final view = field.side(side);
    final slot = view.active;
    if (slot == null) return null;
    final actor = BattleActor(side: side, slot: slot);
    final mon = view.mon(slot);
    final event = this.event;
    final fainting = event is FaintEvent && event.actor == actor;
    if (mon.fainted && !fainting) return null;

    final airborne = cast.isAirborne(actor);
    final phase = (loop + (back ? 0.5 : 0)) * 2 * math.pi;
    final idle = !fainting && !(finished && field.winner != side);
    var lift = airborne ? (26 + (idle ? math.sin(phase) * 5 : 0)) * unit : 0.0;
    var breath = !airborne && idle ? 1 + 0.018 * math.sin(phase) : 1.0;
    var move = Offset.zero;
    var shake = 0.0;
    var scale = 1.0;
    var opacity = 1.0;
    var shadowOpacity = 1.0;
    switch (event) {
      case MoveEvent(actor: final who, :final target, move: final name)
          when who == actor && !(moves[name]?.isStatus ?? true) && target != null:
        final to = anchors[target.side]!;
        final from = anchors[side]!;
        final direction = to == from ? Offset.zero : (to - from) / (to - from).distance;
        move = direction * math.sin(math.pi * (t / 0.4).clamp(0.0, 1.0)) * 34 * unit;
      case HpEvent(actor: final who, :final change) when who == actor && change < 0:
        if (!reduceMotion) shake = math.sin(t * 50) * 7 * unit * (1 - t);
        if (t < 0.55 && (t * 12).floor().isOdd) opacity = 0.2;
      case FaintEvent():
        if (fainting) {
          final u = Curves.easeIn.transform(t);
          // Flyers drop to the ground; everyone sinks a little and fades.
          lift *= 1 - Curves.easeIn.transform((t / 0.5).clamp(0.0, 1.0));
          breath = 1 - 0.25 * u;
          opacity = 1 - u;
          shadowOpacity = opacity;
        }
      case SwitchEvent(actor: final who) when who == actor:
        // Drops onto its platform from above and squashes as it lands.
        final fall = ((t - 0.05) / 0.33).clamp(0.0, 1.0);
        final land = ((t - 0.38) / 0.24).clamp(0.0, 1.0);
        lift += (1 - fall * fall) * 240 * unit;
        breath = 1 - 0.14 * math.sin(math.pi * land);
        opacity = (fall * 4).clamp(0.0, 1.0);
        shadowOpacity = fall;
      case MegaEvent(actor: final who) || FormChangeEvent(actor: final who) when who == actor:
        scale = 1 + 0.14 * math.sin(math.pi * t);
      default:
        break;
    }

    final feet = base + move + Offset(shake, 0);
    final box = 360 * unit;
    final sprite = Positioned(
      left: feet.dx - box / 2,
      top: feet.dy - lift - box + 3 * unit,
      width: box,
      height: box,
      child: IgnorePointer(
        child: Opacity(
          opacity: opacity.clamp(0.0, 1.0),
          child: Transform(
            alignment: Alignment.bottomCenter,
            transform: Matrix4.diagonal3Values(scale * unit, scale * unit * breath, 1),
            // The sprite keeps its own size (min 0) and sits on the bottom
            // edge, which is where its feet are.
            child: OverflowBox(
              minWidth: 0,
              minHeight: 0,
              maxWidth: double.infinity,
              maxHeight: double.infinity,
              alignment: Alignment.bottomCenter,
              child: BattleSprite(
                pokemonId: pokemonId(actor),
                baseId: cast.summaryOf(actor)?.id,
                back: back,
                fallbackSize: back ? 170 : 140,
              ),
            ),
          ),
        ),
      ),
    );
    return (sprite: sprite, shadow: ArenaShadow(base: feet, lift: lift, opacity: shadowOpacity));
  }
}

/// "Critical hit!", "Super effective!", "Mega Evolution!": slanted heavy
/// type that punches in over the arena.
class _Banner extends StatelessWidget {
  const _Banner({required this.text, required this.color, required this.t});

  final String text;
  final Color color;
  final double t;

  @override
  Widget build(BuildContext context) {
    final appear = Curves.easeOutBack.transform((t / 0.22).clamp(0.0, 1.0));
    final fade = t > 0.8 ? (1 - t) / 0.2 : 1.0;
    return Opacity(
      opacity: fade.clamp(0.0, 1.0),
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.skewX(-0.18)
          ..scaleByDouble(0.5 + 0.5 * appear, 0.5 + 0.5 * appear, 1, 1),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
            color: color,
            shadows: const [
              Shadow(color: PopColors.ink, offset: Offset(3, 3)),
              Shadow(color: Color(0x99000000), blurRadius: 14),
            ],
          ),
        ),
      ),
    );
  }
}

// --------------------------------------------------------------- HUD parts

class _Narration extends ConsumerWidget {
  const _Narration({required this.event, required this.index, required this.cast});

  final BattleEvent? event;
  final int index;
  final BattleCast cast;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final event = this.event;
    final text = event == null ? null : battleNarration(context, ref, event, cast);
    final side = event == null ? null : battleEventSide(event);
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      alignment: Alignment.centerLeft,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        layoutBuilder: (current, previous) =>
            Stack(alignment: Alignment.centerLeft, children: [...previous, ?current]),
        child: Text.rich(
          TextSpan(
            children: [
              if (side != null)
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(color: cast.colorOf(side), shape: BoxShape.circle),
                  ),
                ),
              TextSpan(text: text ?? context.l10n.battlePreparing),
            ],
          ),
          key: ValueKey(index),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            height: 1.3,
            color: PopColors.white,
          ),
        ),
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.paused,
    required this.speed,
    required this.soundOn,
    required this.progress,
    required this.onPause,
    required this.onSpeed,
    required this.onSound,
    required this.onSkip,
    required this.onPreviousTurn,
    required this.onNextTurn,
  });

  final bool paused;
  final double speed;
  final bool soundOn;
  final double progress;
  final VoidCallback onPause;
  final VoidCallback onSpeed;
  final VoidCallback onSound;
  final VoidCallback onSkip;
  final VoidCallback? onPreviousTurn;
  final VoidCallback onNextTurn;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final speedLabel = speed < 1
        ? 'x${NumberFormat.decimalPattern(Localizations.localeOf(context).toLanguageTag()).format(speed)}'
        : 'x${speed.round()}';
    Widget small(IconData icon, String tooltip, VoidCallback? onPressed) => Opacity(
      opacity: onPressed == null ? 0.4 : 1,
      child: RoundButton(
        icon: icon,
        tooltip: tooltip,
        background: ArenaColors.rail,
        foreground: PopColors.white,
        onPressed: onPressed ?? () {},
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 4,
              backgroundColor: PopColors.white.withValues(alpha: 0.12),
              color: PopColors.white,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              small(Icons.skip_previous_rounded, l10n.battlePreviousTurn, onPreviousTurn),
              const SizedBox(width: 6),
              RoundButton(
                icon: paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                tooltip: paused ? l10n.battleResume : l10n.battlePause,
                background: PopColors.white,
                size: 48,
                onPressed: onPause,
              ),
              const SizedBox(width: 6),
              small(Icons.skip_next_rounded, l10n.battleNextTurn, onNextTurn),
              const Spacer(),
              Tooltip(
                message: l10n.battleSpeed,
                child: Material(
                  color: speed != 1 ? PopColors.coral : ArenaColors.rail,
                  borderRadius: BorderRadius.circular(99),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(99),
                    onTap: onSpeed,
                    child: SizedBox(
                      height: 44,
                      width: 56,
                      child: Center(
                        child: Text(
                          speedLabel,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: PopColors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              small(
                soundOn ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                soundOn ? l10n.battleSoundOn : l10n.battleSoundOff,
                onSound,
              ),
              const SizedBox(width: 6),
              small(Icons.last_page_rounded, l10n.battleSkip, onSkip),
            ],
          ),
        ],
      ),
    );
  }
}

class _ResultPanel extends StatelessWidget {
  const _ResultPanel({
    super.key,
    required this.record,
    required this.field,
    required this.cast,
    required this.onAgain,
    required this.onChangeRival,
    required this.onFullLog,
  });

  final BattleRecord record;
  final BattleField field;
  final BattleCast cast;
  final VoidCallback onAgain;
  final VoidCallback onChangeRival;
  final VoidCallback onFullLog;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final winner = record.winner;
    final left = winner == null
        ? 0
        : (cast.members[winner]?.length ?? 0) - field.side(winner).faintedCount;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            [
              l10n.battleTurns(record.turns),
              if (winner != null) l10n.battleRemaining(left),
            ].join(' · '),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: PopColors.white.withValues(alpha: 0.65),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: PopButton(label: l10n.battleAgain, light: true, onPressed: onAgain),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: onFullLog,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: PopColors.white,
                    side: BorderSide(color: PopColors.white.withValues(alpha: 0.35), width: 1.5),
                    minimumSize: const Size.fromHeight(56),
                    shape: const StadiumBorder(),
                    textStyle: const TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  child: Text(l10n.battleFullLog),
                ),
              ),
            ],
          ),
          Center(
            child: TextButton(
              onPressed: onChangeRival,
              style: TextButton.styleFrom(foregroundColor: PopColors.white),
              child: Text(
                l10n.battleChangeRival,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
