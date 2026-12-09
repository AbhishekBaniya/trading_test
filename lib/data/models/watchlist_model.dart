import 'dart:convert';

import 'package:trading_021/domain/entities/watchlist_entity.dart';

class WatchlistModel extends WatchlistEntity {
  const WatchlistModel({
    required super.id,
    required super.name,
    required super.symbols,
  });

  factory WatchlistModel.fromEntity(WatchlistEntity entity) {
    return WatchlistModel(
      id: entity.id,
      name: entity.name,
      symbols: List<String>.from(entity.symbols),
    );
  }

  factory WatchlistModel.fromJson(Map<String, dynamic> json) {
    final rawSymbols = json['symbols'] as List<dynamic>? ?? <dynamic>[];
    return WatchlistModel(
      id: json['id'] as String,
      name: json['name'] as String,
      symbols: rawSymbols.map((e) => e.toString()).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{'id': id, 'name': name, 'symbols': symbols};
  }

  static String encodeList(List<WatchlistEntity> watchlists) {
    final list = watchlists
        .map((w) => WatchlistModel.fromEntity(w).toJson())
        .toList();
    return jsonEncode(list);
  }

  static List<WatchlistEntity> decodeList(String rawJson) {
    final decoded = jsonDecode(rawJson) as List<dynamic>;
    return decoded
        .map((e) => WatchlistModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
