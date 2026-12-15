typedef Json = Map<String, dynamic>;

/// Typed accessors for decoded JSON, so parsing code stays explicit under
/// `strict-casts` without scattering casts everywhere.
extension JsonAccess on Json {
  Json object(String key) => this[key] as Json;

  Json? objectOrNull(String key) => this[key] as Json?;

  List<Json> objects(String key) => (this[key] as List<dynamic>).cast<Json>();

  String string(String key) => this[key] as String;

  String? stringOrNull(String key) => this[key] as String?;

  int integer(String key) => this[key] as int;

  int? integerOrNull(String key) => this[key] as int?;

  bool boolean(String key) => this[key] as bool;
}

/// Extracts the trailing numeric id from a PokeAPI resource URL,
/// e.g. `https://pokeapi.co/api/v2/pokemon-species/25/` -> 25.
int idFromResourceUrl(String url) {
  final segments = Uri.parse(url).pathSegments.where((s) => s.isNotEmpty);
  return int.parse(segments.last);
}
