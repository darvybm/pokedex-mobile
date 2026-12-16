import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/domain/pokemon.dart';
import 'package:pokedex/domain/pokemon_summary.dart';
import 'package:pokedex/presentation/formatters.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/pokemon_providers.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/pokemon_artwork.dart';
import 'package:pokedex/presentation/widgets/pop.dart';
import 'package:pokedex/presentation/widgets/state_views.dart';

/// Every artwork variant of a Pokémon: a large swipeable view, a source
/// filter and thumbnails.
class GalleryScreen extends ConsumerStatefulWidget {
  const GalleryScreen({super.key, required this.summary});

  final PokemonSummary summary;

  static Future<void> open(BuildContext context, PokemonSummary summary) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => GalleryScreen(summary: summary)));

  @override
  ConsumerState<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends ConsumerState<GalleryScreen> {
  GallerySource? _source;
  int _index = 0;
  final _pages = PageController();

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _select(int index) {
    setState(() => _index = index);
    _pages.animateToPage(
      index,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final provider = pokemonProvider(widget.summary.id);
    final name = Formatters.displayName(widget.summary.name);

    return Scaffold(
      body: SafeArea(
        child: ref
            .watch(provider)
            .when(
              loading: () => const LoadingView(),
              error: (error, _) => ErrorView(error: error, onRetry: () => ref.invalidate(provider)),
              data: (pokemon) {
                final images = [
                  for (final image in pokemon.gallery)
                    if (_source == null || image.source == _source) image,
                ];
                final sources = {for (final image in pokemon.gallery) image.source};
                final index = images.isEmpty ? 0 : _index.clamp(0, images.length - 1);
                final type = pokemon.types.firstOrNull;

                return ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  children: [
                    ScreenHeader(
                      title: l10n.galleryTitle,
                      subtitle: l10n.galleryCount(name, pokemon.gallery.length),
                    ),
                    const SizedBox(height: 18),
                    if (images.isEmpty)
                      NoticeCard(message: l10n.galleryEmpty)
                    else
                      _Stage(
                        images: images,
                        index: index,
                        controller: _pages,
                        color: type?.color ?? NeutralTones.color,
                        onPageChanged: (page) => setState(() => _index = page),
                        name: name,
                      ),
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        PopChip(
                          label: l10n.filterAll,
                          selected: _source == null,
                          height: 40,
                          onTap: () => setState(() {
                            _source = null;
                            _index = 0;
                          }),
                        ),
                        for (final source in GallerySource.values)
                          if (sources.contains(source))
                            PopChip(
                              label: l10n.gallerySource(source),
                              selected: _source == source,
                              height: 40,
                              onTap: () => setState(() {
                                _source = source;
                                _index = 0;
                                if (_pages.hasClients) _pages.jumpToPage(0);
                              }),
                            ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    GridView.count(
                      crossAxisCount: 3,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      childAspectRatio: 0.98,
                      children: [
                        for (final (i, image) in images.indexed)
                          _Thumbnail(
                            image: image,
                            selected: i == index,
                            color: type?.softColor ?? PopColors.surface,
                            onTap: () => _select(i),
                          ),
                      ],
                    ),
                  ],
                );
              },
            ),
      ),
    );
  }
}

class _Stage extends StatelessWidget {
  const _Stage({
    required this.images,
    required this.index,
    required this.controller,
    required this.color,
    required this.onPageChanged,
    required this.name,
  });

  final List<GalleryImage> images;
  final int index;
  final PageController controller;
  final Color color;
  final ValueChanged<int> onPageChanged;
  final String name;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final current = images[index];
    return Container(
      height: 380,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(36)),
      child: Stack(
        alignment: Alignment.center,
        children: [
          const DecorCircle(size: 300),
          const Positioned(
            left: -40,
            bottom: -50,
            child: DecorCircle(size: 160, opacity: 0.25, ringWidth: 18),
          ),
          PageView.builder(
            controller: controller,
            itemCount: images.length,
            onPageChanged: onPageChanged,
            itemBuilder: (context, i) => Padding(
              padding: const EdgeInsets.all(50),
              child: PokemonArtwork(
                url: images[i].url,
                semanticLabel: '$name, ${l10n.galleryVariant(images[i])}',
              ),
            ),
          ),
          Positioned(left: 16, top: 16, child: _Label(text: l10n.galleryVariant(current))),
          Positioned(
            right: 16,
            top: 16,
            child: _Label(text: '${index + 1} / ${images.length}', dark: true),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label({required this.text, this.dark = false});

  final String text;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: dark ? PopColors.ink.withValues(alpha: 0.85) : PopColors.white,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: dark ? PopColors.white : PopColors.ink,
        ),
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({
    required this.image,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final GalleryImage image;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = context.l10n.galleryVariant(image);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: selected ? color : PopColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: selected ? const BorderSide(color: PopColors.ink, width: 3) : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                Expanded(child: PokemonArtwork(url: image.url)),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: PopColors.body,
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
