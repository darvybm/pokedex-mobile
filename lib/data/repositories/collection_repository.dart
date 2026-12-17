import 'package:pokedex/data/local/cache_dao.dart';
import 'package:pokedex/data/local/collection_dao.dart';
import 'package:pokedex/domain/collection.dart';
import 'package:pokedex/domain/quiz.dart';
import 'package:pokedex/domain/shiny_hunt.dart';

/// Progress the user records by hand, kept on the device: the collection,
/// shiny hunts and the daily quiz.
class CollectionRepository {
  CollectionRepository(this._dao, this._metadata, {DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  static const _quizKey = 'quiz_progress';

  final CollectionDao _dao;
  final CacheDao _metadata;
  final DateTime Function() _now;

  Future<Collection> collection() async => Collection(await _dao.statuses());

  Future<void> setStatus(int pokemonId, CollectionStatus status) =>
      _dao.setStatus(pokemonId, status, _now());

  Future<List<ShinyHunt>> hunts() => _dao.hunts();

  /// Starts a hunt at zero encounters and returns it.
  Future<ShinyHunt> startHunt(int pokemonId) async {
    final startedAt = _now();
    final id = await _dao.insertHunt(pokemonId, startedAt);
    return ShinyHunt(id: id, pokemonId: pokemonId, encounters: 0, startedAt: startedAt);
  }

  Future<void> saveHunt(ShinyHunt hunt) => _dao.updateHunt(hunt);

  /// Marks the hunt as found now. The Pokémon also counts as caught.
  Future<ShinyHunt> completeHunt(ShinyHunt hunt) async {
    final found = hunt.copyWith(foundAt: _now);
    await _dao.updateHunt(found);
    await setStatus(hunt.pokemonId, CollectionStatus.caught);
    return found;
  }

  Future<void> deleteHunt(int huntId) => _dao.deleteHunt(huntId);

  Future<QuizProgress> quizProgress() async =>
      QuizProgress.fromJson(await _metadata.metadata(_quizKey));

  Future<void> saveQuizProgress(QuizProgress progress) =>
      _metadata.setMetadata(_quizKey, progress.toJson());
}
