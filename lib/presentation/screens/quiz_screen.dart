import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/domain/quiz.dart';
import 'package:pokedex/domain/region.dart';
import 'package:pokedex/presentation/formatters.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/collection_providers.dart';
import 'package:pokedex/presentation/providers/data_providers.dart';
import 'package:pokedex/presentation/screens/pokemon_detail_screen.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/pokemon_artwork.dart';
import 'package:pokedex/presentation/widgets/pop.dart';
import 'package:pokedex/presentation/widgets/state_views.dart';

const _background = Color(0xFF9DBBFF);
const _onBackgroundMuted = Color(0xFF1C2A4D);

/// "Who's that Pokémon?": one daily silhouette with two misses allowed and
/// a streak, then unlimited practice rounds that do not count.
class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const QuizScreen()));

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  final _random = math.Random();
  QuizRound? _practice;
  List<int> _practiceGuesses = const [];

  Future<void> _startPractice() async {
    final pool = await ref.read(pokemonRepositoryProvider).allSummaries();
    if (!mounted) return;
    setState(() {
      _practice = QuizRound.random(pool, _random);
      _practiceGuesses = const [];
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final today = ref.watch(quizDayProvider);
    final daily = ref.watch(dailyQuizProvider);
    final progress = ref.watch(quizProgressProvider);

    final Widget body;
    if (_practice case final round?) {
      body = _QuizBody(
        round: round,
        guesses: _practiceGuesses,
        subtitle: l10n.quizPractice,
        streak: null,
        onGuess: (id) => setState(() => _practiceGuesses = [..._practiceGuesses, id]),
        onPractice: _startPractice,
      );
    } else {
      body = switch ((daily, progress)) {
        (AsyncData(value: final round), AsyncData(value: final progress)) => _QuizBody(
          round: round,
          guesses: progress.guessesOn(today),
          subtitle: l10n.quizEyebrow,
          streak: progress.streakOn(today),
          onGuess: (id) =>
              ref.read(quizProgressProvider.notifier).guess(id, answerId: round.answer.id),
          onPractice: _startPractice,
        ),
        (AsyncError(:final error), _) || (_, AsyncError(:final error)) => ErrorView(
          error: error,
          onRetry: () {
            ref
              ..invalidate(dailyQuizProvider)
              ..invalidate(quizProgressProvider);
          },
        ),
        _ => const LoadingView(),
      };
    }

    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(child: body),
    );
  }
}

class _QuizBody extends StatelessWidget {
  const _QuizBody({
    required this.round,
    required this.guesses,
    required this.subtitle,
    required this.streak,
    required this.onGuess,
    required this.onPractice,
  });

  final QuizRound round;
  final List<int> guesses;
  final String subtitle;

  /// `null` in practice, where nothing is tracked.
  final int? streak;
  final ValueChanged<int> onGuess;
  final VoidCallback onPractice;

