import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/data/battle/showdown_engine.dart';
import 'package:pokedex/data/repositories/battle_sets_repository.dart';
import 'package:pokedex/domain/battle/battle_engine.dart';
import 'package:pokedex/domain/battle/battle_seed.dart';
import 'package:pokedex/domain/battle/battle_set.dart';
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

/// A saved team as the engine receives it.
final battleTeamProvider = FutureProvider.autoDispose.family<BattleTeam, int>((ref, teamId) async {
  final team = (await ref.watch(teamsProvider.future)).byId(teamId);
  if (team == null) throw const BattleEngineException('Team not found');
  final sets = [
    for (final id in team.memberIds) (await ref.watch(memberSetProvider((teamId, id)).future)).set,
  ];
  return BattleTeam(name: team.name, sets: sets);
});

/// A battle between two saved teams. [round] gives a different battle with
/// the same teams ("another battle").
typedef BattleKey = ({int p1TeamId, int p2TeamId, int round});

final battleProvider = FutureProvider.autoDispose.family<BattleRecord, BattleKey>((ref, key) async {
  final p1 = await ref.watch(battleTeamProvider(key.p1TeamId).future);
  final p2 = await ref.watch(battleTeamProvider(key.p2TeamId).future);
  return ref
      .watch(battleEngineProvider)
      .simulate(
        p1: p1,
        p2: p2,
        seed: BattleSeed.of(p1, p2, round: key.round),
      );
});
