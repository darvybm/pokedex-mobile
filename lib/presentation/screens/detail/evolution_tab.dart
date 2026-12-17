import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex/domain/evolution.dart';
import 'package:pokedex/domain/mega_evolutions.dart';
import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/domain/species.dart';
import 'package:pokedex/domain/sprites.dart';
import 'package:pokedex/presentation/formatters.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/presentation/screens/pokemon_detail_screen.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/artwork_cache.dart';
import 'package:pokedex/presentation/widgets/pokemon_artwork.dart';
import 'package:pokedex/presentation/widgets/pop.dart';
import 'package:pokedex/presentation/widgets/state_views.dart';

/// The whole evolution chain as cards, with what triggers each step, each
/// stage's Mega Evolutions (with the Mega Stone that triggers them) and the
/// species' regional forms.
class EvolutionTab extends ConsumerWidget {
  const EvolutionTab({super.key, required this.summary});

  final PokemonSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final pokemonAsync = ref.watch(pokemonProvider(summary.id));
    final pokemon = pokemonAsync.value;
    final speciesKey = pokemon == null ? null : (pokemon.speciesId, context.languageCode);
    final speciesAsync = speciesKey == null ? null : ref.watch(speciesProvider(speciesKey));
    final chainId = speciesAsync?.value?.evolutionChainId;
    final chainAsync = chainId == null ? null : ref.watch(evolutionChainProvider(chainId));

    final error = pokemonAsync.error ?? speciesAsync?.error ?? chainAsync?.error;
    if (error != null) {
      return ErrorView(
        error: error,
        onRetry: () {
          ref.invalidate(pokemonProvider(summary.id));
          if (speciesKey != null) ref.invalidate(speciesProvider(speciesKey));
          if (chainId != null) ref.invalidate(evolutionChainProvider(chainId));
        },
      );
    }
    final species = speciesAsync?.value;
    final result = chainAsync?.value;
    if (pokemon == null || species == null || (chainId != null && result == null)) {
      return const LoadingView();
    }

    final nodes = result?.chain.nodes ?? const <EvolutionNode>[];
    final forms = species.regionalForms;
    final viewingMega = pokemon.name.contains('-mega');

    List<SpeciesVariety> megasOf(int speciesId) {
      final stage = speciesId == species.id
          ? species
          : ref.watch(speciesProvider((speciesId, context.languageCode))).value;
      return stage?.varieties.where((v) => v.isMega).toList() ?? const [];
    }

    List<Widget> megaStages(int speciesId) => [
      for (final mega in megasOf(speciesId)) ...[
        _MegaConditionRow(formName: mega.name),
        _MegaCard(variety: mega, baseId: speciesId, current: mega.pokemonId == pokemon.id),
        const SizedBox(height: 8),
      ],
    ];

    final ownMegas = megaStages(species.id);
    final defaultName =
        species.varieties.where((v) => v.isDefault).firstOrNull?.name ?? summary.name;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
      children: [
        if (nodes.length < 2 && ownMegas.isEmpty)
          NoticeCard(message: l10n.noEvolutions)
        else if (nodes.length < 2) ...[
          // No evolutions, but Mega Evolutions: the species, then its megas.
          _StageCard(
            summary: PokemonSummary(
              id: species.id,
              name: defaultName,
              types: ref.watch(pokemonProvider(species.id)).value?.types ?? const [],
            ),
            phase: 0,
            current: !viewingMega,
          ),
          const SizedBox(height: 8),
          ...ownMegas,
        ] else
          for (final node in nodes)
            if (result!.species[node.speciesId] case final entry?) ...[
              if (node.condition case final condition?) _ConditionRow(condition: condition),
              _StageCard(
                summary: entry,
                phase: result.chain.phaseOf(node),
                current: node.speciesId == pokemon.speciesId && !viewingMega,
              ),
              const SizedBox(height: 8),
              ...megaStages(node.speciesId),
            ],
        if (forms.isNotEmpty) ...[
          const SizedBox(height: 12),
          SectionTitle(title: l10n.regionalForms, fontSize: 17),
          const SizedBox(height: 10),
          for (final form in forms) ...[
            _RegionalFormRow(variety: form, baseName: species.localizedName ?? summary.name),
            const SizedBox(height: 8),
          ],
        ],
      ],
    );
  }
}

