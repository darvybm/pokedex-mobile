import 'package:pokedex/domain/pokemon.dart';
import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/domain/pokemon_type.dart';
import 'package:pokedex/domain/species_stats.dart';
import 'package:pokedex/domain/type_chart.dart';

/// How one attacking type fares against every member of a team.
class TypeExposure {
  TypeExposure(this.type, this.multipliers)
    : weakCount = multipliers.where((m) => m > 1).length,
      resistCount = multipliers.where((m) => m < 1).length,
      highest = multipliers.fold(0, (max, m) => m > max ? m : max);

  final PokemonType type;

  /// One damage multiplier per member, in team order.
  final List<double> multipliers;

  /// Members that take more than normal damage.
  final int weakCount;

  /// Members that take less than normal damage, immunities included.
  final int resistCount;
  final double highest;

  /// More members weak to it than resist it: a gap the team should cover.
  bool get isThreat => weakCount > resistCount;
}

/// A member that takes ×4 from one type, and who in the team resists it.
typedef CriticalWeakness = ({Pokemon member, PokemonType type, List<Pokemon> resisters});

/// A type that would help in a free slot, with the threats it resists.
typedef TypeSuggestion = ({PokemonType type, List<PokemonType> resists});

/// A Pokémon worth adding, with the team's threats it resists.
typedef Recommendation = ({PokemonSummary pokemon, List<PokemonType> resists, int? total});

/// Everything the team screen shows, computed from the members' types and
/// base stats. Abilities, items and moves are not taken into account.
class TeamAnalysis {
  TeamAnalysis(this.members, {this.freeSlots = 0})
    : exposures = [
        for (final type in PokemonType.values)
          TypeExposure(type, [for (final m in members) TypeChart.against(type, m.types)]),
      ];

  final List<Pokemon> members;
  final int freeSlots;

  /// One entry per attacking type, in [PokemonType] order.
  final List<TypeExposure> exposures;

  bool get isEmpty => members.isEmpty;

  /// Types at least one member is weak to, most dangerous first.
  List<TypeExposure> get dangers {
    final list = exposures.where((e) => e.weakCount > 0).toList()
      ..sort((a, b) {
        final byWeak = b.weakCount.compareTo(a.weakCount);
        if (byWeak != 0) return byWeak;
        final byResist = a.resistCount.compareTo(b.resistCount);
        if (byResist != 0) return byResist;
        final byHighest = b.highest.compareTo(a.highest);
        return byHighest != 0 ? byHighest : a.type.index.compareTo(b.type.index);
      });
    return list;
  }

  /// Types no member is weak to.
  List<PokemonType> get safeTypes => [
    for (final e in exposures)
      if (e.weakCount == 0) e.type,
  ];

  /// Types that more members are weak to than resist, in danger order.
  List<PokemonType> get threats => [
    for (final e in dangers)
      if (e.isThreat) e.type,
  ];

  List<CriticalWeakness> get criticalWeaknesses => [
    for (final e in exposures)
      for (final (i, multiplier) in e.multipliers.indexed)
        if (multiplier >= 4)
          (
            member: members[i],
            type: e.type,
            resisters: [
              for (final (j, other) in e.multipliers.indexed)
                if (other < 1) members[j],
            ],
          ),
  ];

  /// Distinct types across the team, in order of appearance.
  List<PokemonType> get types => {for (final m in members) ...m.types}.toList();

  /// Defending types that at least one member hits super effectively with
  /// a move of its own type.
  Set<PokemonType> get coverage => {
    for (final defense in PokemonType.values)
      if (types.any((attack) => TypeChart.multiplier(attack, defense) > 1)) defense,
  };

  /// Defending types no member hits super effectively, in type order.
  List<PokemonType> get uncovered => [
    for (final defense in PokemonType.values)
      if (!coverage.contains(defense)) defense,
  ];

  /// The member's own type that hits [defense] super effectively, if any.
  static PokemonType? hittingType(Pokemon member, PokemonType defense) =>
      member.types.where((attack) => TypeChart.multiplier(attack, defense) > 1).firstOrNull;

  /// The attacking type that would hit the most uncovered types, with those
  /// types; null when everything is covered.
  ({PokemonType type, List<PokemonType> covers})? get coverageSuggestion {
    final gaps = uncovered;
    if (gaps.isEmpty) return null;
    ({PokemonType type, List<PokemonType> covers})? best;
    for (final attack in PokemonType.values) {
      final covers = [
        for (final gap in gaps)
          if (TypeChart.multiplier(attack, gap) > 1) gap,
      ];
      if (covers.length > (best?.covers.length ?? 0)) best = (type: attack, covers: covers);
    }
    return best;
  }

  int get averageTotal =>
      isEmpty ? 0 : (members.fold(0, (sum, m) => sum + m.baseStatTotal) / members.length).round();

