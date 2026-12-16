import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/domain/collection.dart';
import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/presentation/formatters.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/collection_providers.dart';
import 'package:pokedex/presentation/screens/pokemon_detail_screen.dart';
import 'package:pokedex/presentation/screens/teams/team_widgets.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/pop.dart';

/// Bottom sheet to mark a Pokémon as caught, seen or not seen. The change
/// is saved as soon as an option is tapped.
class CollectionStatusSheet extends ConsumerWidget {
  const CollectionStatusSheet({super.key, required this.pokemon, required this.showDetailLink});

  final PokemonSummary pokemon;

  /// Offers a link to the Pokédex entry (hidden when opened from it).
  final bool showDetailLink;

  static Future<void> show(
    BuildContext context,
    PokemonSummary pokemon, {
    bool showDetailLink = true,
  }) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => CollectionStatusSheet(pokemon: pokemon, showDetailLink: showDetailLink),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final status =
        ref.watch(collectionProvider).value?.statusOf(pokemon.id) ?? CollectionStatus.unseen;
    final name = Formatters.displayName(pokemon.name);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                PokemonAvatar(id: pokemon.id, types: pokemon.types, size: 52),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                      Text(
                        Formatters.pokedexNumber(pokemon.id),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: PopColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            for (final (option, icon, hint) in [
              (CollectionStatus.caught, Icons.catching_pokemon, l10n.statusCaughtHint),
              (CollectionStatus.seen, Icons.visibility_rounded, l10n.statusSeenHint),
              (CollectionStatus.unseen, Icons.help_outline_rounded, l10n.statusUnseenHint),
            ]) ...[
              _StatusOption(
                label: l10n.collectionStatus(option),
                hint: hint,
                icon: icon,
                selected: option == status,
                onTap: () async {
                  await ref.read(collectionProvider.notifier).setStatus(pokemon.id, option);
                  if (context.mounted) Navigator.of(context).pop();
                },
              ),
              const SizedBox(height: 8),
            ],
            if (showDetailLink) ...[
              const SizedBox(height: 4),
              PopButton(
                label: l10n.teamViewDetails,
                light: true,
                onPressed: () {
                  Navigator.of(context).pop();
                  PokemonDetailScreen.open(context, pokemon);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatusOption extends StatelessWidget {
  const _StatusOption({
    required this.label,
    required this.hint,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String hint;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? PopColors.white : PopColors.ink;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? PopColors.ink : PopColors.surface,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(icon, color: foreground, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: foreground,
                        ),
                      ),
                      Text(
                        hint,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: selected ? PopColors.lineStrong : PopColors.subtle,
                        ),
                      ),
                    ],
                  ),
                ),
                if (selected) Icon(Icons.check_rounded, color: foreground),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
