import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/domain/shiny_hunt.dart';
import 'package:pokedex/domain/sprites.dart';
import 'package:pokedex/presentation/formatters.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/collection_providers.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/presentation/screens/pokemon_picker_screen.dart';
import 'package:pokedex/presentation/screens/teams/team_widgets.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/pokemon_artwork.dart';
import 'package:pokedex/presentation/widgets/pop.dart';
import 'package:pokedex/presentation/widgets/state_views.dart';

/// Shiny hunts: a counter per hunt, the chance it would have appeared by
/// now, and the shinies already found.
class ShiniesScreen extends ConsumerWidget {
  const ShiniesScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ShiniesScreen()));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final hunts = ref.watch(shinyHuntsProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: hunts.when(
          loading: () => const LoadingView(),
          error: (error, _) =>
              ErrorView(error: error, onRetry: () => ref.invalidate(shinyHuntsProvider)),
          data: (hunts) {
            final ids = PokemonIds({for (final h in hunts) h.pokemonId}.toList());
            final summaries = ref.watch(pokemonSummariesProvider(ids)).value ?? const [];
            final byId = {for (final s in summaries) s.id: s};
            final found = [
              for (final h in hunts)
                if (h.isFound) h,
            ]..sort((a, b) => b.foundAt!.compareTo(a.foundAt!));
            final active = [
              for (final h in hunts)
                if (!h.isFound) h,
            ];

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: [
                ScreenHeader(
                  title: l10n.shiniesTitle,
                  subtitle:
                      '${l10n.shiniesFound(found.length)} · ${l10n.shiniesHunting(active.length)}',
                ),
                const SizedBox(height: 16),
                if (found.isNotEmpty) ...[
                  _FoundCard(hunt: found.first, pokemon: byId[found.first.pokemonId]),
                  if (found.length > 1) ...[
                    const SizedBox(height: 16),
                    _FoundStrip(hunts: found.skip(1).toList(), byId: byId),
                  ],
                  const SizedBox(height: 16),
                ],
                SectionCard(
                  title: l10n.shinyHuntingTitle,
                  subtitle: l10n.shinyHuntingSubtitle,
                  children: [
                    if (active.isEmpty)
                      Text(
                        l10n.shinyEmpty,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                          color: PopColors.subtle,
                        ),
                      ),
                    for (final hunt in active)
                      if (byId[hunt.pokemonId] case final pokemon?)
                        _HuntRow(hunt: hunt, pokemon: pokemon),
                  ],
                ),
                const SizedBox(height: 16),
                SectionCard(
                  title: l10n.shinyOddsTitle,
                  subtitle: l10n.shinyOddsSubtitle,
                  children: [
                    Row(
                      children: [
                        for (final (odds, label) in [
                          (ShinyHunt.currentOdds, l10n.shinyOddsCurrent),
                          (ShinyHunt.legacyOdds, l10n.shinyOddsLegacy),
                        ]) ...[
                          if (odds != ShinyHunt.currentOdds) const SizedBox(width: 8),
                          Expanded(
                            child: _OddsTile(
                              value: l10n.shinyOddsValue(context.formatInteger(odds)),
                              label: label,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                PopButton(
                  label: l10n.shinyNewHunt,
                  icon: Icons.add_rounded,
                  onPressed: () => _startHunt(context, ref, hunts),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _startHunt(BuildContext context, WidgetRef ref, List<ShinyHunt> hunts) async {
    final l10n = context.l10n;
    final pokemon = await PokemonPickerScreen.pick(context, title: l10n.shinyPickTitle);
    if (pokemon == null || !context.mounted) return;
    if (hunts.any((h) => !h.isFound && h.pokemonId == pokemon.id)) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(l10n.shinyAlreadyHunting(Formatters.displayName(pokemon.name)))),
        );
      return;
    }
    await ref.read(shinyHuntsProvider.notifier).start(pokemon.id);
  }
}

class _FoundCard extends StatelessWidget {
  const _FoundCard({required this.hunt, required this.pokemon});

  final ShinyHunt hunt;
  final PokemonSummary? pokemon;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = pokemon == null ? '' : Formatters.displayName(pokemon!.name);
    final type = pokemon?.types.firstOrNull;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      decoration: BoxDecoration(
        color: const Color(0xFFF7D02C),
        borderRadius: BorderRadius.circular(32),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.4),
          ),
          Text(
            l10n.shinyFoundAfter(hunt.encounters, context.formatInteger(hunt.encounters)),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: PopColors.body,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (final (shiny, label) in [
                (false, l10n.shinyNormalForm),
                (true, l10n.galleryShiny),
              ]) ...[
                if (shiny) const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
                    decoration: BoxDecoration(
                      color: shiny ? PopColors.white : PopColors.white.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      children: [
                        LayoutBuilder(
                          builder: (context, constraints) => PokemonArtwork(
                            url: shiny
                                ? Sprites.officialArtworkShiny(hunt.pokemonId)
                                : Sprites.officialArtwork(hunt.pokemonId),
                            size: constraints.maxWidth.clamp(0, 128),
                            fallbackType: type,
                            semanticLabel: '$name, $label',
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          label,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _FoundStrip extends StatelessWidget {
  const _FoundStrip({required this.hunts, required this.byId});

  final List<ShinyHunt> hunts;
  final Map<int, PokemonSummary> byId;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: context.l10n.shinyFoundListTitle,
      children: [
        SizedBox(
          height: 118,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: hunts.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final hunt = hunts[index];
              final pokemon = byId[hunt.pokemonId];
              final name = pokemon == null ? '' : Formatters.displayName(pokemon.name);
              return Container(
                width: 96,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: PopColors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    PokemonArtwork(
                      url: Sprites.officialArtworkShiny(hunt.pokemonId),
                      size: 64,
                      fallbackType: pokemon?.types.firstOrNull,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      context.formatInteger(hunt.encounters),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: PopColors.subtle,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _HuntRow extends ConsumerWidget {
  const _HuntRow({required this.hunt, required this.pokemon});

  final ShinyHunt hunt;
  final PokemonSummary pokemon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final name = Formatters.displayName(pokemon.name);
    return Material(
      color: PopColors.white,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _showActions(context, ref, name),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              PokemonAvatar(id: pokemon.id, types: pokemon.types, size: 56),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      l10n.shinyEncounters(hunt.encounters, context.formatInteger(hunt.encounters)),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: PopColors.subtle,
                      ),
                    ),
                    Text(
                      l10n.shinyChance(context.formatPercent(hunt.chanceSoFar())),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: PopColors.subtle,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              RoundButton(
                icon: Icons.add_rounded,
                tooltip: l10n.shinyAddOne(name),
                size: 48,
                onPressed: () {
                  HapticFeedback.selectionClick();
                  ref.read(shinyHuntsProvider.notifier).addEncounters(hunt, 1);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showActions(BuildContext context, WidgetRef ref, String name) async {
    final l10n = context.l10n;
    final notifier = ref.read(shinyHuntsProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);

    final action = await showModalBottomSheet<_HuntAction>(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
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
                        Text(
                          name,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                        ),
                        Text(
                          l10n.shinyEncounters(
                            hunt.encounters,
                            context.formatInteger(hunt.encounters),
                          ),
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
              PopButton(
                label: l10n.shinyFoundAction,
                icon: Icons.auto_awesome_rounded,
                onPressed: () => Navigator.of(context).pop(_HuntAction.found),
              ),
              const SizedBox(height: 8),
              PopButton(
                label: l10n.shinySubtractOne,
                icon: Icons.remove_rounded,
                light: true,
                onPressed: hunt.encounters == 0
                    ? null
                    : () => Navigator.of(context).pop(_HuntAction.subtract),
              ),
              const SizedBox(height: 8),
              PopButton(
                label: l10n.shinyDelete,
                icon: Icons.delete_outline_rounded,
                light: true,
                onPressed: () => Navigator.of(context).pop(_HuntAction.delete),
              ),
            ],
          ),
        ),
      ),
    );
    if (action == null || !context.mounted) return;

    switch (action) {
      case _HuntAction.found:
        await notifier.complete(hunt);
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.shinyFoundToast(name))));
      case _HuntAction.subtract:
        await notifier.addEncounters(hunt, -1);
      case _HuntAction.delete:
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            content: Text(l10n.shinyDeleteConfirm(name)),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(l10n.cancel),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(l10n.teamDelete),
              ),
            ],
          ),
        );
        if (confirmed ?? false) await notifier.delete(hunt);
    }
  }
}

enum _HuntAction { found, subtract, delete }

class _OddsTile extends StatelessWidget {
  const _OddsTile({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: PopColors.white, borderRadius: BorderRadius.circular(20)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: PopColors.subtle,
          ),
        ),
      ],
    ),
  );
}
