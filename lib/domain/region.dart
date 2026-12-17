/// The nine main-series regions, each with the National Pokédex range of the
/// generation that introduced it.
enum Region {
  kanto(1, 151, starters: [1, 4, 7], legendaries: [144, 145, 146, 150]),
  johto(152, 251, starters: [152, 155, 158], legendaries: [250, 249]),
  hoenn(252, 386, starters: [252, 255, 258], legendaries: [383, 382, 384]),
  sinnoh(387, 493, starters: [387, 390, 393], legendaries: [483, 484, 487]),
  unova(494, 649, starters: [495, 498, 501], legendaries: [643, 644, 646]),
  kalos(650, 721, starters: [650, 653, 656], legendaries: [716, 717, 718]),
  alola(722, 809, starters: [722, 725, 728], legendaries: [791, 792, 800]),
  galar(810, 905, starters: [810, 813, 816], legendaries: [888, 889]),
  paldea(906, 1025, starters: [906, 909, 912], legendaries: [1007, 1008]);

  const Region(this.firstId, this.lastId, {required this.starters, required this.legendaries});

  final int firstId;
  final int lastId;

  /// Pokédex numbers of the three starters, Grass, Fire, Water.
  final List<int> starters;

  /// Box legendaries and other headline legendaries of the generation.
  final List<int> legendaries;

  /// 1 for Kanto, 9 for Paldea.
  int get generation => index + 1;

  int get size => lastId - firstId + 1;

  bool contains(int pokemonId) => pokemonId >= firstId && pokemonId <= lastId;

  /// The region that introduced [pokemonId], or `null` for ids past Paldea.
  static Region? of(int pokemonId) {
    for (final region in values) {
      if (region.contains(pokemonId)) return region;
    }
    return null;
  }
}
