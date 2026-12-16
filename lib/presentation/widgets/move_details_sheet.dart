import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/domain/pokemon.dart';
import 'package:pokedex/domain/species.dart';
import 'package:pokedex/presentation/formatters.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/presentation/screens/move_screen.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/pop.dart';
import 'package:pokedex/presentation/widgets/state_views.dart';

/// Bottom sheet with a move's type, class, numbers and description, and a
/// link to its full page.
class MoveDetailsSheet extends ConsumerWidget {
  const MoveDetailsSheet({super.key, required this.entry, required this.pokemonName});

  final PokemonMoveEntry entry;
  final String pokemonName;

  static Future<void> show(
    BuildContext context, {
    required PokemonMoveEntry entry,
    required String pokemonName,
  }) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => MoveDetailsSheet(entry: entry, pokemonName: pokemonName),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = moveProvider((entry.name, context.languageCode));
    return SafeArea(
      child: ref
          .watch(provider)
          .when(
            loading: () => const SizedBox(height: 280, child: LoadingView()),
            error: (error, _) => SizedBox(
              height: 280,
              child: ErrorView(error: error, onRetry: () => ref.invalidate(provider)),
            ),
            data: (move) => _Content(move: move, entry: entry, pokemonName: pokemonName),
          ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.move, required this.entry, required this.pokemonName});

  final MoveDetails move;
  final PokemonMoveEntry entry;
  final String pokemonName;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final type = move.type;
    final name = move.localizedName ?? Formatters.displayName(move.name);
    String orDash(int? value) => value?.toString() ?? '—';

    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 0, 22, 22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (type != null) ...[TypeIcon(type: type, size: 48), const SizedBox(width: 12)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                    Text(
                      [
                        if (type != null) l10n.typeName(type),
                        ?l10n.damageClass(move.damageClass),
                        l10n.learnMethod(entry),
                      ].join(' · '),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: PopColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ValueTile(
                  label: l10n.movePower,
                  value: orDash(move.power),
                  color: type?.softColor ?? PopColors.surface,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ValueTile(label: l10n.moveAccuracy, value: orDash(move.accuracy)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ValueTile(label: l10n.movePp, value: orDash(move.pp)),
              ),
            ],
          ),
          if (move.description case final description?) ...[
            const SizedBox(height: 14),
            Text(
              description,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                height: 1.5,
                color: PopColors.body,
              ),
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: PopButton(
              label: l10n.moveOpenFull,
              onPressed: () {
                Navigator.of(context)
                  ..pop()
                  ..push(
                    MoveScreen.route(
                      moveName: move.name,
                      learnedBy: l10n.moveLearnedBy(l10n.learnMethod(entry), pokemonName),
                    ),
                  );
              },
            ),
          ),
        ],
      ),
    );
  }
}
