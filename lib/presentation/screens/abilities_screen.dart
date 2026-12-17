import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/domain/natures.dart';
import 'package:pokedex/domain/pokemon.dart';
import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/presentation/formatters.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/pokemon_artwork.dart';
import 'package:pokedex/presentation/widgets/pop.dart';

/// A Pokémon's abilities with their effects, and natures that suit its stats.
class AbilitiesScreen extends StatelessWidget {
  const AbilitiesScreen({super.key, required this.summary, required this.pokemon});

  final PokemonSummary summary;
  final Pokemon pokemon;

  static Future<void> open(
    BuildContext context, {
    required PokemonSummary summary,
    required Pokemon pokemon,
  }) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => AbilitiesScreen(summary: summary, pokemon: pokemon),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = Formatters.displayName(summary.name);
    final type = pokemon.types.firstOrNull;
    final natures = NatureAdvisor.suggest(pokemon.stats);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            ScreenHeader(
              title: l10n.abilities,
              subtitle: '$name · ${Formatters.pokedexNumber(summary.id)}',
              trailing: Container(
                width: 52,
                height: 52,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: type?.mediumColor ?? NeutralTones.medium,
                  shape: BoxShape.circle,
                ),
                child: PokemonArtwork(url: summary.artworkUrl, fallbackType: type),
              ),
            ),
            const SizedBox(height: 16),
            SectionCard(
              title: l10n.abilities,
              subtitle: l10n.abilitiesOnlyOne(name),
              color: type?.mediumColor ?? PopColors.surface,
              children: [for (final ability in pokemon.abilities) _AbilityCard(ability: ability)],
            ),
            const SizedBox(height: 16),
            SectionCard(
              title: l10n.naturesTitle,
              subtitle: l10n.naturesSubtitle,
              children: [for (final suggestion in natures) _NatureCard(suggestion: suggestion)],
            ),
          ],
        ),
      ),
    );
  }
}

class _AbilityCard extends ConsumerWidget {
  const _AbilityCard({required this.ability});

  final PokemonAbility ability;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final details = ref.watch(abilityProvider((ability.name, context.languageCode))).value;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: PopColors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  details?.localizedName ?? Formatters.displayName(ability.name),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                decoration: BoxDecoration(
                  color: ability.isHidden ? PopColors.pillCompare : PopColors.surface,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  ability.isHidden ? l10n.hiddenAbility : l10n.mainAbility,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          if (details?.description case final description?) ...[
            const SizedBox(height: 6),
            Text(
              description,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                height: 1.45,
                color: PopColors.body,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _NatureCard extends StatelessWidget {
  const _NatureCard({required this.suggestion});

  final NatureSuggestion suggestion;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final nature = suggestion.nature;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(color: PopColors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.natureName(nature),
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              ToneTag(text: l10n.natureRaises(l10n.statName(nature.raised)), tone: Tone.good),
              ToneTag(text: l10n.natureLowers(l10n.statName(nature.lowered)), tone: Tone.bad),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l10n.natureReason(suggestion.reason),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              height: 1.4,
              color: PopColors.subtle,
            ),
          ),
        ],
      ),
    );
  }
}
