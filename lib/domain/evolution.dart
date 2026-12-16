import 'package:flutter/foundation.dart';

/// What triggers an evolution, from `evolution_details.trigger`.
enum EvolutionTrigger { levelUp, useItem, trade, other }

/// The first set of requirements PokeAPI lists for one evolution step.
/// Only the fields the app explains are kept.
@immutable
class EvolutionCondition {
  const EvolutionCondition({
    required this.trigger,
    this.minLevel,
    this.item,
    this.heldItem,
    this.knownMove,
    this.needsFriendship = false,
    this.timeOfDay,
    this.needsLocation = false,
  });

  final EvolutionTrigger trigger;
  final int? minLevel;

  /// Item slug for [EvolutionTrigger.useItem], e.g. `thunder-stone`.
  final String? item;

  /// Item the Pokémon must hold (usually when traded).
  final String? heldItem;

  /// Move slug the Pokémon must know.
  final String? knownMove;
  final bool needsFriendship;

  /// `day` or `night`, when it matters.
  final String? timeOfDay;

  /// The evolution only happens at a particular place.
  final bool needsLocation;
}

/// One species in an evolution chain.
@immutable
class EvolutionNode {
  const EvolutionNode({
    required this.speciesId,
    required this.depth,
    required this.isBaby,
    this.condition,
  });

  final int speciesId;

  /// 0 for the first species of the chain.
  final int depth;
  final bool isBaby;

  /// How this species evolves from its parent; `null` for the first one.
  final EvolutionCondition? condition;
}

/// A whole evolution chain in depth-first order, so branches (Eevee) list
/// each evolution right after its parent.
@immutable
class EvolutionChain {
  const EvolutionChain(this.nodes);

  final List<EvolutionNode> nodes;

  bool get startsWithBaby => nodes.isNotEmpty && nodes.first.isBaby;

  /// Number of distinct stages, e.g. 3 for Pichu → Pikachu → Raichu.
  int get stageCount =>
      nodes.isEmpty ? 0 : nodes.map((n) => n.depth).reduce((a, b) => a > b ? a : b) + 1;

  /// The species [speciesId] evolves from, or null for the first stage.
  EvolutionNode? parentOf(int speciesId) {
    EvolutionNode? candidate;
    final ancestors = <int, EvolutionNode>{};
    for (final node in nodes) {
      ancestors[node.depth] = node;
      if (node.speciesId == speciesId) {
        candidate = node.depth == 0 ? null : ancestors[node.depth - 1];
        break;
      }
    }
    return candidate;
  }

  /// Species ids grouped by depth, for compact rows.
  List<List<int>> get stages => [
    for (var depth = 0; depth < stageCount; depth++)
      [
        for (final node in nodes)
          if (node.depth == depth) node.speciesId,
      ],
  ];

  /// The evolution stage label index: -1 for babies, 0 for the basic form,
  /// then 1, 2... Baby chains shift every later stage down by one.
  int phaseOf(EvolutionNode node) {
    if (node.isBaby) return -1;
    return node.depth - (startsWithBaby ? 1 : 0);
  }
}
