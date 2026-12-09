import 'package:decimal/decimal.dart';
import 'package:trading_021/domain/entities/holding_entity.dart';
import 'package:trading_021/domain/entities/order_entity.dart';

abstract class TradingRepository {
  Decimal getWalletBalance();
  Future<void> saveWalletBalance(Decimal balance);

  List<HoldingEntity> getHoldings();
  Future<void> saveHoldings(List<HoldingEntity> holdings);

  List<TradeOrderEntity> getOrderHistory();
  Future<void> saveOrderHistory(List<TradeOrderEntity> orders);

  Future<void> resetAccount();
}
