import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/domain/pokemon_query.dart';
import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/domain/pokemon_type.dart';
import 'package:pokedex/domain/sprites.dart';
import 'package:pokedex/presentation/formatters.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/data_providers.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/presentation/screens/gallery_screen.dart';
import 'package:pokedex/presentation/screens/pokemon_list_screen.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/pokemon_artwork.dart';
import 'package:pokedex/presentation/widgets/pokemon_search_box.dart';
import 'package:pokedex/presentation/widgets/pop.dart';

/// Entry to the gallery: search, the artwork of the day, normal versus
/// shiny, regional forms and a way in by type.
class GalleryHomeScreen extends ConsumerWidget {
  const GalleryHomeScreen({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => const GalleryHomeScreen()));

  /// Pokémon whose shiny colours change the most.
  static const _shinyIds = [6, 130, 94, 384, 197, 448, 445, 282, 149, 25];

  /// One form per region: Alola, Galar, Hisui and Paldea.
  static const _formIds = [10100, 10103, 10161, 10165, 10229, 10233, 10253];

  /// A well-known Pokémon to illustrate each type.
  static const _typeFaces = {
    PokemonType.normal: 143,
    PokemonType.fire: 6,
    PokemonType.water: 658,
    PokemonType.grass: 3,
    PokemonType.electric: 25,
    PokemonType.ice: 131,
    PokemonType.fighting: 448,
    PokemonType.poison: 24,
    PokemonType.ground: 383,
    PokemonType.flying: 18,
    PokemonType.psychic: 150,
    PokemonType.bug: 123,
    PokemonType.rock: 248,
    PokemonType.ghost: 94,
    PokemonType.dragon: 149,
    PokemonType.dark: 197,
    PokemonType.steel: 376,
    PokemonType.fairy: 700,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final featured = ref.watch(galleryFeaturedProvider).value;
    final shinies =
        ref.watch(pokemonSummariesProvider(const PokemonIds(_shinyIds))).value ??
        const <PokemonSummary>[];
    final forms =
        ref.watch(pokemonSummariesProvider(const PokemonIds(_formIds))).value ??
        const <PokemonSummary>[];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.only(top: 12, bottom: 32),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ScreenHeader(title: l10n.galleryTitle, subtitle: l10n.galleryHomeSubtitle),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: PokemonSearchBox(
                hint: l10n.gallerySearchHint,
                onSelected: (pokemon) => GalleryScreen.open(context, pokemon),
              ),
            ),
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SizedBox(
                height: 300,
                child: featured == null
                    ? const DecoratedBox(
                        decoration: BoxDecoration(
                          color: PopColors.surface,
                          borderRadius: BorderRadius.all(Radius.circular(36)),
                        ),
                      )
                    : _FeaturedCard(pokemon: featured),
              ),
            ),
            if (shinies.isNotEmpty) ...[
              _Heading(title: l10n.galleryNormalOrShiny),
              SizedBox(
                height: 170,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: shinies.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, i) => _ShinyCard(pokemon: shinies[i]),
                ),
              ),
            ],
            if (forms.isNotEmpty) ...[
              _Heading(title: l10n.regionalForms),
              SizedBox(
                height: 150,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: forms.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, i) => _FormCard(pokemon: forms[i]),
                ),
              ),
            ],
            _Heading(title: l10n.galleryByType),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.55,
                children: [
                  for (final MapEntry(key: type, value: id) in _typeFaces.entries)
                    _TypeCard(type: type, faceId: id),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
    child: SectionTitle(title: title, fontSize: 19),
  );
}

class _FeaturedCard extends ConsumerWidget {
  const _FeaturedCard({required this.pokemon});

  final PokemonSummary pokemon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final type = pokemon.types.firstOrNull;
    final name = Formatters.displayName(pokemon.name);
    final images = ref.watch(pokemonProvider(pokemon.id)).value?.gallery.length;
    final background = Color.lerp(type?.color ?? NeutralTones.color, PopColors.ink, 0.62)!;
    final tint = type?.mediumColor ?? NeutralTones.medium;

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(36),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => GalleryScreen.open(context, pokemon),
        child: Semantics(
          button: true,
          label: '${l10n.galleryFeatured}: $name',
          excludeSemantics: true,
          child: Stack(
            children: [
              Positioned(
                right: -70,
                top: -60,
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: tint.withValues(alpha: 0.18),
                  ),
                ),
              ),
              Positioned(
                right: 40,
                top: 70,
                child: Container(
                  width: 170,
                  height: 170,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: tint.withValues(alpha: 0.14), width: 16),
                  ),
                ),
              ),
              Positioned(
                right: -16,
                bottom: -14,
                child: PokemonArtwork(url: pokemon.artworkUrl, size: 260, fallbackType: type),
              ),
              Positioned(
                left: 20,
                top: 20,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: PopColors.white,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    l10n.galleryFeatured,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              Positioned(
                left: 20,
                bottom: 22,
                width: 160,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      images == null
                          ? Formatters.pokedexNumber(pokemon.id)
                          : '${Formatters.pokedexNumber(pokemon.id)} · ${l10n.galleryImageCount(images)}',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: tint),
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        name,
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.6,
                          height: 1,
                          color: PopColors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Text(
                          l10n.galleryOpen,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFFFFE08A),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.arrow_forward_rounded, size: 16, color: Color(0xFFFFE08A)),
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