  int get _answerId => round.answer.id;
  bool get _solved => guesses.contains(_answerId);
  int get _misses => guesses.where((id) => id != _answerId).length;
  bool get _finished => _solved || _misses >= QuizProgress.maxMisses;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final answer = round.answer;
    final answerName = Formatters.displayName(answer.name);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const PopBackButton(),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.quizTitle,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                          height: 1.1,
                        ),
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _onBackgroundMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (streak != null) _Pill(text: l10n.quizStreak(streak!)),
              _Pill(text: l10n.quizAttempts(QuizProgress.maxMisses - _misses)),
            ],
          ),
          Expanded(
            child: _Stage(answer: answer, revealed: _finished, name: answerName),
          ),
          if (_finished)
            _ResultCard(
              solved: _solved,
              name: answerName,
              daily: streak != null,
              onOpen: () => PokemonDetailScreen.open(context, answer),
              onPractice: onPractice,
            )
          else
            _HintCard(answer: answer, showRegion: _misses > 0),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            mainAxisExtent: 60,
            children: [
              for (final option in round.options)
                _OptionButton(
                  label: Formatters.displayName(option.name),
                  state: switch ((option.id == _answerId, guesses.contains(option.id))) {
                    (true, _) when _finished => _OptionState.right,
                    (false, true) => _OptionState.wrong,
                    _ => _finished ? _OptionState.disabled : _OptionState.open,
                  },
                  onTap: () {
                    if (option.id == _answerId) {
                      HapticFeedback.lightImpact();
                    } else {
                      HapticFeedback.heavyImpact();
                      if (_misses + 1 < QuizProgress.maxMisses) {
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(SnackBar(content: Text(l10n.quizWrong)));
                      }
                    }
                    onGuess(option.id);
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    decoration: BoxDecoration(color: PopColors.white, borderRadius: BorderRadius.circular(999)),
    child: Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
  );
}

/// The silhouette over decorative circles, revealed in color at the end.
class _Stage extends StatelessWidget {
  const _Stage({required this.answer, required this.revealed, required this.name});

  final PokemonSummary answer;
  final bool revealed;
  final String name;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = math.min(constraints.maxWidth, constraints.maxHeight);
        final artwork = math.min(270.0, side * 0.82);
        return Stack(
          alignment: Alignment.center,
          children: [
            DecorCircle(size: math.min(330, side), opacity: 0.32),
            DecorCircle(size: math.min(250, side * 0.76), ringWidth: 18),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 450),
              switchInCurve: Curves.easeOutBack,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: ScaleTransition(scale: animation, child: child),
              ),
              child: PokemonArtwork(
                key: ValueKey((answer.id, revealed)),
                url: answer.artworkUrl,
                size: artwork,
                silhouette: !revealed,
                semanticLabel: revealed ? name : context.l10n.quizSilhouette,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _HintCard extends StatelessWidget {
  const _HintCard({required this.answer, required this.showRegion});

  final PokemonSummary answer;
  final bool showRegion;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final type = answer.types.firstOrNull;
    final region = Region.of(answer.id);
    final typeName = type == null ? '' : l10n.typeName(type);
    final text = showRegion && region != null
        ? l10n.quizHintTypeRegion(typeName, l10n.regionName(region))
        : l10n.quizHintType(typeName);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: PopColors.white.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          if (type != null) ...[TypeIcon(type: type), const SizedBox(width: 12)],
          Expanded(
            child: AnimatedSize(
              duration: const Duration(milliseconds: 200),
              alignment: Alignment.topLeft,
              child: Text(
                text,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, height: 1.35),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.solved,
    required this.name,
    required this.daily,
    required this.onOpen,
    required this.onPractice,
  });

  final bool solved;
  final String name;
  final bool daily;
  final VoidCallback onOpen;
  final VoidCallback onPractice;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(color: PopColors.white, borderRadius: BorderRadius.circular(22)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              solved ? l10n.quizCorrect(name) : l10n.quizFailed(name),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
          ),
          if (daily)
            Text(
              l10n.quizComeBack,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: PopColors.subtle,
              ),
            ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _SmallButton(label: l10n.teamViewDetails, light: true, onTap: onOpen),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SmallButton(label: l10n.quizPracticeAgain, onTap: onPractice),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SmallButton extends StatelessWidget {
  const _SmallButton({required this.label, required this.onTap, this.light = false});

  final String label;
  final VoidCallback onTap;
  final bool light;

  @override
  Widget build(BuildContext context) => Material(
    color: light ? PopColors.surface : PopColors.ink,
    borderRadius: BorderRadius.circular(999),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: light ? PopColors.ink : PopColors.white,
          ),
        ),
      ),
    ),
  );
}

enum _OptionState { open, wrong, right, disabled }

class _OptionButton extends StatelessWidget {
  const _OptionButton({required this.label, required this.state, required this.onTap});

  final String label;
  final _OptionState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (background, foreground, icon) = switch (state) {
      _OptionState.open => (PopColors.white, PopColors.ink, null),
      _OptionState.wrong => (PopColors.badBackground, PopColors.badForeground, Icons.close_rounded),
      _OptionState.right => (
        PopColors.goodBackground,
        PopColors.goodForeground,
        Icons.check_rounded,
      ),
      _OptionState.disabled => (PopColors.white.withValues(alpha: 0.6), PopColors.muted, null),
    };
    return Semantics(
      button: true,
      enabled: state == _OptionState.open,
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: state == _OptionState.open ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18, color: foreground),
                  const SizedBox(width: 4),
                ],
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: foreground,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
