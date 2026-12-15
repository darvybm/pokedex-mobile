class Move {
  Move({required this.name, required this.url});

  factory Move.fromJson(Map<String, dynamic> json) {
    return Move(name: json['move']['name'] as String, url: json['move']['url'] as String);
  }
  final String name;
  final String url;

  Map<String, dynamic> toJson() {
    return {
      'move': {'name': name, 'url': url},
    };
  }
}
