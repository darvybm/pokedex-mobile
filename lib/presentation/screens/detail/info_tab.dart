import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/domain/pokemon.dart';
import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/domain/species.dart';
import 'package:pokedex/presentation/formatters.dart';
import 'package:pokedex/presentation/game_names.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/presentation/screens/abilities_screen.dart';
import 'package:pokedex/presentation/screens/pokemon_detail_screen.dart';
import 'package:pokedex/presentation/species_terms.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/pokemon_artwork.dart';
import 'package:pokedex/presentation/widgets/pop.dart';
import 'package:pokedex/presentation/widgets/state_views.dart';

/// Description, base stats, a compact evolution row, a link to abilities and
/// then training, breeding, Pokédex entries and a few extra facts.
class InfoTab extends ConsumerWidget {
  const InfoTab({super.key, required this.summary});

  final PokemonSummary summary;

  /// Bars fill completely at this base stat; few Pokémon go higher.
  static const _statScale = 160;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final provider = pokemonProvider(summary.id);

    return ref
        .watch(provider)
        .when(
          loading: () => const LoadingView(),
          error: (error, _) => ErrorView(error: error, onRetry: () => ref.invalidate(provider)),
          data: (pokemon) {
            final species = ref
                .watch(speciesProvider((pokemon.speciesId, context.languageCode)))
                .value;
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
              children: [
                if (species?.description case final description?) ...[
                  Text(
                    description,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      height: 1.5,
                      color: PopColors.body,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                GridView.count(
                  crossAxisCount: 3,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 1.25,
                  children: [
                    for (final stat in pokemon.stats)
                      ValueTile(
                        label: l10n.statName(stat.kind),
                        value: '${stat.baseValue}',
                        progress: stat.baseValue / _statScale,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    l10n.statTotalValue(pokemon.baseStatTotal),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: PopColors.muted,
                    ),
                  ),
                ),
                if (species?.evolutionChainId case final chainId?) ...[
                  const SizedBox(height: 12),
                  SectionTitle(title: l10n.tabEvolution, fontSize: 17),
                  const SizedBox(height: 10),
                  _EvolutionRow(chainId: chainId, current: pokemon),
                ],
                const SizedBox(height: 16),
                _LinkRow(
                  label: l10n.abilitiesAndNatures,
                  onTap: () => AbilitiesScreen.open(context, summary: summary, pokemon: pokemon),
                ),
                if (species != null) ...[
                  _TrainingSection(pokemon: pokemon, species: species),
                  _BreedingSection(species: species),
                  if (species.entries.isNotEmpty) _DexEntries(entries: species.entries),
                  _MoreSection(species: species),
                ],
              ],
            );
          },
        );
  }
}

/// The chain as avatars, then each stage's Mega Evolutions.
class _EvolutionRow extends ConsumerWidget {
  const _EvolutionRow({required this.chainId, required this.current});

  final int chainId;
  final Pokemon current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(evolutionChainProvider(chainId)).value;
    if (result == null) return const SizedBox(height: 96);
    final nodes = result.chain.nodes;
    final megas = [
      for (final node in nodes)
        ...?ref
            .watch(speciesProvider((node.speciesId, context.languageCode)))
            .value
            ?.varieties
            .where((v) => v.isMega),
    ];
    if (nodes.length < 2 && megas.isEmpty) {
      return Text(
        context.l10n.noEvolutions,
        style: const TextStyle(fontWeight: FontWeight.w600, color: PopColors.muted),
      );
    }

    final avatars = [
      for (final node in nodes)
        if (result.species[node.speciesId] case final summary?)
          (summary: summary, depth: node.depth, label: null as String?),
      for (final mega in megas)
        (
          summary: PokemonSummary(
            id: mega.pokemonId,
            name: mega.name,
            types: ref.watch(pokemonProvider(mega.pokemonId)).value?.types ?? const [],
          ),
          depth: 99,
          // `charizard-mega-x` -> "Mega X": the full name doesn't fit.
          label: Formatters.displayName(mega.name.substring(mega.name.indexOf('mega'))),
        ),
    ];

