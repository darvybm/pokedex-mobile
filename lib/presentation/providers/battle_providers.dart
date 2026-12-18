import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex/data/battle/showdown_engine.dart';
import 'package:pokedex/data/repositories/battle_history_repository.dart';
import 'package:pokedex/data/repositories/battle_sets_repository.dart';
import 'package:pokedex/data/repositories/rivals_repository.dart';
import 'package:pokedex/domain/battle/battle_engine.dart';
import 'package:pokedex/domain/battle/battle_set.dart';
import 'package:pokedex/domain/battle/shared_team.dart';
import 'package:pokedex/presentation/providers/data_providers.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/presentation/providers/team_providers.dart';

final battleEngineProvider = Provider<BattleEngine>((ref) {
  final engine = ShowdownEngine();
  ref.onDispose(engine.dispose);
  return engine;
});

final battleSetsRepositoryProvider = Provider<BattleSetsRepository>(
  (ref) => BattleSetsRepository(ref.watch(appDatabaseProvider).db),
);

/// The engine's species id for a Pokédex entry or form.
final battleSpeciesProvider = FutureProvider.autoDispose.family<String, int>((
  ref,
  pokemonId,
) async {
  final pokemon = await ref.watch(pokemonProvider(pokemonId).future);
  final ids = await ref.watch(battleEngineProvider).resolveSpecies([pokemon.name]);
  return ids.first ?? (throw BattleEngineException('No battle data for ${pokemon.name}'));
});

final suggestedSetProvider = FutureProvider.autoDispose.family<BattleSet, String>(
  (ref, speciesId) => ref.watch(battleEngineProvider).suggestSet(speciesId),
);

final setOptionsProvider = FutureProvider.autoDispose.family<SetOptions, String>(
  (ref, speciesId) => ref.watch(battleEngineProvider).setOptions(speciesId),
);

/// A team member: (team id, Pokémon id).
typedef MemberKey = (int teamId, int pokemonId);

/// The set a member battles with: the one the user saved, or the suggestion.
final memberSetProvider = FutureProvider.autoDispose
    .family<({BattleSet set, bool edited}), MemberKey>((ref, key) async {
      final saved = await ref.watch(battleSetsRepositoryProvider).get(key.$1, key.$2);
      if (saved != null) return (set: saved, edited: true);
      final species = await ref.watch(battleSpeciesProvider(key.$2).future);
      return (set: await ref.watch(suggestedSetProvider(species).future), edited: false);
    });

/// A saved team ready to battle or to share by QR.
final sharedTeamProvider = FutureProvider.autoDispose.family<SharedTeam, int>((ref, teamId) async {
  final team = (await ref.watch(teamsProvider.future)).byId(teamId);
  if (team == null || team.memberIds.isEmpty) throw const BattleEngineException('Team not found');
  return SharedTeam(
    name: team.name,
    members: [
      for (final id in team.memberIds)
        SharedMember(
          pokemonId: id,
          set: (await ref.watch(memberSetProvider((teamId, id)).future)).set,
        ),
    ],
  );
});

/// A simulated battle. The same match gives the same battle on any phone.
final battleProvider = FutureProvider.autoDispose.family<BattleRecord, BattleMatch>(
  (ref, match) => ref
      .watch(battleEngineProvider)
      .simulate(p1: match.p1.battleTeam, p2: match.p2.battleTeam, seed: match.seed),
);

final rivalsRepositoryProvider = Provider<RivalsRepository>(
  (ref) => RivalsRepository(ref.watch(appDatabaseProvider).db),
);

final battleHistoryRepositoryProvider = Provider<BattleHistoryRepository>(
  (ref) => BattleHistoryRepository(ref.watch(appDatabaseProvider).db),
);

/// The newest battles played.
final battleHistoryProvider = FutureProvider.autoDispose<List<BattleHistoryEntry>>(
  (ref) => ref.watch(battleHistoryRepositoryProvider).recent(),
);

/// Wins, losses and draws over every battle played.
final battleTallyProvider = FutureProvider.autoDispose<BattleTally>(
  (ref) => ref.watch(battleHistoryRepositoryProvider).tally(),
);

/// Teams scanned from other phones, most recent first.
final rivalsProvider = FutureProvider.autoDispose<List<Rival>>(
  (ref) => ref.watch(rivalsRepositoryProvider).all(),
);

/// The codes of the user's own teams, to tell them apart from rivals.
final ownTeamCodesProvider = FutureProvider.autoDispose<Set<String>>((ref) async {
  final teams = (await ref.watch(teamsProvider.future)).teams;
  return {
    for (final team in teams)
      if (team.memberIds.isNotEmpty) (await ref.watch(sharedTeamProvider(team.id).future)).encode(),
  };
});
