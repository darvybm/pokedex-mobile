import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/presentation/battle_names.dart';
import 'package:pokedex/presentation/formatters.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/battle_providers.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/presentation/providers/team_providers.dart';
import 'package:pokedex/presentation/screens/battle/battle_widgets.dart';
import 'package:pokedex/presentation/screens/battle/set_editor_screen.dart';
import 'package:pokedex/presentation/screens/teams/team_widgets.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/pokeball_loader.dart';
import 'package:pokedex/presentation/widgets/pop.dart';
import 'package:pokedex/presentation/widgets/state_views.dart';

/// Every member of a team with the set it battles with.
class BattleSetsScreen extends ConsumerWidget {
  const BattleSetsScreen({super.key, required this.teamId});

  final int teamId;

  static Future<void> open(BuildContext context, {required int teamId}) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => BattleSetsScreen(teamId: teamId)));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final team = ref.watch(teamsProvider).value?.byId(teamId);
    final members = team == null
        ? null
        : ref.watch(pokemonSummariesProvider(PokemonIds(team.memberIds)));

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            ScreenHeader(title: l10n.battleSets, subtitle: l10n.battleSetsSubtitle),
            const SizedBox(height: 16),
            switch (members) {
              AsyncData(:final value) => Column(
                children: [
                  for (final pokemon in value) ...[
                    _MemberSetCard(teamId: teamId, pokemon: pokemon),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
              AsyncError(:final error) => ErrorView(
                error: error,
                onRetry: () => ref.invalidate(pokemonSummariesProvider),
              ),
              _ => const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: PokeballLoader()),
              ),
            },
          ],
        ),
      ),
    );
  }
}

class _MemberSetCard extends ConsumerWidget {
  const _MemberSetCard({required this.teamId, required this.pokemon});

  final int teamId;
  final PokemonSummary pokemon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final member = ref.watch(memberSetProvider((teamId, pokemon.id))).value;
    final species = ref.watch(battleSpeciesProvider(pokemon.id)).value;
    final options = species == null ? null : ref.watch(setOptionsProvider(species)).value;
    final type = pokemon.types.firstOrNull;
    final set = member?.set;

    return Material(
      color: type?.softColor ?? PopColors.surface,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => SetEditorScreen.open(context, teamId: teamId, pokemon: pokemon),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  PokemonAvatar(id: pokemon.id, types: pokemon.types, size: 48),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          Formatters.displayName(pokemon.name),
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                        ),
                        if (set != null && options != null)
                          Row(
                            children: [
                              ItemSprite(options.itemName(set.item), size: 22),
                              const SizedBox(width: 4),
                              Flexible(
                                child: options.itemName(set.item) == null
                                    ? Text(l10n.setNoItem, style: _detail)
                                    : ItemName(options.itemName(set.item)!, style: _detail),
                              ),
                              const Text(' · ', style: _detail),
                              Flexible(
                                child: Text(l10n.battleNatureName(set.nature), style: _detail),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                  if (member != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: member.edited ? PopColors.ink : PopColors.white,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        member.edited ? l10n.setEdited : l10n.setSuggested,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: member.edited ? PopColors.white : PopColors.ink,
                        ),
                      ),
                    ),
                ],
              ),
              if (set != null && options != null) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final id in set.moves)
                      if (options.move(id) case final move?)
                        Container(
                          padding: const EdgeInsets.fromLTRB(4, 4, 10, 4),
                          decoration: BoxDecoration(
                            color: PopColors.white,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (BattleNames.type(move.type) case final type?)
                                TypeIcon(type: type, size: 20),
                              const SizedBox(width: 5),
                              MoveName(
                                move.name,
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  static const _detail = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: PopColors.body,
  );
}
