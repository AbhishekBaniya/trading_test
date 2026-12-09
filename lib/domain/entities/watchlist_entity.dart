class WatchlistEntity {
  final String id;
  final String name;
  final List<String> symbols;

  const WatchlistEntity({
    required this.id,
    required this.name,
    required this.symbols,
  });

  WatchlistEntity copyWith({String? id, String? name, List<String>? symbols}) =>
      WatchlistEntity(
        id: id ?? this.id,
        name: name ?? this.name,
        symbols: symbols ?? List<String>.unmodifiable(this.symbols),
      );
}