class _StageCard extends StatelessWidget {
  const _StageCard({
    required this.summary,
    required this.phase,
    required this.current,
    this.label,
    this.number,
  });

  final PokemonSummary summary;
  final int phase;
  final bool current;

  /// Replaces the stage name (e.g. for a Mega Evolution).
  final String? label;

  /// Pokédex number to show; defaults to the summary's own.
  final int? number;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final type = summary.types.firstOrNull;
    final stage =
        label ??
        switch (phase) {
          < 0 => l10n.evoBaby,
          0 => l10n.evoBasic,
          _ => l10n.evoStage(phase),
        };

    return Material(
      color: current ? type?.color ?? NeutralTones.color : type?.softColor ?? NeutralTones.soft,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
        side: current ? const BorderSide(color: PopColors.ink, width: 3) : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: current ? null : () => PokemonDetailScreen.open(context, summary, initialTab: 2),
        // A minimum, not a fixed height: two types plus the "current" tag can
        // wrap onto a second line on narrow phones.
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 112),
          child: Stack(
            children: [
              const Positioned(right: 3, bottom: -22, child: DecorCircle(size: 130, opacity: 0.4)),
              Positioned(
                right: 18,
                bottom: 6,
                child: PokemonArtwork(url: summary.artworkUrl, size: 100, fallbackType: type),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 130, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${Formatters.pokedexNumber(number ?? summary.id)} · $stage',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: PopColors.subtle,
                          ),
                        ),
                        Text(
                          Formatters.displayName(summary.name),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        for (final type in summary.types) TypeBadge(type: type, fontSize: 12),
                        if (current)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: PopColors.ink,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              l10n.evoCurrent,
                              style: const TextStyle(
                                color: PopColors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What makes the previous stage evolve, e.g. "Thunder Stone · Use the item".
class _ConditionRow extends ConsumerWidget {
  const _ConditionRow({required this.condition});

  final EvolutionCondition condition;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final language = context.languageCode;

    String itemName(String slug) =>
        ref.watch(itemNameProvider((slug, language))).value ?? Formatters.displayName(slug);
    String moveName(String slug) =>
        ref.watch(moveProvider((slug, language))).value?.localizedName ??
        Formatters.displayName(slug);

    final (icon, title, subtitle) = switch (condition) {
      EvolutionCondition(trigger: EvolutionTrigger.useItem, :final item?) => (
        Icons.diamond_rounded,
        itemName(item),
        l10n.evoUseItem,
      ),
      EvolutionCondition(trigger: EvolutionTrigger.trade, :final heldItem) => (
        Icons.swap_horiz_rounded,
        l10n.evoTrade,
        heldItem == null ? l10n.evoTradeSubtitle : l10n.evoHolding(itemName(heldItem)),
      ),
      EvolutionCondition(trigger: EvolutionTrigger.levelUp, needsFriendship: true) => (
        Icons.favorite_rounded,
        l10n.evoFriendship,
        l10n.evoLevelUp,
      ),
      EvolutionCondition(trigger: EvolutionTrigger.levelUp, :final knownMove?) => (
        Icons.bolt_rounded,
        l10n.evoKnowsMove(moveName(knownMove)),
        l10n.evoLevelUp,
      ),
      EvolutionCondition(trigger: EvolutionTrigger.levelUp, :final minLevel?) => (
        Icons.trending_up_rounded,
        l10n.evoLevel(minLevel),
        l10n.evoLevelUp,
      ),
      EvolutionCondition(trigger: EvolutionTrigger.levelUp, needsLocation: true) => (
        Icons.place_rounded,
        l10n.evoSpecialPlace,
        l10n.evoLevelUp,
      ),
      EvolutionCondition(trigger: EvolutionTrigger.levelUp) => (
        Icons.trending_up_rounded,
        l10n.evoLevelUpTitle,
        l10n.evoSpecialSubtitle,
      ),
      _ => (Icons.auto_awesome_rounded, l10n.evoSpecial, l10n.evoSpecialSubtitle),
    };
    final itemSlug = switch (condition) {
      EvolutionCondition(trigger: EvolutionTrigger.useItem, :final item?) => item,
      EvolutionCondition(:final heldItem?) => heldItem,
      _ => null,
    };
    final time = switch (condition.timeOfDay) {
      'day' => l10n.evoDay,
      'night' => l10n.evoNight,
      _ => null,
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(color: PopColors.surface, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: itemSlug == null
                ? Icon(icon, size: 20, color: PopColors.ink)
                : CachedNetworkImage(
                    imageUrl: Sprites.item(itemSlug),
                    cacheManager: ArtworkCache.instance,
                    width: 30,
                    height: 30,
                    filterQuality: FilterQuality.none,
                    placeholder: (_, _) => Icon(icon, size: 20, color: PopColors.ink),
                    errorWidget: (_, _, _) => Icon(icon, size: 20, color: PopColors.ink),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                Text(
                  time == null ? subtitle : '$subtitle · $time',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: PopColors.muted,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_downward_rounded, size: 20, color: PopColors.muted),
        ],
      ),
    );
  }
}

/// A Mega Evolution as a stage card, below the Pokémon it comes from.
class _MegaCard extends ConsumerWidget {
  const _MegaCard({required this.variety, required this.baseId, required this.current});

  final SpeciesVariety variety;
  final int baseId;
  final bool current;

  @override
  Widget build(BuildContext context, WidgetRef ref) => _StageCard(
    summary: PokemonSummary(
      id: variety.pokemonId,
      name: variety.name,
      types: ref.watch(pokemonProvider(variety.pokemonId)).value?.types ?? const [],
    ),
    phase: 0,
    current: current,
    label: context.l10n.evoMega,
    number: baseId,
  );
}

/// What triggers a Mega Evolution: its Mega Stone (Rayquaza: a move).
class _MegaConditionRow extends ConsumerWidget {
  const _MegaConditionRow({required this.formName});

  final String formName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final language = context.languageCode;
    final trigger = megaEvolutions[formName];
    final item = trigger?.item;
    final move = trigger?.move;
    final title = switch ((item, move)) {
      (final item?, _) => l10n.evoMegaHolding(
        ref.watch(itemNameProvider((item, language))).value ?? Formatters.displayName(item),
      ),
      (_, final move?) => l10n.evoMegaKnowing(
        ref.watch(moveProvider((move, language))).value?.localizedName ??
            Formatters.displayName(move),
      ),
      _ => l10n.evoMega,
    };
    const icon = Icon(Icons.auto_awesome_rounded, size: 20, color: PopColors.ink);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(color: PopColors.surface, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: item == null
                ? icon
                : CachedNetworkImage(
                    imageUrl: Sprites.item(item),
                    cacheManager: ArtworkCache.instance,
                    width: 30,
                    height: 30,
                    filterQuality: FilterQuality.none,
                    placeholder: (_, _) => icon,
                    errorWidget: (_, _, _) => icon,
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                Text(
                  l10n.evoMegaSubtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: PopColors.muted,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_downward_rounded, size: 20, color: PopColors.muted),
        ],
      ),
    );
  }
}

class _RegionalFormRow extends ConsumerWidget {
  const _RegionalFormRow({required this.variety, required this.baseName});

  final SpeciesVariety variety;
  final String baseName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final types = ref.watch(pokemonProvider(variety.pokemonId)).value?.types ?? const [];
    final region = Formatters.displayName(variety.region!);
    final name = l10n.regionalFormName(Formatters.displayName(baseName), region);

    return Material(
      color: PopColors.surface,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => PokemonDetailScreen.open(
          context,
          PokemonSummary(id: variety.pokemonId, name: variety.name, types: types),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              SizedBox(
                width: 32.0 + (types.length - 1).clamp(0, 1) * 24,
                height: 32,
                child: Stack(
                  children: [
                    for (final (index, type) in types.indexed)
                      Positioned(
                        left: index * 24.0,
                        child: TypeIcon(type: type, size: 32, ring: PopColors.surface),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                    Text(
                      types.map(l10n.typeName).join(' · '),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: PopColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
