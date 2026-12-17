import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/domain/team.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/presentation/providers/team_providers.dart';
import 'package:pokedex/presentation/screens/teams/team_create_sheet.dart';
import 'package:pokedex/presentation/screens/teams/team_editor_sheet.dart';
import 'package:pokedex/presentation/screens/teams/team_transfer_sheets.dart';
import 'package:pokedex/presentation/screens/teams/team_widgets.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/pop.dart';
import 'package:pokedex/presentation/widgets/state_views.dart';

/// Every saved team. Tapping one puts it in use and goes back.
class TeamsListScreen extends ConsumerWidget {
  const TeamsListScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const TeamsListScreen()));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final teams = ref.watch(teamsProvider);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ScreenHeader(
                title: l10n.teamsTitle,
                subtitle: l10n.teamsSaved(teams.value?.teams.length ?? 0),
                trailing: (teams.value?.teams.isNotEmpty ?? false)
                    ? RoundButton(
                        icon: Icons.ios_share_rounded,
                        tooltip: l10n.teamExportAll,
                        onPressed: () => TeamExportSheet.show(context, ref, teams.value!.teams),
                      )
                    : null,
              ),
              const SizedBox(height: 14),
              Expanded(
                child: teams.when(
                  loading: () => const LoadingView(),
                  error: (error, _) =>
                      ErrorView(error: error, onRetry: () => ref.invalidate(teamsProvider)),
                  data: (state) => state.teams.isEmpty
                      ? MessageView(message: l10n.teamsEmpty)
                      : ListView.separated(
                          itemCount: state.teams.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 14),
                          itemBuilder: (context, index) {
                            final team = state.teams[index];
                            return _TeamCard(
                              team: team,
                              inUse: team.id == state.active?.id,
                              onTap: () async {
                                await ref.read(teamsProvider.notifier).setActive(team.id);
                                if (context.mounted) Navigator.of(context).pop();
                              },
                            );
                          },
                        ),
                ),
              ),
              const SizedBox(height: 14),
              PopButton(
                label: l10n.teamNew,
                icon: Icons.add_rounded,
                onPressed: () => TeamCreateSheet.show(context, ref),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TeamCard extends ConsumerWidget {
  const _TeamCard({required this.team, required this.inUse, required this.onTap});

  final Team team;
  final bool inUse;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final ids = PokemonIds(team.memberIds);
    final summaries = ref.watch(pokemonSummariesProvider(ids)).value ?? const <PokemonSummary>[];
    final analysis = team.memberIds.isEmpty ? null : ref.watch(teamAnalysisProvider(ids)).value;
    final topDanger = analysis?.dangers.firstOrNull;

    return Material(
      color: team.color.softColor,
      borderRadius: BorderRadius.circular(28),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      button: true,
                      selected: inUse,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            team.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                          ),
                          Text(
                            l10n.teamMembersCount(team.memberIds.length),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: PopColors.subtle,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (inUse) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: PopColors.ink,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        l10n.teamInUse,
                        style: const TextStyle(
                          color: PopColors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  RoundButton(
                    icon: Icons.edit_outlined,
                    tooltip: l10n.teamEditNamed(team.name),
                    background: PopColors.white,
                    onPressed: () => TeamEditorSheet.edit(context, team),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final s in summaries) PokemonAvatar(id: s.id, types: s.types),
                  for (var i = summaries.length; i < Team.maxSize; i++)
                    const DashedSlot.circle(size: 46),
                ],
              ),
              if (analysis != null) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    InfoPill(text: l10n.teamAverage(analysis.averageTotal)),
                    if (topDanger != null)
                      InfoPill(
                        leading: TypeIcon(type: topDanger.type),
                        text: l10n.teamWeakSummary(
                          l10n.typeName(topDanger.type),
                          topDanger.weakCount,
                          analysis.members.length,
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
}
