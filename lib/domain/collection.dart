import 'package:flutter/foundation.dart';

import 'package:pokedex/domain/region.dart';

/// How far the user got with a Pokémon. Marked by hand and stored locally.
enum CollectionStatus {
  unseen,
  seen,
  caught;

  /// A caught Pokémon has been seen too.
  bool get isSeen => this != unseen;

  static CollectionStatus fromIndex(int index) =>
      index >= 0 && index < values.length ? values[index] : unseen;
}

/// Which entries a collection listing shows.
enum CollectionFilter {
  all,
  caught,
  seen,

  /// Not caught yet, seen or not.
  missing;

  bool matches(CollectionStatus status) => switch (this) {
    all => true,
    caught => status == CollectionStatus.caught,
    seen => status == CollectionStatus.seen,
    missing => status != CollectionStatus.caught,
  };
}

/// Seen and caught counts out of a total.
@immutable
class CollectionTally {
  const CollectionTally({required this.total, required this.seen, required this.caught});

  final int total;

  /// Includes the caught ones.
  final int seen;
  final int caught;

  int get missing => total - caught;

  double get caughtRatio => total == 0 ? 0 : caught / total;
}

/// The user's marks for the whole Pokédex. Ids without a mark are unseen.
@immutable
class Collection {
  const Collection(this.statuses);

  static const empty = Collection({});

  final Map<int, CollectionStatus> statuses;

  CollectionStatus statusOf(int pokemonId) => statuses[pokemonId] ?? CollectionStatus.unseen;

  /// Counts over the National Pokédex of [total] entries.
  CollectionTally tally(int total) => _count(total, (_) => true);

  CollectionTally regionTally(Region region) => _count(region.size, region.contains);

  CollectionTally _count(int total, bool Function(int id) include) {
    var seen = 0;
    var caught = 0;
    for (final MapEntry(key: id, value: status) in statuses.entries) {
      if (!include(id)) continue;
      if (status.isSeen) seen++;
      if (status == CollectionStatus.caught) caught++;
    }
    return CollectionTally(total: total, seen: seen, caught: caught);
  }
}
