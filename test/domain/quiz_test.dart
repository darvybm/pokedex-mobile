import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';

import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/domain/pokemon_type.dart';
import 'package:pokedex/domain/quiz.dart';
import 'package:pokedex/domain/shiny_hunt.dart';

void main() {
  final pool = [
    for (var id = 1; id <= 60; id++)
      PokemonSummary(id: id, name: 'p$id', types: [PokemonType.values[id % 3]]),
  ];

  group('QuizRound', () {
    test('the daily round is the same all day and has four distinct options', () {
      final a = QuizRound.daily(20000, pool);
      final b = QuizRound.daily(20000, pool);
      expect(a.answer, b.answer);
      expect(a.options, b.options);
      expect(a.options, hasLength(QuizRound.optionCount));
      expect(a.options.toSet(), hasLength(QuizRound.optionCount));
      expect(a.options, contains(a.answer));
    });

    test('wrong options share the main type when there are enough', () {
      for (var seed = 0; seed < 20; seed++) {
        final round = QuizRound.random(pool, math.Random(seed));
        final mainType = round.answer.types.first;
        expect(round.options.map((p) => p.types.first), everyElement(mainType));
      }
    });

    test('falls back to any type when few Pokémon share it', () {
      final mixed = [
        const PokemonSummary(id: 1, name: 'a', types: [PokemonType.fire]),
        for (var id = 2; id <= 6; id++)
          PokemonSummary(id: id, name: 'p$id', types: const [PokemonType.water]),
      ];
      final round = QuizRound.random(mixed, math.Random(3));
      expect(round.options.toSet(), hasLength(4));
    });
  });

  group('QuizProgress', () {
    const today = 20000;
    const answer = 25;

    test('solving on consecutive days grows the streak', () {
      var progress = const QuizProgress();
      progress = progress.guess(today - 1, answer, answerId: answer);
      expect(progress.streakOn(today - 1), 1);
      progress = progress.guess(today, answer, answerId: answer);
      expect(progress.streakOn(today), 2);
      expect(progress.solvedOn(today, answer), isTrue);
    });

    test('a missed day breaks the streak and the next win starts at one', () {
      var progress = const QuizProgress().guess(today - 3, answer, answerId: answer);
      expect(progress.streakOn(today), 0);
      progress = progress.guess(today, answer, answerId: answer);
      expect(progress.streakOn(today), 1);
    });

    test('two misses end the round and later guesses are ignored', () {
      var progress = const QuizProgress()
          .guess(today, 1, answerId: answer)
          .guess(today, 2, answerId: answer);
      expect(progress.attemptsLeftOn(today, answer), 0);
      expect(progress.finishedOn(today, answer), isTrue);
      progress = progress.guess(today, answer, answerId: answer);
      expect(progress.solvedOn(today, answer), isFalse);
    });

    test("yesterday's guesses do not count today", () {
      final progress = const QuizProgress().guess(today - 1, 1, answerId: answer);
      expect(progress.guessesOn(today), isEmpty);
      expect(progress.attemptsLeftOn(today, answer), QuizProgress.maxMisses);
    });

    test('round-trips through JSON and survives bad data', () {
      final progress = const QuizProgress().guess(today, answer, answerId: answer);
      expect(QuizProgress.fromJson(progress.toJson()), progress);
      expect(QuizProgress.fromJson('not json'), const QuizProgress());
      expect(QuizProgress.fromJson(null), const QuizProgress());
    });
  });

  test('shiny chance follows 1 - (1 - 1/odds)^n', () {
    ShinyHunt hunt(int encounters) =>
        ShinyHunt(id: 1, pokemonId: 214, encounters: encounters, startedAt: DateTime(2026));
    expect(hunt(0).chanceSoFar(), 0);
    expect(hunt(348).chanceSoFar(), closeTo(0.081, 0.001));
    expect(hunt(4096).chanceSoFar(), closeTo(0.632, 0.001));
    expect(hunt(348).chanceSoFar(odds: ShinyHunt.legacyOdds), closeTo(0.0416, 0.001));
  });
}
