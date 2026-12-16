import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/providers/navigation_providers.dart';
import 'package:pokedex/presentation/screens/coming_soon_screen.dart';
import 'package:pokedex/presentation/screens/home_screen.dart';
import 'package:pokedex/presentation/screens/pokedex_screen.dart';
import 'package:pokedex/presentation/screens/teams/team_screen.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';

/// The four top-level sections and the bottom bar that switches between
/// them. Each section keeps its scroll position while hidden.
class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(shellTabProvider);
    final l10n = context.l10n;

    return PopScope(
      // Android back returns to Home before leaving the app.
      canPop: tab == ShellTab.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) ref.read(shellTabProvider.notifier).select(ShellTab.home);
      },
      child: Scaffold(
        body: IndexedStack(
          index: tab.index,
          children: [
            const HomeScreen(),
            const PokedexScreen(),
            ComingSoonScreen(title: l10n.tabCollection, showBack: false),
            const TeamScreen(),
          ],
        ),
        bottomNavigationBar: _BottomBar(
          selected: tab,
          onSelected: ref.read(shellTabProvider.notifier).select,
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.selected, required this.onSelected});

  final ShellTab selected;
  final ValueChanged<ShellTab> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = {
      ShellTab.home: (Icons.home_rounded, l10n.tabHome),
      ShellTab.pokedex: (Icons.grid_view_rounded, l10n.tabPokedex),
      ShellTab.collection: (Icons.catching_pokemon, l10n.tabCollection),
      ShellTab.teams: (Icons.groups_rounded, l10n.tabTeams),
    };

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: PopColors.white,
        border: Border(top: BorderSide(color: PopColors.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
          child: Row(
            children: [
              for (final MapEntry(key: tab, value: (icon, label)) in items.entries)
                Expanded(
                  child: _BarItem(
                    icon: icon,
                    label: label,
                    selected: tab == selected,
                    onTap: () => onSelected(tab),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BarItem extends StatelessWidget {
  const _BarItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? PopColors.ink : PopColors.muted;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 36,
        child: SizedBox(
          height: 52,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                width: 56,
                height: 30,
                decoration: BoxDecoration(
                  color: selected ? PopColors.ink : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Icon(icon, size: 21, color: selected ? PopColors.white : color),
              ),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
