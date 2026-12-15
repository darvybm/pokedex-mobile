import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/domain/species.dart';
import 'package:pokedex/presentation/formatters.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/presentation/widgets/state_views.dart';
import 'package:pokedex/presentation/widgets/type_chip.dart';

/// Bottom sheet with a move's localized name, stats and description.
class MoveDetailsSheet extends ConsumerWidget {
  const MoveDetailsSheet({super.key, required this.moveName});

  final String moveName;

  static Future<void> show(BuildContext context, String moveName) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (_) => MoveDetailsSheet(moveName: moveName),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = moveProvider((moveName, context.languageCode));
    return SafeArea(
      child: SizedBox(
        height: 280,
        child: ref
            .watch(provider)
            .when(
              loading: () => const LoadingView(),
              error: (error, _) => ErrorView(error: error, onRetry: () => ref.invalidate(provider)),
              data: (move) => _MoveDetailsContent(move: move),
            ),
      ),
    );
  }
}

class _MoveDetailsContent extends StatelessWidget {
  const _MoveDetailsContent({required this.move});

  final MoveDetails move;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    String orDash(int? value) => value?.toString() ?? '—';

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                move.localizedName ?? Formatters.displayName(move.name),
                style: theme.textTheme.headlineSmall,
              ),
            ),
            if (move.type case final type?) TypeChip(type: type),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _Stat(label: l10n.moveCategory, value: l10n.damageClass(move.damageClass) ?? '—'),
            _Stat(label: l10n.movePower, value: orDash(move.power)),
            _Stat(label: l10n.moveAccuracy, value: orDash(move.accuracy)),
            _Stat(label: l10n.movePp, value: orDash(move.pp)),
          ],
        ),
        if (move.description case final description?) ...[
          const SizedBox(height: 16),
          Text(description, style: theme.textTheme.bodyLarge),
        ],
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.outline),
          ),
          Text(value, style: theme.textTheme.titleMedium),
        ],
      ),
    );
  }
}
