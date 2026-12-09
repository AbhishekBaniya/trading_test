import 'dart:convert';

import 'package:decimal/decimal.dart';
import 'package:trading_021/domain/entities/holding_entity.dart';

class HoldingModel extends HoldingEntity {
  const HoldingModel({
    required super.symbol,
    required super.companyName,
    required super.quantity,
    required super.averageCost,
  });

  factory HoldingModel.fromEntity(HoldingEntity entity) {
    return HoldingModel(
      symbol: entity.symbol,
      companyName: entity.companyName,
      quantity: entity.quantity,
      averageCost: entity.averageCost,
    );
  }

  factory HoldingModel.fromJson(Map<String, dynamic> json) {
    return HoldingModel(
      symbol: json['symbol'] as String,
      companyName: json['companyName'] as String,
      quantity: json['quantity'] as int,
      averageCost: Decimal.parse(json['averageCost'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'symbol': symbol,
      'companyName': companyName,
      'quantity': quantity,
      'averageCost': averageCost.toString(),
    };
  }

  static String encodeList(List<HoldingEntity> holdings) {
    final list = holdings
        .map((h) => HoldingModel.fromEntity(h).toJson())
        .toList();
    return jsonEncode(list);
  }

  static List<HoldingEntity> decodeList(String rawJson) {
    final decoded = jsonDecode(rawJson) as List<dynamic>;
    return decoded
        .map((e) => HoldingModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
