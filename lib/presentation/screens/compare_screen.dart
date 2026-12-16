import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/domain/pokemon.dart';
import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/domain/pokemon_type.dart';
import 'package:pokedex/domain/type_chart.dart';
import 'package:pokedex/presentation/formatters.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/presentation/screens/pokemon_picker_screen.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/pokemon_artwork.dart';
import 'package:pokedex/presentation/widgets/pop.dart';
import 'package:pokedex/presentation/widgets/state_views.dart';

/// Two Pokémon side by side: type matchup and base stats.
class CompareScreen extends ConsumerStatefulWidget {
  const CompareScreen({super.key, this.left, this.right});

  final PokemonSummary? left;
  final PokemonSummary? right;

  static Future<void> open(BuildContext context, {PokemonSummary? left}) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => CompareScreen(left: left)));

  @override
  ConsumerState<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends ConsumerState<CompareScreen> {
  late PokemonSummary? _left = widget.left;
  late PokemonSummary? _right = widget.right;

  Future<void> _pick({required bool left}) async {
    final picked = await PokemonPickerScreen.pick(context, title: context.l10n.comparePick);
    if (picked == null || !mounted) return;
    setState(() => left ? _left = picked : _right = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final left = _left == null ? null : ref.watch(pokemonProvider(_left!.id));
    final right = _right == null ? null : ref.watch(pokemonProvider(_right!.id));
    final error = left?.error ?? right?.error;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            ScreenHeader(title: l10n.compareTitle, subtitle: l10n.compareSubtitle),
            const SizedBox(height: 16),
            SizedBox(
              height: 232,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _Slot(
                          summary: _left,
                          pokemon: left?.value,
                          onPick: () => _pick(left: true),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _Slot(
                          summary: _right,
                          pokemon: right?.value,
                          onPick: () => _pick(left: false),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    width: 58,
                    height: 58,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: PopColors.ink,
                      shape: BoxShape.circle,
                      border: Border.all(color: PopColors.white, width: 5),
                    ),
                    child: const Text(
                      'VS',
                      style: TextStyle(
                        color: PopColors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (error != null)
              ErrorView(
                error: error,
                onRetry: () {
                  if (_left != null) ref.invalidate(pokemonProvider(_left!.id));
                  if (_right != null) ref.invalidate(pokemonProvider(_right!.id));
                },
              )
            else if (left?.value case final a?)
              if (right?.value case final b?) ...[
                _TypeMatchup(a: a, b: b, aSummary: _left!, bSummary: _right!),
                const SizedBox(height: 16),
                _StatDuel(a: a, b: b),
              ] else if (_right == null)
                NoticeCard(message: l10n.comparePickHint)
              else
                const SizedBox(height: 120, child: LoadingView())
            else if (_left == null)
              NoticeCard(message: l10n.comparePickHint)
            else
              const SizedBox(height: 120, child: LoadingView()),
          ],
        ),
      ),
    );
  }
}

class _Slot extends StatelessWidget {
  const _Slot({required this.summary, required this.pokemon, required this.onPick});

  final PokemonSummary? summary;
  final Pokemon? pokemon;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final summary = this.summary;
    if (summary == null) {
      return Material(
        color: PopColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: const BorderSide(color: PopColors.dashed, width: 2),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPick,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(color: PopColors.surface, shape: BoxShape.circle),
                  child: const Icon(Icons.add_rounded, color: PopColors.ink),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.comparePick,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: PopColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final types = pokemon?.types ?? summary.types;
    final type = types.firstOrNull;
    final name = Formatters.displayName(summary.name);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: type?.mediumColor ?? NeutralTones.medium,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          const Positioned(top: 22, child: DecorCircle(size: 130, opacity: 0.35)),
          Positioned(
            top: 26,
            child: PokemonArtwork(url: summary.artworkUrl, size: 120, fallbackType: type),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        Formatters.pokedexNumber(summary.id),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: PopColors.body,
                        ),
                      ),
                    ),
                    Transform.translate(
                      offset: const Offset(8, -8),
                      child: RoundButton(
                        icon: Icons.swap_horiz_rounded,
                        tooltip: l10n.compareChange(name),
                        background: PopColors.glass,
                        onPressed: onPick,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    for (final type in types) ...[
                      TypeIcon(type: type, label: l10n.typeName(type)),
                      const SizedBox(width: 4),
                    ],
                  ],
                ),
                if (pokemon != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    '${context.formatMeasure(pokemon!.heightMetres, 'm')} · '
                    '${context.formatMeasure(pokemon!.weightKilograms, 'kg')}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: PopColors.body,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The best multiplier each Pokémon gets with moves of its own types.
class _TypeMatchup extends StatelessWidget {
  const _TypeMatchup({
    required this.a,
    required this.b,
    required this.aSummary,
    required this.bSummary,
  });

  final Pokemon a;
  final Pokemon b;
  final PokemonSummary aSummary;
  final PokemonSummary bSummary;

  static (PokemonType, double)? _best(List<PokemonType> attacker, List<PokemonType> defender) {
    (PokemonType, double)? best;
    for (final type in attacker) {
      final value = TypeChart.against(type, defender);
      if (best == null || value > best.$2) best = (type, value);
    }
    return best;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final aName = Formatters.displayName(aSummary.name);
    final bName = Formatters.displayName(bSummary.name);
    final aBest = _best(a.types, b.types);
    final bBest = _best(b.types, a.types);
    final aValue = aBest?.$2 ?? 1;
    final bValue = bBest?.$2 ?? 1;
    final title = aValue == bValue
        ? l10n.compareNoTypeAdvantage
        : l10n.compareTypeAdvantage(aValue > bValue ? aName : bName);
    final winner = aValue > bValue ? a : (bValue > aValue ? b : null);

    return SectionCard(
      title: title,
      subtitle: l10n.compareTypeSubtitle,
      color: winner?.types.firstOrNull?.softColor ?? PopColors.surface,
      children: [
        _AttackRow(attacker: aSummary, attackerName: aName, defenderName: bName, best: aBest),
        _AttackRow(attacker: bSummary, attackerName: bName, defenderName: aName, best: bBest),
      ],
    );
  }
}

class _AttackRow extends StatelessWidget {
  const _AttackRow({
    required this.attacker,
    required this.attackerName,
    required this.defenderName,
    required this.best,
  });

  final PokemonSummary attacker;
  final String attackerName;
  final String defenderName;
  final (PokemonType, double)? best;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final best = this.best;
    final (background, foreground) = switch (best?.$2 ?? 1) {
      > 1 => (PopColors.goodBackground, PopColors.goodForeground),
      < 1 => (PopColors.badBackground, PopColors.badForeground),
      _ => (PopColors.line, PopColors.body),
    };
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(color: PopColors.white, borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: attacker.types.firstOrNull?.mediumColor ?? NeutralTones.medium,
              shape: BoxShape.circle,
            ),
            child: PokemonArtwork(url: attacker.artworkUrl),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l10n.compareAttacks(attackerName, defenderName),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, height: 1.35),
            ),
          ),
          if (best != null)
            Container(
              padding: const EdgeInsets.fromLTRB(4, 4, 10, 4),
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TypeIcon(type: best.$1, size: 24, label: l10n.typeName(best.$1)),
                  const SizedBox(width: 5),
                  Text(
                    Formatters.multiplier(best.$2),
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: foreground),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _StatDuel extends StatelessWidget {
  const _StatDuel({required this.a, required this.b});

  final Pokemon a;
  final Pokemon b;

  /// Bars fill completely at this base stat.
  static const _scale = 160.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final aWins = StatKind.values.where((k) => a.baseStat(k) > b.baseStat(k)).length;
    final bWins = StatKind.values.where((k) => b.baseStat(k) > a.baseStat(k)).length;
    final aName = Formatters.displayName(a.name);
    final bName = Formatters.displayName(b.name);
    final (title, subtitle) = switch (a.baseStatTotal.compareTo(b.baseStatTotal)) {
      > 0 => (l10n.compareStatsWinner(aName), l10n.compareStatsWins(aWins)),
      < 0 => (l10n.compareStatsWinner(bName), l10n.compareStatsWins(bWins)),
      _ => (l10n.compareStatsTie, null),
    };

    Widget bar(int value, {required bool winner, required bool alignEnd}) => Expanded(
      child: Container(
        height: 10,
        alignment: alignEnd ? Alignment.centerRight : Alignment.centerLeft,
        decoration: BoxDecoration(color: PopColors.line, borderRadius: BorderRadius.circular(999)),
        child: FractionallySizedBox(
          widthFactor: (value / _scale).clamp(0.02, 1),
          child: Container(
            decoration: BoxDecoration(
              color: winner ? PopColors.ink : NeutralTones.color,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
      ),
    );

    TextStyle valueStyle({required bool winner}) => TextStyle(
      fontSize: 14,
      fontWeight: winner ? FontWeight.w800 : FontWeight.w600,
      color: winner ? PopColors.ink : PopColors.muted,
    );

    return SectionCard(
      title: title,
      subtitle: subtitle,
      children: [
        for (final kind in StatKind.values)
          Semantics(
            label: '${l10n.statName(kind)}: $aName ${a.baseStat(kind)}, $bName ${b.baseStat(kind)}',
            excludeSemantics: true,
            child: Row(
              children: [
                SizedBox(
                  width: 30,
                  child: Text(
                    '${a.baseStat(kind)}',
                    style: valueStyle(winner: a.baseStat(kind) > b.baseStat(kind)),
                  ),
                ),
                bar(a.baseStat(kind), winner: a.baseStat(kind) > b.baseStat(kind), alignEnd: true),
                SizedBox(
                  width: 72,
                  child: Text(
                    l10n.statName(kind),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
                bar(b.baseStat(kind), winner: b.baseStat(kind) > a.baseStat(kind), alignEnd: false),
                SizedBox(
                  width: 30,
                  child: Text(
                    '${b.baseStat(kind)}',
                    textAlign: TextAlign.right,
                    style: valueStyle(winner: b.baseStat(kind) > a.baseStat(kind)),
                  ),
                ),
              ],
            ),
          ),
        const Divider(color: PopColors.lineStrong, height: 1),
        Row(
          children: [
            Text(
              '${a.baseStatTotal}',
              style: valueStyle(winner: a.baseStatTotal > b.baseStatTotal).copyWith(fontSize: 16),
            ),
            Expanded(
              child: Text(
                l10n.statTotal,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ),
            Text(
              '${b.baseStatTotal}',
              style: valueStyle(winner: b.baseStatTotal > a.baseStatTotal).copyWith(fontSize: 16),
            ),
          ],
        ),
      ],
    );
  }
}
