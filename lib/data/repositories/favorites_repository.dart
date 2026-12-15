import 'package:pokedex/data/local/favorites_dao.dart';

/// Persists the user's favorite Pokémon locally.
class FavoritesRepository {
  FavoritesRepository(this._dao, {DateTime Function()? clock}) : _now = clock ?? DateTime.now;

  final FavoritesDao _dao;
  final DateTime Function() _now;

  Future<Set<int>> ids() => _dao.ids();

  Future<void> add(int pokemonId) => _dao.add(pokemonId, _now());

  Future<void> remove(int pokemonId) => _dao.remove(pokemonId);
}
