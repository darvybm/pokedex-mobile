import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/domain/team.dart';
import 'package:pokedex/presentation/formatters.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/presentation/providers/team_providers.dart';
import 'package:pokedex/presentation/screens/teams/team_widgets.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';

/// Bottom sheet to choose which team a Pokémon joins, shown when there is
/// more than one team. Returns the chosen team, or null if dismissed.
class TeamPickerSheet extends ConsumerWidget {
  const TeamPickerSheet({super.key, required this.pokemon});

  final PokemonSummary pokemon;

  static Future<Team?> show(BuildContext context, PokemonSummary pokemon) =>
      showModalBottomSheet<Team>(
        context: context,
        isScrollControlled: true,
        builder: (_) => TeamPickerSheet(pokemon: pokemon),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(teamsProvider).value;
    final teams = state?.teams ?? const <Team>[];
    final activeId = state?.active?.id;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 16),
          children: [
            Row(
              children: [
                PokemonAvatar(id: pokemon.id, types: pokemon.types, size: 52),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.teamPickTitle(Formatters.displayName(pokemon.name)),
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, height: 1.2),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            for (final team in teams) ...[
              _TeamOption(
                team: team,
                inUse: team.id == activeId,
                alreadyIn: team.contains(pokemon.id),
                onTap: () => Navigator.of(context).pop(team),
              ),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}

class _TeamOption extends ConsumerWidget {
  const _TeamOption({
    required this.team,
    required this.inUse,
    required this.alreadyIn,
    required this.onTap,
  });

  final Team team;
  final bool inUse;
  final bool alreadyIn;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final summaries =
        ref.watch(pokemonSummariesProvider(PokemonIds(team.memberIds))).value ??
        const <PokemonSummary>[];
    final unavailable = alreadyIn || team.isFull;
    final badge = alreadyIn
        ? l10n.teamAlreadyInShort
        : team.isFull
        ? l10n.teamFullShort
        : inUse
        ? l10n.teamInUse
        : null;

    return Opacity(
      opacity: unavailable ? 0.55 : 1,
      child: Material(
        color: team.color.softColor,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: unavailable ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        team.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                      ),
                    ),
                    if (badge != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: unavailable ? PopColors.white : PopColors.ink,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          badge,
                          style: TextStyle(
                            color: unavailable ? PopColors.ink : PopColors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (final s in summaries) ...[
                      PokemonAvatar(id: s.id, types: s.types, size: 36),
                      const SizedBox(width: 6),
                    ],
                    for (var i = summaries.length; i < Team.maxSize; i++) ...[
                      const DashedSlot.circle(size: 36),
                      const SizedBox(width: 6),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