/// Normal artwork on the left half, shiny on the right.
class _ShinyCard extends StatelessWidget {
  const _ShinyCard({required this.pokemon});

  final PokemonSummary pokemon;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final type = pokemon.types.firstOrNull;
    final name = Formatters.displayName(pokemon.name);
    return SizedBox(
      width: 230,
      child: Material(
        borderRadius: BorderRadius.circular(28),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => GalleryScreen.open(context, pokemon),
          child: Semantics(
            button: true,
            label: '$name, ${l10n.galleryShiny}',
            excludeSemantics: true,
            child: Stack(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: ColoredBox(
                        color: type?.mediumColor ?? NeutralTones.medium,
                        child: const SizedBox.expand(),
                      ),
                    ),
                    const Expanded(
                      child: ColoredBox(color: PopColors.body, child: SizedBox.expand()),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: Transform.translate(
                        offset: const Offset(14, 0),
                        child: PokemonArtwork(url: pokemon.artworkUrl, size: 130),
                      ),
                    ),
                    Expanded(
                      child: Transform.translate(
                        offset: const Offset(-14, 0),
                        child: PokemonArtwork(
                          url: Sprites.officialArtworkShiny(pokemon.id),
                          size: 130,
                        ),
                      ),
                    ),
                  ],
                ),
                Positioned(left: 12, bottom: 12, child: _Chip(text: name)),
                Positioned(
                  right: 12,
                  top: 12,
                  child: _Chip(text: l10n.galleryShiny, color: const Color(0xFFFFE08A)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.text, this.color = PopColors.white});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(999)),
    child: Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
  );
}

class _FormCard extends StatelessWidget {
  const _FormCard({required this.pokemon});

  final PokemonSummary pokemon;

  static const _regions = ['alola', 'galar', 'hisui', 'paldea'];

  @override
  Widget build(BuildContext context) {
    final type = pokemon.types.firstOrNull;
    final region = _regions.where((r) => pokemon.name.contains('-$r')).firstOrNull;
    final base = region == null ? pokemon.name : pokemon.name.split('-$region').first;
    final name = Formatters.displayName(base);
    final regionLabel = region == null ? '' : Formatters.displayName(region);

    return SizedBox(
      width: 112,
      child: Material(
        color: type?.mediumColor ?? NeutralTones.medium,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => GalleryScreen.open(context, pokemon),
          child: Semantics(
            button: true,
            label: context.l10n.regionalFormName(name, regionLabel),
            excludeSemantics: true,
            child: Stack(
              children: [
                const Positioned(right: -24, top: -24, child: DecorCircle(size: 90, opacity: 0.4)),
                Positioned(
                  left: 8,
                  top: 4,
                  child: PokemonArtwork(url: pokemon.artworkUrl, size: 90, fallbackType: type),
                ),
                Positioned(
                  left: 10,
                  right: 10,
                  bottom: 10,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                      ),
                      Text(
                        regionLabel,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: PopColors.body,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TypeCard extends ConsumerWidget {
  const _TypeCard({required this.type, required this.faceId});

  final PokemonType type;
  final int faceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final name = l10n.typeName(type);
    return Material(
      color: type.color,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openType(context, ref),
        child: Semantics(
          button: true,
          label: name,
          excludeSemantics: true,
          child: Stack(
            children: [
              const Positioned(right: -20, bottom: -20, child: DecorCircle(size: 96)),
              Positioned(
                right: 0,
                top: 4,
                bottom: 0,
                child: PokemonArtwork(url: Sprites.officialArtwork(faceId), size: 96),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  name,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: type.onColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openType(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    await ref.read(catalogProvider.future);
    final matches = await ref
        .read(pokemonRepositoryProvider)
        .page(PokemonQuery(type: type), limit: 2000, offset: 0);
    if (!context.mounted) return;
    await PokemonListScreen.open(
      context,
      title: l10n.typeName(type),
      subtitle: l10n.galleryPickHint,
      ids: [for (final p in matches) p.id],
      onPick: GalleryScreen.open,
    );
  }
}
