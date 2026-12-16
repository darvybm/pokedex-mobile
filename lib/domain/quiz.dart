import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'package:pokedex/domain/pokemon_summary.dart';

/// Days since 1970-01-01 for the calendar date of [date], so the same local
/// day gives the same number anywhere.
int epochDay(DateTime date) =>
    DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/
    Duration.millisecondsPerDay;

/// One "who's that Pokémon" question: a hidden Pokémon and four names.
@immutable
class QuizRound {
  const QuizRound({required this.answer, required this.options});

  /// Today's question, the same for everyone on [day].
  factory QuizRound.daily(int day, List<PokemonSummary> pool) =>
      QuizRound.random(pool, math.Random(day * 7919 + 17));

  /// Picks an answer, then wrong options that share its main type when
  /// possible, so the silhouette alone is not a giveaway.
  factory QuizRound.random(List<PokemonSummary> pool, math.Random random) {
    if (pool.length < optionCount) throw ArgumentError('Pool too small for a quiz');
    final answer = pool[random.nextInt(pool.length)];
    final mainType = answer.types.firstOrNull;

    final others = [
      for (final p in pool)
        if (p.id != answer.id) p,
    ];
    final similar = [
      for (final p in others)
        if (p.types.firstOrNull == mainType) p,
    ]..shuffle(random);
    final picked = <PokemonSummary>[...similar.take(optionCount - 1)];
    while (picked.length < optionCount - 1) {
      final candidate = others[random.nextInt(others.length)];
      if (!picked.contains(candidate)) picked.add(candidate);
    }
    return QuizRound(answer: answer, options: [answer, ...picked]..shuffle(random));
  }

  static const optionCount = 4;

  final PokemonSummary answer;

  /// Includes [answer], in display order.
  final List<PokemonSummary> options;
}

/// The user's daily quiz record: today's guesses and the streak of days
/// solved in a row.
@immutable
class QuizProgress {
  const QuizProgress({this.day = 0, this.guesses = const [], this.streak = 0, this.lastSolvedDay});

  /// Falls back to a fresh record if [raw] is missing or unreadable.
  factory QuizProgress.fromJson(String? raw) {
    if (raw == null) return const QuizProgress();
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return QuizProgress(
        day: json['day'] as int,
        guesses: (json['guesses'] as List<dynamic>).cast<int>(),
        streak: json['streak'] as int,
        lastSolvedDay: json['lastSolvedDay'] as int?,
      );
    } on Object {
      return const QuizProgress();
    }
  }

  /// Wrong answers allowed before the daily round is lost.
  static const maxMisses = 2;

  /// The day [guesses] belong to.
  final int day;

  /// Pokédex numbers picked today, in order.
  final List<int> guesses;

  final int streak;
  final int? lastSolvedDay;

  /// Guesses made on [today]; earlier days do not count.
  List<int> guessesOn(int today) => day == today ? guesses : const [];

  /// The streak as of [today]: kept while yesterday or today was solved.
  int streakOn(int today) => lastSolvedDay != null && today - lastSolvedDay! <= 1 ? streak : 0;

  int missesOn(int today, int answerId) => guessesOn(today).where((id) => id != answerId).length;

  bool solvedOn(int today, int answerId) => guessesOn(today).contains(answerId);

  /// Solved, or out of attempts.
  bool finishedOn(int today, int answerId) =>
      solvedOn(today, answerId) || missesOn(today, answerId) >= maxMisses;

  int attemptsLeftOn(int today, int answerId) => maxMisses - missesOn(today, answerId);

  /// Records a guess. Ignored once the round is finished or repeated.
  QuizProgress guess(int today, int pokemonId, {required int answerId}) {
    final current = guessesOn(today);
    if (finishedOn(today, answerId) || current.contains(pokemonId)) return this;

    final solved = pokemonId == answerId;
    return QuizProgress(
      day: today,
      guesses: [...current, pokemonId],
      streak: solved ? (lastSolvedDay == today - 1 ? streak + 1 : 1) : streak,
      lastSolvedDay: solved ? today : lastSolvedDay,
    );
  }

  String toJson() => jsonEncode({
    'day': day,
    'guesses': guesses,
    'streak': streak,
    'lastSolvedDay': lastSolvedDay,
  });

  @override
  bool operator ==(Object other) =>
      other is QuizProgress &&
      other.day == day &&
      listEquals(other.guesses, guesses) &&
      other.streak == streak &&
      other.lastSolvedDay == lastSolvedDay;

  @override
  int get hashCode => Object.hash(day, Object.hashAll(guesses), streak, lastSolvedDay);
}