  int averageStat(StatKind kind) =>
      isEmpty ? 0 : (members.fold(0, (sum, m) => sum + m.baseStat(kind)) / members.length).round();

  /// The member with the highest value of [kind]; the first one on a tie.
  Pokemon? leader(StatKind kind) => isEmpty
      ? null
      : members.reduce((best, m) => m.baseStat(kind) > best.baseStat(kind) ? m : best);

  /// Members whose Attack is at least their Special Attack.
  List<Pokemon> get physicalAttackers => [
    for (final m in members)
      if (_isPhysical(m)) m,
  ];

  List<Pokemon> get specialAttackers => [
    for (final m in members)
      if (!_isPhysical(m)) m,
  ];

  static bool _isPhysical(Pokemon m) =>
      m.baseStat(StatKind.attack) >= m.baseStat(StatKind.specialAttack);

  /// Fastest first.
  List<Pokemon> get speedOrder =>
      [...members]
        ..sort((a, b) => b.baseStat(StatKind.speed).compareTo(a.baseStat(StatKind.speed)));

  /// Up to [freeSlots] single types (three at most) that together resist as
  /// many [threats] as possible, picked greedily. On a tie, a type that is
  /// itself weak to fewer threats wins, then one the team does not have yet.
  List<TypeSuggestion> get suggestions {
    final targets = threats;
    final pending = targets.toSet();
    final slots = freeSlots.clamp(0, 3);
    final owned = types.toSet();
    final picked = <TypeSuggestion>[];

    while (picked.length < slots && pending.isNotEmpty) {
      ({PokemonType type, int gain, int weakTo, bool owned})? best;
      for (final type in PokemonType.values) {
        if (picked.any((s) => s.type == type)) continue;
        final candidate = (
          type: type,
          gain: pending.where((t) => TypeChart.multiplier(t, type) < 1).length,
          weakTo: targets.where((t) => TypeChart.multiplier(t, type) > 1).length,
          owned: owned.contains(type),
        );
        if (candidate.gain == 0) continue;
        if (best == null || _betterSuggestion(candidate, best)) best = candidate;
      }
      if (best == null) break;
      final resists = [
        for (final t in targets)
          if (TypeChart.multiplier(t, best.type) < 1) t,
      ];
      picked.add((type: best.type, resists: resists));
      pending.removeAll(resists);
    }
    return picked;
  }

  static bool _betterSuggestion(
    ({PokemonType type, int gain, int weakTo, bool owned}) a,
    ({PokemonType type, int gain, int weakTo, bool owned}) b,
  ) {
    if (a.gain != b.gain) return a.gain > b.gain;
    if (a.weakTo != b.weakTo) return a.weakTo < b.weakTo;
    return !a.owned && b.owned;
  }

  /// Threats that the [suggestions] resist between them.
  int get threatsCoveredBySuggestions => {for (final s in suggestions) ...s.resists}.length;

  /// Pokémon from [catalog] that resist the most [threats] without adding
  /// new weak spots. With [stats], legendary and mythical Pokémon are left
  /// out and stronger ones come first; without it, Pokédex order breaks ties.
  List<Recommendation> recommend(
    List<PokemonSummary> catalog, {
    Map<int, SpeciesStats>? stats,
    int limit = 8,
  }) {
    final targets = threats;
    if (targets.isEmpty) return const [];
    final inTeam = {for (final m in members) m.id};

    final scored = <({Recommendation rec, int score})>[];
    for (final candidate in catalog) {
      if (inTeam.contains(candidate.id) || candidate.types.isEmpty) continue;
      final info = stats?[candidate.id];
      if (info != null && info.isSpecial) continue;

      final resists = [
        for (final t in targets)
          if (TypeChart.against(t, candidate.types) < 1) t,
      ];
      if (resists.isEmpty) continue;
      final weakTo = targets.where((t) => TypeChart.against(t, candidate.types) > 1).length;
      scored.add((
        rec: (pokemon: candidate, resists: resists, total: info?.total),
        score: resists.length * 2 - weakTo * 3,
      ));
    }

    scored.sort((a, b) {
      final byScore = b.score.compareTo(a.score);
      if (byScore != 0) return byScore;
      final byTotal = (b.rec.total ?? 0).compareTo(a.rec.total ?? 0);
      return byTotal != 0 ? byTotal : a.rec.pokemon.id.compareTo(b.rec.pokemon.id);
    });

    // Prefer fully grown Pokémon when stats are known; fall back to the rest.
    const strongTotal = 450;
    final strong = scored.where((s) => (s.rec.total ?? strongTotal) >= strongTotal);
    final rest = scored.where((s) => (s.rec.total ?? strongTotal) < strongTotal);
    return [...strong, ...rest].take(limit).map((s) => s.rec).toList();
  }
}
