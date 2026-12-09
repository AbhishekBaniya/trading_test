import 'package:decimal/decimal.dart';

class PortfolioSummaryEntity {
  final Decimal totalInvested;
  final Decimal currentValue;

  const PortfolioSummaryEntity({
    required this.totalInvested,
    required this.currentValue,
  });

  factory PortfolioSummaryEntity.empty() => PortfolioSummaryEntity(
    totalInvested: Decimal.zero,
    currentValue: Decimal.zero,
  );

  Decimal get totalPnL => currentValue - totalInvested;

  Decimal get totalPnLPercent {
    if (totalInvested == Decimal.zero) return Decimal.zero;
    final ratio = (totalPnL / totalInvested).toDecimal(
      scaleOnInfinitePrecision: 6,
    );
    return (ratio * Decimal.fromInt(100)).round(scale: 2);
  }

  bool get isProfit => totalPnL >= Decimal.zero;
}
