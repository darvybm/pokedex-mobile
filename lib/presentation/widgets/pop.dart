import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:pokedex/domain/pokemon_type.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';

/// Building blocks of the "Pop" design shared by every screen.

/// The type's white glyph on a circle of the type color.
class TypeIcon extends StatelessWidget {
  const TypeIcon({
    super.key,
    required this.type,
    this.size = 22,
    this.ring,
    this.label,
    this.color,
  });

  final PokemonType type;
  final double size;

  /// Replaces the type color, e.g. grey for a type that is not covered yet.
  final Color? color;

  /// Optional outline, used when icons overlap a colored card.
  final Color? ring;

  /// Accessible name; when `null` the icon is decorative.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final glyph = SvgPicture.asset(
      'assets/images/types/${type.name}.svg',
      width: size * 0.55,
      height: size * 0.55,
    );
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color ?? type.color,
          shape: BoxShape.circle,
          border: ring == null ? null : Border.all(color: ring!, width: 2),
        ),
        child: glyph,
      ),
    );
  }
}

/// Pill with the type icon and its name.
class TypeBadge extends StatelessWidget {
  const TypeBadge({
    super.key,
    required this.type,
    this.background = PopColors.glass,
    this.iconSize = 22,
    this.fontSize = 13,
  });

  final PokemonType type;
  final Color background;
  final double iconSize;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(3, 3, 11, 3),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          TypeIcon(type: type, size: iconSize),
          const SizedBox(width: 6),
          Text(
            context.l10n.typeName(type),
            style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w700, color: PopColors.ink),
          ),
        ],
      ),
    );
  }
}

/// A translucent circle used to decorate colored cards.
class DecorCircle extends StatelessWidget {
  const DecorCircle({super.key, required this.size, this.opacity = 0.3, this.ringWidth});

  final double size;
  final double opacity;

  /// When set, draws a ring instead of a filled disc.
  final double? ringWidth;

  @override
  Widget build(BuildContext context) {
    final color = PopColors.white.withValues(alpha: opacity);
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: ringWidth == null ? color : null,
          border: ringWidth == null ? null : Border.all(color: color, width: ringWidth!),
        ),
      ),
    );
  }
}

/// 44 px circular icon button.
class RoundButton extends StatelessWidget {
  const RoundButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.background = PopColors.surface,
    this.foreground = PopColors.ink,
    this.size = 44,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color background;
  final Color foreground;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        excludeSemantics: true,
        child: Material(
          color: background,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: SizedBox.square(
              dimension: size,
              child: Icon(icon, color: foreground, size: size * 0.48),
            ),
          ),
        ),
      ),
    );
  }
}

/// The dark round back button used at the top of pushed screens.
class PopBackButton extends StatelessWidget {
  const PopBackButton({super.key, this.dark = true});

  final bool dark;

  @override
  Widget build(BuildContext context) => RoundButton(
    icon: Icons.chevron_left_rounded,
    tooltip: MaterialLocalizations.of(context).backButtonTooltip,
    background: dark ? PopColors.ink : PopColors.surface,
    foreground: dark ? PopColors.white : PopColors.ink,
    onPressed: () => Navigator.of(context).maybePop(),
  );
}

/// Back button, title and subtitle, as at the top of most screens.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.showBack = true,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (showBack) ...[const PopBackButton(), const SizedBox(width: 12)],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: showBack ? 24 : 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                    height: 1.1,
                  ),
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: PopColors.muted,
                  ),
                ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// Rounded panel with a title, an optional subtitle and content.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.children,
    this.color = PopColors.surface,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(28)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(title: title, subtitle: subtitle),
          for (final child in children) ...[const SizedBox(height: 12), child],
        ],
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle({super.key, required this.title, this.subtitle, this.fontSize = 18});

  final String title;
  final String? subtitle;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w800, height: 1.25),
          ),
        ),
        if (subtitle != null)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              subtitle!,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                height: 1.4,
                color: PopColors.subtle,
              ),
            ),
          ),
      ],
    );
  }
}

enum Tone { good, bad, neutral, none }

/// Small rounded tag such as `×2` or `25 %`, colored by meaning.
class ToneTag extends StatelessWidget {
  const ToneTag({super.key, required this.text, required this.tone, this.minWidth = 44});

  final String text;
  final Tone tone;
  final double minWidth;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (tone) {
      Tone.good => (PopColors.goodBackground, PopColors.goodForeground),
      Tone.bad => (PopColors.badBackground, PopColors.badForeground),
      Tone.neutral => (PopColors.lineStrong, PopColors.body),
      Tone.none => (PopColors.white, PopColors.ink),
    };
    return Container(
      constraints: BoxConstraints(minWidth: minWidth, minHeight: 30),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      alignment: Alignment.center,
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(10)),
      child: Text(
        text,
        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: foreground),
      ),
    );
  }
}