    return SizedBox(
      height: 96,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: avatars.length,
        separatorBuilder: (_, index) => avatars[index + 1].depth > avatars[index].depth
            ? const Padding(
                padding: EdgeInsets.only(bottom: 22),
                child: Icon(Icons.arrow_forward_rounded, color: PopColors.muted, size: 20),
              )
            : const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final (:summary, :label, depth: _) = avatars[index];
          final isCurrent = summary.isAlternateForm
              ? summary.id == current.id
              : summary.id == current.speciesId && !current.name.contains('-mega');
          return _EvolutionAvatar(summary: summary, current: isCurrent, label: label);
        },
      ),
    );
  }
}

class _EvolutionAvatar extends StatelessWidget {
  const _EvolutionAvatar({required this.summary, required this.current, this.label});

  final PokemonSummary summary;
  final bool current;

  /// Shorter name to show (the full one is still read out).
  final String? label;

  @override
  Widget build(BuildContext context) {
    final type = summary.types.firstOrNull;
    final name = Formatters.displayName(summary.name);
    return Semantics(
      button: !current,
      selected: current,
      label: name,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: current ? null : () => PokemonDetailScreen.open(context, summary),
        child: SizedBox(
          width: 88,
          child: Column(
            children: [
              Container(
                width: 72,
                height: 72,
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: current ? type?.color : type?.softColor ?? NeutralTones.soft,
                  border: current ? Border.all(color: PopColors.ink, width: 3) : null,
                ),
                child: PokemonArtwork(url: summary.artworkUrl, fallbackType: type),
              ),
              const SizedBox(height: 2),
              Text(
                label ?? name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: current ? FontWeight.w800 : FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: PopColors.surface,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 56,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: PopColors.ink),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Section heading used by the sections added under the abilities link.
class _Heading extends StatelessWidget {
  const _Heading(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 10),
      child: SectionTitle(title: title, fontSize: 17),
    );
  }
}

/// Two tiles side by side, each as tall as the taller one.
class _TileRow extends StatelessWidget {
  const _TileRow(this.children);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, child) in children.indexed) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(child: child),
            ],
          ],
        ),
      ),
    );
  }
}

class _TrainingSection extends StatelessWidget {
  const _TrainingSection({required this.pokemon, required this.species});

  final Pokemon pokemon;
  final PokemonSpecies species;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final language = context.languageCode;
    String number(int? value) => value == null ? '—' : context.formatInteger(value);
    final evs = [
      for (final stat in pokemon.stats)
        if (stat.effort > 0) '+${stat.effort} ${l10n.statName(stat.kind)}',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Heading(l10n.infoTraining),
        _TileRow([
          ValueTile(
            label: l10n.infoCaptureRate,
            value: number(species.captureRate),
            progress: species.captureRate == null ? null : species.captureRate! / 255,
          ),
          ValueTile(
            label: l10n.infoBaseFriendship,
            value: number(species.baseHappiness),
            progress: species.baseHappiness == null ? null : species.baseHappiness! / 140,
          ),
        ]),
        _TileRow([
          ValueTile(label: l10n.infoBaseExperience, value: number(pokemon.baseExperience)),
          ValueTile(
            label: l10n.infoGrowthRate,
            value: species.growthRate == null
                ? '—'
                : SpeciesTerms.growthRate(species.growthRate!, language),
            valueSize: 17,
          ),
        ]),
        if (evs.isNotEmpty)
          ValueTile(label: l10n.infoEvYield, value: evs.join(' · '), valueSize: 17),
      ],
    );
  }
}

class _BreedingSection extends StatelessWidget {
  const _BreedingSection({required this.species});

  final PokemonSpecies species;

