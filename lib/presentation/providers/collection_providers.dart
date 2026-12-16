import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/domain/collection.dart';
import 'package:pokedex/domain/game_item.dart';
import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/domain/quiz.dart';
import 'package:pokedex/domain/region.dart';
import 'package:pokedex/domain/shiny_hunt.dart';
import 'package:pokedex/presentation/providers/data_providers.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';

/// Seen and caught marks. Changes show at once and roll back if the write
/// fails.
class CollectionNotifier extends AsyncNotifier<Collection> {
  @override
  Future<Collection> build() => ref.watch(collectionRepositoryProvider).collection();

  Future<void> setStatus(int pokemonId, CollectionStatus status) async {
    final previous = await future;
    final statuses = {...previous.statuses};
    if (status == CollectionStatus.unseen) {
      statuses.remove(pokemonId);
    } else {
      statuses[pokemonId] = status;
    }
    state = AsyncData(Collection(statuses));
    try {
      await ref.read(collectionRepositoryProvider).setStatus(pokemonId, status);
    } catch (_) {
      if (ref.mounted) state = AsyncData(previous);
      rethrow;
    }
  }
}

final collectionProvider = AsyncNotifierProvider<CollectionNotifier, Collection>(
  CollectionNotifier.new,
);

/// Catalog entries of one region, in Pokédex order.
final regionPokemonProvider = FutureProvider.autoDispose.family<List<PokemonSummary>, Region>((
  ref,
  region,
) async {
  await ref.watch(catalogProvider.future);
  return ref.watch(pokemonRepositoryProvider).range(region.firstId, region.lastId);
});

/// Shiny hunts, newest first.
class ShinyHuntsNotifier extends AsyncNotifier<List<ShinyHunt>> {
  @override
  Future<List<ShinyHunt>> build() => ref.watch(collectionRepositoryProvider).hunts();

  Future<ShinyHunt> start(int pokemonId) async {
    final hunt = await ref.read(collectionRepositoryProvider).startHunt(pokemonId);
    final current = await future;
    if (ref.mounted) state = AsyncData([hunt, ...current]);
    return hunt;
  }

  /// Adds [delta] encounters (negative to undo), never going below zero.
  Future<void> addEncounters(ShinyHunt hunt, int delta) async {
    final encounters = (hunt.encounters + delta).clamp(0, 1 << 31);
    await _replace(hunt.copyWith(encounters: encounters), _save);
  }

  /// Marks the hunt as found; the Pokémon also becomes caught.
  Future<void> complete(ShinyHunt hunt) async {
    final found = await ref.read(collectionRepositoryProvider).completeHunt(hunt);
    ref.invalidate(collectionProvider);
    await _replace(found, null);
  }

  Future<void> delete(ShinyHunt hunt) async {
    final current = await future;
    state = AsyncData([
      for (final h in current)
        if (h.id != hunt.id) h,
    ]);
    await ref.read(collectionRepositoryProvider).deleteHunt(hunt.id);
  }

  Future<void> _save(ShinyHunt hunt) => ref.read(collectionRepositoryProvider).saveHunt(hunt);

  Future<void> _replace(ShinyHunt next, Future<void> Function(ShinyHunt)? write) async {
    final current = await future;
    state = AsyncData([for (final h in current) h.id == next.id ? next : h]);
    try {
      await write?.call(next);
    } catch (_) {
      if (ref.mounted) state = AsyncData(current);
      rethrow;
    }
  }
}

final shinyHuntsProvider = AsyncNotifierProvider<ShinyHuntsNotifier, List<ShinyHunt>>(
  ShinyHuntsNotifier.new,
);

/// The calendar day the quiz is about. Read once per app session so a
/// round does not change under the user at midnight.
final quizDayProvider = Provider<int>((ref) => epochDay(DateTime.now()));

/// Today's "who's that Pokémon" question.
final dailyQuizProvider = FutureProvider<QuizRound>((ref) async {
  await ref.watch(catalogProvider.future);
  final pool = await ref.watch(pokemonRepositoryProvider).allSummaries();
  return QuizRound.daily(ref.watch(quizDayProvider), pool);
});

class QuizProgressNotifier extends AsyncNotifier<QuizProgress> {
  @override
  Future<QuizProgress> build() => ref.watch(collectionRepositoryProvider).quizProgress();

  Future<void> guess(int pokemonId, {required int answerId}) async {
    final previous = await future;
    final next = previous.guess(ref.read(quizDayProvider), pokemonId, answerId: answerId);
    if (identical(next, previous)) return;
    state = AsyncData(next);
    await ref.read(collectionRepositoryProvider).saveQuizProgress(next);
  }
}

final quizProgressProvider = AsyncNotifierProvider<QuizProgressNotifier, QuizProgress>(
  QuizProgressNotifier.new,
);

/// Items grouped for the Items screen, keyed by language code.
final itemsProvider = FutureProvider.autoDispose.family<List<GameItem>, String>(
  (ref, languageCode) => ref.watch(pokemonRepositoryProvider).items(languageCode),
);