/// Selectable pill, dark when selected.
class PopChip extends StatelessWidget {
  const PopChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.leading,
    this.background = PopColors.surface,
    this.height = 44,
    this.fontSize = 14,
    this.dense = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget? leading;
  final Color background;
  final double height;
  final double fontSize;

  /// Tighter padding, and the label shrinks instead of overflowing when the
  /// chip is squeezed (used by [PillTabs]).
  final bool dense;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? PopColors.ink : background,
        borderRadius: BorderRadius.circular(999),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: height,
            padding: dense
                ? const EdgeInsets.symmetric(horizontal: 8)
                : EdgeInsets.fromLTRB(leading == null ? 16 : 6, 0, 14, 0),
            alignment: Alignment.center,
            child: dense
                ? FittedBox(fit: BoxFit.scaleDown, child: _label())
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (leading != null) ...[leading!, const SizedBox(width: 7)],
                      _label(),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _label() => Text(
    label,
    maxLines: 1,
    style: TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w700,
      color: selected ? PopColors.white : PopColors.ink,
    ),
  );
}

/// Horizontal "All" plus one chip per type.
class TypeFilterBar extends StatelessWidget {
  const TypeFilterBar({super.key, required this.selected, required this.onChanged});

  final PokemonType? selected;
  final ValueChanged<PokemonType?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          PopChip(label: l10n.filterAll, selected: selected == null, onTap: () => onChanged(null)),
          for (final type in PokemonType.values) ...[
            const SizedBox(width: 8),
            PopChip(
              label: l10n.typeName(type),
              selected: selected == type,
              background: type.softColor,
              leading: TypeIcon(type: type, size: 32),
              onTap: () => onChanged(selected == type ? null : type),
            ),
          ],
        ],
      ),
    );
  }
}

/// Pills that switch between the sections of a screen.
class PillTabs extends StatelessWidget {
  const PillTabs({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelected,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    // Each tab gets room in proportion to its label, so short labels
    // ("Dónde") leave space for long ones ("Movimientos") on narrow phones.
    return Row(
      children: [
        for (final (index, label) in labels.indexed) ...[
          if (index > 0) const SizedBox(width: 4),
          Expanded(
            flex: label.length + 4,
            child: PopChip(
              label: label,
              selected: index == selected,
              height: 40,
              fontSize: 13,
              dense: true,
              onTap: () => onSelected(index),
            ),
          ),
        ],
      ],
    );
  }
}

/// Full-width call to action: dark, or light grey with [light]. Greyed out
/// while [onPressed] is `null`.
class PopButton extends StatelessWidget {
  const PopButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.light = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool light;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final (background, foreground) = switch ((enabled, light)) {
      (false, _) => (PopColors.line, PopColors.muted),
      (true, true) => (PopColors.surface, PopColors.ink),
      (true, false) => (PopColors.ink, PopColors.white),
    };
    return Semantics(
      button: true,
      enabled: enabled,
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(999),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, color: foreground, size: 20),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: foreground),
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

/// Grey card with a message and an optional action, for empty and error
/// states.
class NoticeCard extends StatelessWidget {
  const NoticeCard({super.key, required this.message, this.actionLabel, this.onAction});

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
      decoration: BoxDecoration(color: PopColors.surface, borderRadius: BorderRadius.circular(28)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, height: 1.4),
          ),
          if (actionLabel != null) ...[
            const SizedBox(height: 12),
            Material(
              color: PopColors.ink,
              borderRadius: BorderRadius.circular(999),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onAction,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  child: Text(
                    actionLabel!,
                    style: const TextStyle(
                      color: PopColors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Small grey tile with a label over a large value, e.g. a base stat.
class ValueTile extends StatelessWidget {
  const ValueTile({
    super.key,
    required this.label,
    required this.value,
    this.color = PopColors.surface,
    this.progress,
    this.valueSize = 20,
  });

  final String label;
  final String value;
  final Color color;

  /// When set, draws a bar under the value (0–1).
  final double? progress;
  final double valueSize;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$label: $value',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: PopColors.subtle,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(fontSize: valueSize, fontWeight: FontWeight.w800, height: 1.1),
            ),
            if (progress != null) ...[
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: progress!.clamp(0, 1),
                  minHeight: 6,
                  backgroundColor: PopColors.line,
                  color: PopColors.ink,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
