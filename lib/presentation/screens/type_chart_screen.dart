import 'package:flutter/material.dart';

import 'package:pokedex/domain/pokemon_type.dart';
import 'package:pokedex/domain/type_chart.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/pop.dart';
import 'package:pokedex/presentation/widgets/type_groups.dart';

/// Pick a type to see what it is strong and weak against.
class TypeChartScreen extends StatefulWidget {
  const TypeChartScreen({super.key, this.initialType = PokemonType.fire});

  final PokemonType initialType;

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const TypeChartScreen()));

  @override
  State<TypeChartScreen> createState() => _TypeChartScreenState();
}

class _TypeChartScreenState extends State<TypeChartScreen> {
  late PokemonType _type = widget.initialType;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = l10n.typeName(_type);
    final offense = TypeChart.offense(_type);
    final defense = TypeChart.defense([_type]);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            ScreenHeader(title: l10n.typeChartTitle, subtitle: l10n.typeChartSubtitle),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 6,
              mainAxisSpacing: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 58 / 72,
              children: [
                for (final type in PokemonType.values)
                  _TypeButton(
                    type: type,
                    selected: type == _type,
                    onTap: () => setState(() => _type = type),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              clipBehavior: Clip.antiAlias,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: _type.mediumColor,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Positioned(right: -48, top: -58, child: DecorCircle(size: 150)),
                  Row(
                    children: [
                      TypeIcon(type: _type, size: 60),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Semantics(
                              header: true,
                              child: Text(
                                name,
                                style: const TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                  height: 1.1,
                                ),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              l10n.typeChartSummary(
                                offense[2.0]?.length ?? 0,
                                defense[2.0]?.length ?? 0,
                              ),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: PopColors.body,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SectionCard(
              title: l10n.typeAttacking,
              subtitle: l10n.typeAttackingSubtitle(name),
              children: typeMultiplierRows(context, offense, defending: false, captions: true),
            ),
            const SizedBox(height: 16),
            SectionCard(
              title: l10n.typeDefending,
              subtitle: l10n.typeDefendingSubtitle(name),
              children: typeMultiplierRows(context, defense, defending: true, captions: true),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.typeChartNeutral,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: PopColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypeButton extends StatelessWidget {
  const _TypeButton({required this.type, required this.selected, required this.onTap});

  final PokemonType type;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final name = context.l10n.typeName(type);
    return Semantics(
      button: true,
      selected: selected,
      label: name,
      excludeSemantics: true,
      child: Material(
        color: selected ? PopColors.ink : Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TypeIcon(type: type, size: 40),
              const SizedBox(height: 4),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? PopColors.white : PopColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
