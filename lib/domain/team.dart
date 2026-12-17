import 'package:flutter/foundation.dart';

/// Accent the user picks for a team. Stored by name, so the order can change.
enum TeamColor {
  green,
  orange,
  yellow,
  blue,
  pink;

  static TeamColor fromName(String name) =>
      values.firstWhere((color) => color.name == name, orElse: () => green);
}

/// A team of up to [maxSize] Pokémon, saved on the device.
@immutable
class Team {
  const Team({
    required this.id,
    required this.name,
    required this.color,
    required this.memberIds,
    required this.createdAt,
  });

  static const maxSize = 6;

  final int id;
  final String name;
  final TeamColor color;

  /// Pokédex numbers in slot order. No duplicates, at most [maxSize].
  final List<int> memberIds;
  final DateTime createdAt;

  int get freeSlots => maxSize - memberIds.length;

  bool get isFull => freeSlots <= 0;

  bool contains(int pokemonId) => memberIds.contains(pokemonId);

  @override
  bool operator ==(Object other) =>
      other is Team &&
      other.id == id &&
      other.name == name &&
      other.color == color &&
      listEquals(other.memberIds, memberIds) &&
      other.createdAt == createdAt;

  @override
  int get hashCode => Object.hash(id, name, color, Object.hashAll(memberIds), createdAt);

  @override
  String toString() => 'Team($id, $name, $memberIds)';
}
