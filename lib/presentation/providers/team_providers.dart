import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/core/failures.dart';
import 'package:pokedex/domain/species_stats.dart';
import 'package:pokedex/domain/team.dart';
import 'package:pokedex/domain/team_analysis.dart';
import 'package:pokedex/presentation/providers/data_providers.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';

@immutable
class TeamsState {
  const TeamsState({required this.teams, required this.activeId});

  final List<Team> teams;
  final int? activeId;

  /// The team in use: the saved choice, or the first team if that is gone.
  Team? get active => teams.where((t) => t.id == activeId).firstOrNull ?? teams.firstOrNull;

  Team? byId(int id) => teams.where((t) => t.id == id).firstOrNull;
}

/// What happened when adding one Pokémon to the active team.
enum AddToTeamResult { added, alreadyIn, full }

/// The user's teams. Every change is written first, then the state reloads
/// from the database so it never drifts from what is stored.
class TeamsNotifier extends AsyncNotifier<TeamsState> {
  @override
  Future<TeamsState> build() => _load();

  Future<TeamsState> _load() async {
    final repository = ref.read(teamsRepositoryProvider);
    return TeamsState(teams: await repository.teams(), activeId: await repository.activeTeamId());
  }

  Future<T> _write<T>(Future<T> Function() change) async {
    final result = await change();
    final next = await _load();
    if (ref.mounted) state = AsyncData(next);
    return result;
  }

  Future<int> create({
    required String name,
    required TeamColor color,
    List<int> memberIds = const [],
    bool activate = true,
  }) => _write(
    () => ref
        .read(teamsRepositoryProvider)
        .create(name: name, color: color, memberIds: memberIds, activate: activate),
  );

  Future<void> edit(int teamId, {required String name, required TeamColor color}) =>
      _write(() => ref.read(teamsRepositoryProvider).update(teamId, name: name, color: color));

  /// Copies [team] under [name] without changing the team in use.
  Future<int> duplicate(Team team, {required String name}) => _write(
    () => ref
        .read(teamsRepositoryProvider)
        .create(name: name, color: team.color, memberIds: team.memberIds, activate: false),
  );

  /// Deletes [teamId]. If it was in use, the oldest remaining team takes over.
  Future<void> delete(int teamId) => _write(() async {
    final repository = ref.read(teamsRepositoryProvider);
    final wasActive = (await future).active?.id == teamId;
    await repository.delete(teamId);
    if (wasActive) {
      final remaining = await repository.teams();
      if (remaining.isNotEmpty) await repository.setActive(remaining.first.id);
    }
  });

  Future<void> setActive(int teamId) =>
      _write(() => ref.read(teamsRepositoryProvider).setActive(teamId));

  Future<void> setMembers(int teamId, List<int> memberIds) =>
      _write(() => ref.read(teamsRepositoryProvider).setMembers(teamId, memberIds));

  Future<void> removeMember(Team team, int pokemonId) =>
      setMembers(team.id, [...team.memberIds]..remove(pokemonId));

  /// Adds [pokemonId] to [teamId], or to the team in use when it is null.
  /// With no teams at all, creates a first one named [newTeamName].
  Future<(AddToTeamResult, Team)> addTo(
    int pokemonId, {
    int? teamId,
    required String newTeamName,
  }) async {
    final state = await future;
    var team = teamId == null ? state.active : state.byId(teamId);
    if (team == null) {
      final id = await create(name: newTeamName, color: TeamColor.green);
      team = (await future).byId(id)!;
    }
    if (team.contains(pokemonId)) return (AddToTeamResult.alreadyIn, team);
    if (team.isFull) return (AddToTeamResult.full, team);
    await setMembers(team.id, [...team.memberIds, pokemonId]);
    return (AddToTeamResult.added, (await future).byId(team.id)!);
  }
}

final teamsProvider = AsyncNotifierProvider<TeamsNotifier, TeamsState>(TeamsNotifier.new);

/// Analysis of a set of members, keyed by their ids in slot order.
final teamAnalysisProvider = FutureProvider.autoDispose.family<TeamAnalysis, PokemonIds>((
  ref,
  key,
) async {
  final members = await Future.wait([
    for (final id in key.ids) ref.watch(pokemonProvider(id).future),
  ]);
  return TeamAnalysis(members, freeSlots: Team.maxSize - members.length);
});

/// Base stats for every species, from one GraphQL request. Kept for the
/// session once loaded.
final speciesStatsProvider = FutureProvider<Map<int, SpeciesStats>>(
  (ref) => ref.watch(pokemonRepositoryProvider).speciesStats(),
);

/// Pokémon that cover the weak spots of a team with these members. Ranked by
/// base stats when they can be loaded, by Pokédex number otherwise.
final teamRecommendationsProvider = FutureProvider.autoDispose
    .family<List<Recommendation>, PokemonIds>((ref, key) async {
      final analysis = await ref.watch(teamAnalysisProvider(key).future);
      if (analysis.threats.isEmpty) return const [];
      await ref.watch(catalogProvider.future);
      final catalog = await ref.watch(pokemonRepositoryProvider).allSummaries();

      Map<int, SpeciesStats>? stats;
      try {
        stats = await ref.watch(speciesStatsProvider.future);
      } on AppFailure {
        stats = null;
      }
      return analysis.recommend(catalog, stats: stats);
    });
