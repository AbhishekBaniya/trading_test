import 'dart:convert';

import 'package:decimal/decimal.dart';
import 'package:trading_021/core/utils/enums/app_enums.dart';
import 'package:trading_021/domain/entities/order_entity.dart';

class TradeOrderModel extends TradeOrderEntity {
  const TradeOrderModel({
    required super.id,
    required super.symbol,
    required super.side,
    required super.quantity,
    required super.executionPrice,
    required super.totalValue,
    required super.timestamp,
  });

  factory TradeOrderModel.fromEntity(TradeOrderEntity entity) {
    return TradeOrderModel(
      id: entity.id,
      symbol: entity.symbol,
      side: entity.side,
      quantity: entity.quantity,
      executionPrice: entity.executionPrice,
      totalValue: entity.totalValue,
      timestamp: entity.timestamp,
    );
  }

  factory TradeOrderModel.fromJson(Map<String, dynamic> json) {
    return TradeOrderModel(
      id: json['id'] as String,
      symbol: json['symbol'] as String,
      side: (json['side'] as String) == 'sell' ? OrderSide.sell : OrderSide.buy,
      quantity: json['quantity'] as int,
      executionPrice: Decimal.parse(json['executionPrice'] as String),
      totalValue: Decimal.parse(json['totalValue'] as String),
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'symbol': symbol,
      'side': side == OrderSide.sell ? 'sell' : 'buy',
      'quantity': quantity,
      'executionPrice': executionPrice.toString(),
      'totalValue': totalValue.toString(),
      'timestamp': timestamp.toIso8601String(),
    };
  }

  static String encodeList(List<TradeOrderEntity> orders) {
    final list = orders
        .map((o) => TradeOrderModel.fromEntity(o).toJson())
        .toList();
    return jsonEncode(list);
  }

  static List<TradeOrderEntity> decodeList(String rawJson) {
    final decoded = jsonDecode(rawJson) as List<dynamic>;
    return decoded
        .map((e) => TradeOrderModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
