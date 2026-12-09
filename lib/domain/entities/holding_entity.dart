import 'package:decimal/decimal.dart';

class HoldingEntity {
  final String symbol;
  final String companyName;
  final int quantity;
  final Decimal averageCost;

  const HoldingEntity({
    required this.symbol,
    required this.companyName,
    required this.quantity,
    required this.averageCost,
  });

  /// Exact invested capital (`quantity * averageCost`).
  Decimal get investedValue =>
      (averageCost * Decimal.fromInt(quantity)).round(scale: 2);

  /// Exact current market value at [ltp] (`quantity * ltp`).
  Decimal currentValue(Decimal ltp) =>
      (ltp * Decimal.fromInt(quantity)).round(scale: 2);

  /// Exact unrealized P&L in ₹ (`currentValue(ltp) - investedValue`).
  Decimal unrealizedPnL(Decimal ltp) => currentValue(ltp) - investedValue;

  /// Exact unrealized P&L percentage (`(unrealizedPnL / investedValue) * 100`).
  Decimal unrealizedPnLPercent(Decimal ltp) {
    final invested = investedValue;
    if (invested == Decimal.zero) return Decimal.zero;
    final ratio = (unrealizedPnL(ltp) / invested).toDecimal(
      scaleOnInfinitePrecision: 6,
    );
    return (ratio * Decimal.fromInt(100)).round(scale: 2);
  }

  /// Recalculates weighted average cost after buying [addedQty] shares at [buyPrice].
  HoldingEntity addShares({required int addedQty, required Decimal buyPrice}) {
    final totalQty = quantity + addedQty;
    final oldCostTotal = averageCost * Decimal.fromInt(quantity);
    final newCostTotal = buyPrice * Decimal.fromInt(addedQty);
    final combinedCost = oldCostTotal + newCostTotal;
    final newAvg = (combinedCost / Decimal.fromInt(totalQty))
        .toDecimal(scaleOnInfinitePrecision: 6)
        .round(scale: 2);

    return HoldingEntity(
      symbol: symbol,
      companyName: companyName,
      quantity: totalQty,
      averageCost: newAvg,
    );
  }

  HoldingEntity copyWith({int? quantity, Decimal? averageCost}) =>
      HoldingEntity(
        symbol: symbol,
        companyName: companyName,
        quantity: quantity ?? this.quantity,
        averageCost: averageCost ?? this.averageCost,
      );
}