  static const _male = Color(0xFF5B8DEF);
  static const _female = Color(0xFFF2709C);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final language = context.languageCode;
    final female = species.femaleRatio;
    final male = 1 - female;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Heading(l10n.infoBreeding),
        Semantics(
          label: species.isGenderless
              ? '${l10n.infoGender}: ${l10n.infoGenderless}'
              : '${l10n.infoGender}: ${l10n.infoMale(context.formatPercent(male))}, '
                    '${l10n.infoFemale(context.formatPercent(female))}',
          excludeSemantics: true,
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            decoration: BoxDecoration(
              color: PopColors.surface,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.infoGender,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: PopColors.subtle,
                  ),
                ),
                const SizedBox(height: 6),
                if (species.isGenderless)
                  Text(
                    l10n.infoGenderless,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                  )
                else ...[
                  Row(
                    children: [
                      Expanded(
                        child: _GenderLabel(
                          color: _male,
                          text: l10n.infoMale(context.formatPercent(male)),
                        ),
                      ),
                      _GenderLabel(
                        color: _female,
                        text: l10n.infoFemale(context.formatPercent(female)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: SizedBox(
                      height: 8,
                      child: Row(
                        children: [
                          if (male > 0)
                            Expanded(
                              flex: (male * 1000).round(),
                              child: const ColoredBox(color: _male),
                            ),
                          if (male > 0 && female > 0) const SizedBox(width: 3),
                          if (female > 0)
                            Expanded(
                              flex: (female * 1000).round(),
                              child: const ColoredBox(color: _female),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        _TileRow([
          ValueTile(
            label: l10n.infoEggGroups,
            value: species.eggGroups.isEmpty
                ? '—'
                : species.eggGroups.map((g) => SpeciesTerms.eggGroup(g, language)).join(', '),
            valueSize: 17,
          ),
          ValueTile(
            label: l10n.infoEggCycles,
            value: species.hatchCounter == null
                ? '—'
                : context.formatInteger(species.hatchCounter!),
          ),
        ]),
      ],
    );
  }
}

/// A legend entry for the gender bar: a dot in the bar's color and the text.
class _GenderLabel extends StatelessWidget {
  const _GenderLabel({required this.color, required this.text});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
      ],
    );
  }
}

/// The Pokédex text of each game, with a game picker.
class _DexEntries extends StatefulWidget {
  const _DexEntries({required this.entries});

  final List<DexEntry> entries;

  @override
  State<_DexEntries> createState() => _DexEntriesState();
}

class _DexEntriesState extends State<_DexEntries> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final language = context.languageCode;
    final entries = widget.entries;
    final entry = entries[_selected.clamp(0, entries.length - 1)];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Heading(l10n.infoDexEntries),
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: entries.length,
            separatorBuilder: (_, _) => const SizedBox(width: 6),
            itemBuilder: (context, index) => PopChip(
              label: GameNames.version(entries[index].version, language),
              selected: index == _selected,
              height: 38,
              fontSize: 13,
              onTap: () => setState(() => _selected = index),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Semantics(
          label: l10n.infoEntryFrom(GameNames.version(entry.version, language)),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: PopColors.surface,
              borderRadius: BorderRadius.circular(20),
            ),
            child: AnimatedSwitcher(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 180),
              child: Text(
                entry.text,
                key: ValueKey(entry.version),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  height: 1.5,
                  color: PopColors.body,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MoreSection extends StatelessWidget {
  const _MoreSection({required this.species});

  final PokemonSpecies species;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final language = context.languageCode;
    final color = species.color;
    final habitat = species.habitat;
    if (color == null && habitat == null) return const SizedBox.shrink();
    final swatch = color == null ? null : SpeciesTerms.swatch(color);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Heading(l10n.infoMore),
        _TileRow([
          if (habitat != null)
            ValueTile(
              label: l10n.infoHabitat,
              value: SpeciesTerms.habitat(habitat, language),
              valueSize: 17,
            ),
          if (color != null)
            Stack(
              fit: StackFit.expand,
              children: [
                ValueTile(
                  label: l10n.infoColor,
                  value: SpeciesTerms.color(color, language),
                  valueSize: 17,
                ),
                if (swatch != null)
                  Positioned(
                    right: 12,
                    bottom: 12,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: swatch,
                        shape: BoxShape.circle,
                        border: Border.all(color: PopColors.line, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
        ]),
      ],
    );
  }
}
