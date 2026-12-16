import 'package:flutter/material.dart';

import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/widgets/pop.dart';

/// Placeholder for sections that are designed but not built yet.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key, required this.title, this.showBack = true});

  final String title;
  final bool showBack;

  static Future<void> open(BuildContext context, String title) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => ComingSoonScreen(title: title)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            children: [
              ScreenHeader(title: title, showBack: showBack),
              const SizedBox(height: 24),
              NoticeCard(message: context.l10n.comingSoon),
            ],
          ),
        ),
      ),
    );
  }
}
