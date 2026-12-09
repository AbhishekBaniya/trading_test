import 'package:decimal/decimal.dart';
import 'package:trading_021/core/utils/enums/app_enums.dart';

class TradeOrderEntity {
  final String id;
  final String symbol;
  final OrderSide side;
  final int quantity;
  final Decimal executionPrice;
  final Decimal totalValue;
  final DateTime timestamp;

  const TradeOrderEntity({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.executionPrice,
    required this.totalValue,
    required this.timestamp,
  });
}
