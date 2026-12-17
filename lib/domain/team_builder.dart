import 'dart:math' as math;

import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/domain/pokemon_type.dart';
import 'package:pokedex/domain/species_stats.dart';
import 'package:pokedex/domain/team.dart';
import 'package:pokedex/domain/type_chart.dart';

/// Builds full teams from the Pokédex: at random, around a Pokémon the user
/// picks, or of a single type.
///
/// Every pick tries to cover the team's weak spots without piling up new
/// ones, and avoids repeating a main type. With [stats], legendary and
/// mythical Pokémon are left out and fully grown ones come first; a little
/// randomness keeps each build different.
class TeamBuilder {
  TeamBuilder(List<PokemonSummary> catalog, {Map<int, SpeciesStats>? stats, math.Random? random})
    : _stats = stats,
      _random = random ?? math.Random(),
      _pool = _eligible(catalog, stats);

  final Map<int, SpeciesStats>? _stats;
  final math.Random _random;
  final List<PokemonSummary> _pool;

  /// Base stat total from which a Pokémon counts as fully grown.
  static const strongTotal = 450;

  /// Species (not alternate forms) with types; without legendary or
  /// mythical ones, and only fully grown ones when there are enough.
  static List<PokemonSummary> _eligible(
    List<PokemonSummary> catalog,
    Map<int, SpeciesStats>? stats,
  ) {
    final species = [
      for (final p in catalog)
        if (p.types.isNotEmpty && p.id < 10000 && !(stats?[p.id]?.isSpecial ?? false)) p,
    ];
    if (stats == null) return species;
    final strong = [
      for (final p in species)
        if ((stats[p.id]?.total ?? 0) >= strongTotal) p,
    ];
    return strong.length >= Team.maxSize ? strong : species;
  }

  /// Six varied Pokémon.
  List<PokemonSummary> random() {
    if (_pool.isEmpty) return const [];
    return _complete([_pool[_random.nextInt(_pool.length)]], _pool);
  }

  /// [first] and five more that cover its weak spots.
  List<PokemonSummary> around(PokemonSummary first) => _complete([first], _pool);

  /// Up to six Pokémon that all have [type].
  List<PokemonSummary> ofType(PokemonType type) {
    final themed = [
      for (final p in _pool)
        if (p.types.contains(type)) p,
    ];
    if (themed.isEmpty) return const [];
    return _complete([themed[_random.nextInt(themed.length)]], themed, theme: type);
  }

  List<PokemonSummary> _complete(
    List<PokemonSummary> start,
    List<PokemonSummary> pool, {
    PokemonType? theme,
  }) {
    final team = [...start];
    while (team.length < Team.maxSize) {
      final inTeam = {for (final m in team) m.id};
      PokemonSummary? best;
      var bestScore = double.negativeInfinity;
      for (final candidate in pool) {
        if (inTeam.contains(candidate.id)) continue;
        final score = _score(team, candidate, theme) + _random.nextDouble() * 2.5;
        if (score > bestScore) {
          bestScore = score;
          best = candidate;
        }
      }
      if (best == null) break;
      team.add(best);
    }
    return team;
  }

  double _score(List<PokemonSummary> team, PokemonSummary candidate, PokemonType? theme) {
    var score = 0.0;
    for (final attack in PokemonType.values) {
      final before = _balance(team, attack);
      final against = TypeChart.against(attack, candidate.types);
      // Covers a weak spot the team has.
      if (before > 0 && against < 1) score += 2;
      // Adds to a weak spot: worse the more members already share it.
      if (against > 1) score -= before > 0 ? 3 : 0.5;
    }
    // Variety: a main type the team already has (for a themed team, the
    // same pair of types).
    final repeats = theme == null
        ? team.any((m) => m.types.first == candidate.types.first)
        : team.any((m) => _sameTypes(m.types, candidate.types));
    if (repeats) score -= 4;
    if (_stats?[candidate.id]?.total case final total?) score += (total - strongTotal) / 60;
    return score;
  }

  /// Members weak to [attack] minus members that resist it.
  static int _balance(List<PokemonSummary> team, PokemonType attack) {
    var balance = 0;
    for (final m in team) {
      final against = TypeChart.against(attack, m.types);
      if (against > 1) balance++;
      if (against < 1) balance--;
    }
    return balance;
  }

  static bool _sameTypes(List<PokemonType> a, List<PokemonType> b) =>
      a.length == b.length && a.toSet().containsAll(b);
}
