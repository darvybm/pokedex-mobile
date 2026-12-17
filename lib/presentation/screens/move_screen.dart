import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/domain/species.dart';
import 'package:pokedex/domain/type_chart.dart';
import 'package:pokedex/presentation/formatters.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/presentation/screens/pokemon_detail_screen.dart';
import 'package:pokedex/presentation/screens/pokemon_list_screen.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/pokemon_artwork.dart';
import 'package:pokedex/presentation/widgets/pop.dart';
import 'package:pokedex/presentation/widgets/state_views.dart';
import 'package:pokedex/presentation/widgets/type_groups.dart';

/// Full page for a move: numbers, effect, type effectiveness and who learns it.
class MoveScreen extends ConsumerWidget {
  const MoveScreen({super.key, required this.moveName, this.learnedBy});

  final String moveName;

  /// Context line such as "Learned at level 1 by Pikachu".
  final String? learnedBy;

  static Route<void> route({required String moveName, String? learnedBy}) =>
      MaterialPageRoute<void>(
        builder: (_) => MoveScreen(moveName: moveName, learnedBy: learnedBy),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = moveProvider((moveName, context.languageCode));
    return Scaffold(
      body: SafeArea(
        child: ref
            .watch(provider)
            .when(
              loading: () => const LoadingView(),
              error: (error, _) => ErrorView(error: error, onRetry: () => ref.invalidate(provider)),
              data: (move) => _Content(move: move, learnedBy: learnedBy),
            ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.move, required this.learnedBy});

  final MoveDetails move;
  final String? learnedBy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final type = move.type;
    final name = move.localizedName ?? Formatters.displayName(move.name);
    String orDash(int? value) => value?.toString() ?? '—';
    final dealsDamage = type != null && move.damageClass != MoveDamageClass.status;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        ScreenHeader(title: l10n.moveTitle, subtitle: learnedBy),
        const SizedBox(height: 16),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: type?.color ?? NeutralTones.color,
            borderRadius: BorderRadius.circular(32),
          ),
          child: Stack(
            children: [
              const Positioned(right: -40, top: -50, child: DecorCircle(size: 200)),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (type != null)
                      Container(
                        width: 60,
                        height: 60,
                        decoration: const BoxDecoration(
                          color: PopColors.ink,
                          shape: BoxShape.circle,
                        ),
                        child: Center(child: TypeIcon(type: type, size: 54)),
                      ),
                    const SizedBox(height: 14),
                    Semantics(
                      header: true,
                      child: Text(
                        name,
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          height: 1.1,
                          letterSpacing: -0.6,
                          color: type?.onColor ?? PopColors.ink,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      [
                        if (type != null) l10n.typeName(type),
                        ?l10n.damageClass(move.damageClass),
                      ].join(' · '),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: (type?.onColor ?? PopColors.ink).withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: ValueTile(
                label: l10n.movePower,
                value: orDash(move.power),
                color: type?.softColor ?? PopColors.surface,
                valueSize: 22,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ValueTile(
                label: l10n.moveAccuracy,
                value: orDash(move.accuracy),
                valueSize: 22,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ValueTile(label: l10n.movePp, value: orDash(move.pp), valueSize: 22),
            ),
          ],
        ),
        if (move.description case final description?) ...[
          const SizedBox(height: 16),
          SectionCard(
            title: l10n.moveEffect,
            children: [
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
          ),
        ],
        if (dealsDamage) ...[
          const SizedBox(height: 16),
          SectionCard(
            title: l10n.moveEffectiveness,
            subtitle: l10n.moveEffectivenessSubtitle,
            children: typeMultiplierRows(context, TypeChart.offense(type), defending: false),
          ),
        ],
        if (move.learnedBy.isNotEmpty) ...[
          const SizedBox(height: 16),
          _LearnedBy(move: move, name: name),
        ],
      ],
    );
  }
}

class _LearnedBy extends ConsumerWidget {
  const _LearnedBy({required this.move, required this.name});

  final MoveDetails move;
  final String name;

  static const _preview = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final preview = ref
        .watch(pokemonSummariesProvider(PokemonIds(move.learnedBy.take(_preview).toList())))
        .value;

    return SectionCard(
      title: l10n.moveLearnedByCount(move.learnedBy.length),
      children: [
        Row(
          children: [
            for (final pokemon in preview ?? const <PokemonSummary>[]) ...[
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => PokemonDetailScreen.open(context, pokemon),
                child: Column(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: pokemon.types.firstOrNull?.mediumColor ?? NeutralTones.medium,
                        shape: BoxShape.circle,
                      ),
                      child: PokemonArtwork(
                        url: pokemon.artworkUrl,
                        fallbackType: pokemon.types.firstOrNull,
                      ),
                    ),
                    const SizedBox(height: 4),
                    SizedBox(
                      width: 64,
                      child: Text(
                        Formatters.displayName(pokemon.name),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
            ],
            const Spacer(),
            if (move.learnedBy.length > _preview)
              TextButton(
                onPressed: () => PokemonListScreen.open(
                  context,
                  title: name,
                  subtitle: l10n.moveLearnedByCount(move.learnedBy.length),
                  ids: move.learnedBy,
                ),
                style: TextButton.styleFrom(foregroundColor: PopColors.ink),
                child: Text(l10n.showAll, style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
          ],
        ),
      ],
    );
  }
}
