import 'package:decimal/decimal.dart';
import 'package:trading_021/core/utils/enums/app_enums.dart';

class StockTickEntity {
  final String symbol;
  final String companyName;
  final String sector;
  final Decimal previousClose;
  final Decimal ltp;
  final TickDirection direction;
  final DateTime timestamp;

  const StockTickEntity({
    required this.symbol,
    required this.companyName,
    required this.sector,
    required this.previousClose,
    required this.ltp,
    required this.direction,
    required this.timestamp,
  });

  /// Exact net price change from session baseline (`ltp - previousClose`).
  Decimal get change => ltp - previousClose;

  /// Exact percentage change (`((ltp - previousClose) / previousClose) * 100`).
  Decimal get changePercent {
    if (previousClose == Decimal.zero) return Decimal.zero;
    final ratio = (change / previousClose).toDecimal(
      scaleOnInfinitePrecision: 6,
    );
    return (ratio * Decimal.fromInt(100)).round(scale: 2);
  }

  bool get isPositive => change >= Decimal.zero;

  StockTickEntity copyWith({
    Decimal? ltp,
    TickDirection? direction,
    DateTime? timestamp,
  }) => StockTickEntity(
    symbol: symbol,
    companyName: companyName,
    sector: sector,
    previousClose: previousClose,
    ltp: ltp ?? this.ltp,
    direction: direction ?? this.direction,
    timestamp: timestamp ?? this.timestamp,
  );
}
