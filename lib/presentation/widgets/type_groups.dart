import 'package:flutter/material.dart';

import 'package:pokedex/domain/pokemon_type.dart';
import 'package:pokedex/presentation/formatters.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/pop.dart';

/// A multiplier tag followed by the types it applies to, e.g. `×2 Water Flying`.
class TypeMultiplierRow extends StatelessWidget {
  const TypeMultiplierRow({
    super.key,
    required this.multiplier,
    required this.types,
    required this.tone,
    this.caption,
  });

  final double multiplier;
  final List<PokemonType> types;
  final Tone tone;

  /// Optional words next to the tag, such as "Super effective".
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final chips = Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final type in types) TypeBadge(type: type, background: PopColors.white, iconSize: 24),
      ],
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ToneTag(text: Formatters.multiplier(multiplier), tone: tone),
        const SizedBox(width: 10),
        Expanded(
          child: caption == null
              ? chips
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 30,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          caption!,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    chips,
                  ],
                ),
        ),
      ],
    );
  }
}

/// Builds rows for the multipliers present in [groups], in a fixed order,
/// skipping neutral damage.
List<Widget> typeMultiplierRows(
  BuildContext context,
  Map<double, List<PokemonType>> groups, {
  required bool defending,
  bool captions = false,
}) {
  final l10n = context.l10n;
  const order = [4.0, 2.0, 0.5, 0.25, 0.0];
  return [
    for (final multiplier in order)
      if (groups[multiplier] case final types? when types.isNotEmpty)
        TypeMultiplierRow(
          multiplier: multiplier,
          types: types,
          // Defending, taking more damage is bad; attacking, dealing it is good.
          tone: switch (multiplier) {
            0 => Tone.neutral,
            > 1 => defending ? Tone.bad : Tone.good,
            _ => defending ? Tone.good : Tone.bad,
          },
          caption: captions ? l10n.multiplierCaption(multiplier, defending: defending) : null,
        ),
  ];
}
