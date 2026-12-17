import 'package:flutter/foundation.dart';

import 'package:pokedex/domain/pokemon.dart';

/// The natures worth suggesting: each raises one stat by 10 % and lowers another.
enum Nature {
  adamant(raised: StatKind.attack, lowered: StatKind.specialAttack),
  brave(raised: StatKind.attack, lowered: StatKind.speed),
  jolly(raised: StatKind.speed, lowered: StatKind.specialAttack),
  modest(raised: StatKind.specialAttack, lowered: StatKind.attack),
  quiet(raised: StatKind.specialAttack, lowered: StatKind.speed),
  timid(raised: StatKind.speed, lowered: StatKind.attack);

  const Nature({required this.raised, required this.lowered});

  final StatKind raised;
  final StatKind lowered;
}

/// Why a nature is suggested; the presentation layer turns it into text.
enum NatureReason {
  fastPhysical,
  fastSpecial,
  strongPhysical,
  strongSpecial,
  slowPhysical,
  slowSpecial,
}

@immutable
class NatureSuggestion {
  const NatureSuggestion(this.nature, this.reason);

  final Nature nature;
  final NatureReason reason;
}

/// Suggests natures from base stats with simple, explainable rules:
/// favour the stronger attacking stat, lower the unused one, and trade
/// speed away only when the Pokémon is slow anyway.
abstract final class NatureAdvisor {
  /// Below this base Speed a Pokémon rarely outspeeds anything.
  static const slowSpeed = 60;

  /// Attack and Special Attack this close count as a mixed attacker.
  static const mixedMargin = 10;

  static List<NatureSuggestion> suggest(List<PokemonStat> stats) {
    int base(StatKind kind) => stats
        .firstWhere((s) => s.kind == kind, orElse: () => PokemonStat(kind: kind, baseValue: 0))
        .baseValue;

    final attack = base(StatKind.attack);
    final specialAttack = base(StatKind.specialAttack);
    final physical = attack >= specialAttack;
    final mixed = (attack - specialAttack).abs() <= mixedMargin;
    final slow = base(StatKind.speed) < slowSpeed;

    NatureSuggestion fast({required bool physical}) => physical
        ? const NatureSuggestion(Nature.jolly, NatureReason.fastPhysical)
        : const NatureSuggestion(Nature.timid, NatureReason.fastSpecial);
    NatureSuggestion strong({required bool physical}) => physical
        ? const NatureSuggestion(Nature.adamant, NatureReason.strongPhysical)
        : const NatureSuggestion(Nature.modest, NatureReason.strongSpecial);
    NatureSuggestion slowNature({required bool physical}) => physical
        ? const NatureSuggestion(Nature.brave, NatureReason.slowPhysical)
        : const NatureSuggestion(Nature.quiet, NatureReason.slowSpecial);

    return [
      if (slow) ...[
        strong(physical: physical),
        slowNature(physical: physical),
        if (mixed) strong(physical: !physical),
      ] else ...[
        fast(physical: physical),
        strong(physical: physical),
        if (mixed) fast(physical: !physical),
      ],
    ];
  }
}
