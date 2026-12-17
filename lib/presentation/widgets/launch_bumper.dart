import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/presentation/formatters.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/daily_providers.dart';
import 'package:pokedex/presentation/screens/home_screen.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/app_bumper.dart';

/// Plays the launch bumper over [child] (the app, Home first) on a cold
/// start. Until the Pokémon of the day is settled, a few milliseconds, it
/// shows the bumper's first frame: the same plain yellow as the system's
/// launch screen.
class LaunchBumper extends ConsumerWidget {
  const LaunchBumper({super.key, required this.child});

  final Widget child;

  static const background = Color(0xFFF7D02C);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pick = ref.watch(dailyPickProvider).value;
    final quick = ref.watch(bumperQuickProvider).value;
    if (pick == null || quick == null) return const ColoredBox(color: background);
    final l10n = context.l10n;
    return AppBumper(
      quick: quick,
      cardKey: homeDailyCardKey,
      name: l10n.appTitle,
      featuredLabel: l10n.homeDailyTitle,
      fontFamily: AppTheme.fontFamily,
      pages: [
        for (final (i, pokemon) in bumperPokemon.indexed)
          BumperPage(id: pokemon.id, art: bumperArt(pokemon.id), color: kBumperColors[i]),
      ],
      featured: BumperPage(
        id: pick.pokemon.id,
        art: pick.art,
        color: pick.pokemon.types.firstOrNull?.mediumColor ?? NeutralTones.medium,
      ),
      featuredName: Formatters.displayName(pick.pokemon.name),
      onFinished: () => ref.read(dailyPrefetchProvider),
      child: child,
    );
  }
}
