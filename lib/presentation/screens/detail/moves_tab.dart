import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/domain/pokemon.dart';
import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/presentation/formatters.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/move_details_sheet.dart';
import 'package:pokedex/presentation/widgets/pop.dart';
import 'package:pokedex/presentation/widgets/state_views.dart';

/// Moves grouped by how they are learned. Each row loads its own details,
/// so only the visible moves are fetched.
class MovesTab extends ConsumerStatefulWidget {
  const MovesTab({super.key, required this.summary});

  final PokemonSummary summary;

  @override
  ConsumerState<MovesTab> createState() => _MovesTabState();
}

class _MovesTabState extends ConsumerState<MovesTab> {
  MoveLearnMethod? _method;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final provider = pokemonProvider(widget.summary.id);

    return ref
        .watch(provider)
        .when(
          loading: () => const LoadingView(),
          error: (error, _) => ErrorView(error: error, onRetry: () => ref.invalidate(provider)),
          data: (pokemon) {
            if (pokemon.moves.isEmpty) return MessageView(message: l10n.noMoves);

            final counts = <MoveLearnMethod, int>{};
            for (final move in pokemon.moves) {
              counts[move.method] = (counts[move.method] ?? 0) + 1;
            }
            final method = _method ?? counts.keys.first;
            final moves = pokemon.moves.where((m) => m.method == method).toList();

            return Column(
              children: [
                SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      for (final MapEntry(key: entry, value: count) in counts.entries) ...[
                        PopChip(
                          label: '${l10n.learnMethodName(entry)} · $count',
                          selected: entry == method,
                          height: 36,
                          fontSize: 12,
                          onTap: () => setState(() => _method = entry),
                        ),
                        const SizedBox(width: 6),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                    itemCount: moves.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) => MoveRow(
                      entry: moves[index],
                      onTap: () => MoveDetailsSheet.show(
                        context,
                        entry: moves[index],
                        pokemonName: Formatters.displayName(widget.summary.name),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
  }
}

/// One move: how it is learned, name, type and class, and its numbers.
class MoveRow extends ConsumerWidget {
  const MoveRow({super.key, required this.entry, required this.onTap});

  final PokemonMoveEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final details = ref.watch(moveProvider((entry.name, context.languageCode))).value;
    final name = details?.localizedName ?? Formatters.displayName(entry.name);
    final type = details?.type;
    String orDash(int? value) => value?.toString() ?? '—';

    return Material(
      color: PopColors.surface,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
          child: Row(
            children: [
              _LearnBox(entry: entry),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        if (type != null) ...[
                          TypeIcon(type: type, size: 18),
                          const SizedBox(width: 6),
                        ],
                        Flexible(
                          child: Text(
                            [
                              if (type != null) l10n.typeName(type),
                              if (details != null) ?l10n.damageClass(details.damageClass),
                            ].join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: PopColors.muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (details != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      orDash(details.power),
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      '${details.accuracy == null ? '—' : '${details.accuracy}%'} · '
                      '${l10n.ppValue(orDash(details.pp))}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: PopColors.muted,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LearnBox extends StatelessWidget {
  const _LearnBox({required this.entry});

  final PokemonMoveEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final Widget content = switch (entry.method) {
      MoveLearnMethod.levelUp => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            l10n.levelShort,
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: PopColors.muted,
              height: 1,
            ),
          ),
          Text(
            '${entry.level}',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, height: 1.1),
          ),
        ],
      ),
      MoveLearnMethod.machine => const Icon(Icons.album_rounded, size: 20),
      MoveLearnMethod.egg => const Icon(Icons.egg_rounded, size: 20),
      MoveLearnMethod.tutor => const Icon(Icons.school_rounded, size: 20),
      MoveLearnMethod.other => const Icon(Icons.auto_awesome_rounded, size: 20),
    };
    return Semantics(
      label: l10n.learnMethod(entry),
      excludeSemantics: true,
      child: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: PopColors.white, borderRadius: BorderRadius.circular(14)),
        child: content,
      ),
    );
  }
}
