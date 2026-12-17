import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

import 'package:pokedex/domain/pokemon_type.dart';
import 'package:pokedex/domain/sprites.dart';
import 'package:pokedex/domain/team.dart';
import 'package:pokedex/l10n/generated/app_localizations.dart';
import 'package:pokedex/presentation/l10n_extensions.dart';
import 'package:pokedex/presentation/theme/app_theme.dart';
import 'package:pokedex/presentation/widgets/pokemon_artwork.dart';

/// Pieces shared by the team screens.

extension TeamColorTone on TeamColor {
  Color get color => switch (this) {
    TeamColor.green => const Color(0xFF9BDB7A),
    TeamColor.orange => PopColors.coral,
    TeamColor.yellow => const Color(0xFFF7D02C),
    TeamColor.blue => const Color(0xFF9DBBFF),
    TeamColor.pink => const Color(0xFFFFB3C7),
  };

  /// Background of the team's card in "My teams".
  Color get softColor => switch (this) {
    TeamColor.green => const Color(0xFFDDF3CF),
    TeamColor.orange => const Color(0xFFFFE1D8),
    TeamColor.yellow => const Color(0xFFFFF1B3),
    TeamColor.blue => const Color(0xFFDCE7FF),
    TeamColor.pink => const Color(0xFFFFE3EB),
  };

  String label(AppLocalizations l10n) => switch (this) {
    TeamColor.green => l10n.colorGreen,
    TeamColor.orange => l10n.colorOrange,
    TeamColor.yellow => l10n.colorYellow,
    TeamColor.blue => l10n.colorBlue,
    TeamColor.pink => l10n.colorPink,
  };
}

/// Grey used for empty slots and for threats a pick does not cover yet.
const kSlotGrey = Color(0xFFC9C6D4);

/// A Pokémon's artwork on a circle of its main type's mid tone.
class PokemonAvatar extends StatelessWidget {
  const PokemonAvatar({
    super.key,
    required this.id,
    required this.types,
    this.size = 46,
    this.border,
    this.background,
    this.label,
  });

  final int id;
  final List<PokemonType> types;
  final double size;
  final Color? border;
  final Color? background;

  /// Accessible name; decorative when `null`.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final type = types.firstOrNull;
    final avatar = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: background ?? type?.mediumColor ?? NeutralTones.medium,
        border: border == null ? null : Border.all(color: border!, width: 3),
      ),
      child: PokemonArtwork(
        url: Sprites.officialArtwork(id),
        size: size * 0.86,
        fallbackType: type,
      ),
    );
    return Semantics(label: label, excludeSemantics: true, image: label != null, child: avatar);
  }
}

/// Dashed outline for a free slot: a circle, or a rounded box with [child].
class DashedSlot extends StatelessWidget {
  const DashedSlot.circle({super.key, required double size, this.semanticLabel})
    : width = size,
      height = size,
      radius = size / 2,
      child = null;

  const DashedSlot.box({
    super.key,
    required this.height,
    this.width,
    this.radius = 24,
    this.child,
    this.semanticLabel,
  });

  final double? width;
  final double height;
  final double radius;
  final Widget? child;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      child: CustomPaint(
        painter: _DashedRRectPainter(radius: radius),
        child: SizedBox(
          width: width,
          height: height,
          child: child == null ? null : Center(child: child),
        ),
      ),
    );
  }
}

class _DashedRRectPainter extends CustomPainter {
  _DashedRRectPainter({required this.radius});

  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = kSlotGrey
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final rect = (Offset.zero & size).deflate(1);
    final path = Path()..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
    const dash = 5.0;
    const gap = 4.0;
    for (final PathMetric metric in path.computeMetrics()) {
      for (var distance = 0.0; distance < metric.length; distance += dash + gap) {
        canvas.drawPath(metric.extractPath(distance, distance + dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedRRectPainter oldDelegate) => oldDelegate.radius != radius;
}

/// White pill with a small type-colored dot and the type's name.
class TypeDotChip extends StatelessWidget {
  const TypeDotChip({super.key, required this.type});

  final PokemonType type;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 5, 11, 5),
      decoration: BoxDecoration(color: PopColors.white, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: type.color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            context.l10n.typeName(type),
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

/// Small rounded label used on team cards, e.g. "Average 418".
class InfoPill extends StatelessWidget {
  const InfoPill({super.key, required this.text, this.leading, this.background = PopColors.white});

  final String text;
  final Widget? leading;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 28),
      padding: EdgeInsets.fromLTRB(leading == null ? 11 : 3, 2, 11, 2),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 6)],
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

/// A row of 48 px color swatches; the selected one gets a dark ring.
class ColorSwatchPicker<T> extends StatelessWidget {
  const ColorSwatchPicker({
    super.key,
    required this.values,
    required this.selected,
    required this.colorOf,
    required this.labelOf,
    required this.onChanged,
    this.size = 48,
    this.groupLabel,
  });

  final List<T> values;
  final T selected;
  final Color Function(T value) colorOf;
  final String Function(T value) labelOf;
  final ValueChanged<T> onChanged;
  final double size;
  final String? groupLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: groupLabel,
      container: true,
      child: Wrap(
        spacing: 14,
        runSpacing: 10,
        children: [
          for (final value in values)
            Semantics(
              button: true,
              selected: value == selected,
              label: labelOf(value),
              excludeSemantics: true,
              child: GestureDetector(
                onTap: () => onChanged(value),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: colorOf(value),
                    shape: BoxShape.circle,
                    border: value == selected ? Border.all(color: PopColors.ink, width: 3) : null,
                  ),
                  child: value == selected
                      ? Icon(
                          Icons.check_rounded,
                          size: size * 0.45,
                          color:
                              ThemeData.estimateBrightnessForColor(colorOf(value)) ==
                                  Brightness.dark
                              ? PopColors.white
                              : PopColors.ink,
                        )
                      : null,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
