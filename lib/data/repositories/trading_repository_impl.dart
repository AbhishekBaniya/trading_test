import 'package:decimal/decimal.dart';
import 'package:trading_021/data/datasources/local_trading_datasource.dart';
import 'package:trading_021/domain/entities/holding_entity.dart';
import 'package:trading_021/domain/entities/order_entity.dart';
import 'package:trading_021/domain/repositories/trading_repository.dart';

class TradingRepositoryImpl implements TradingRepository {
  final LocalTradingDataSource _localDataSource;

  TradingRepositoryImpl(this._localDataSource);

  @override
  Decimal getWalletBalance() => _localDataSource.getWalletBalance();

  @override
  Future<void> saveWalletBalance(Decimal balance) =>
      _localDataSource.saveWalletBalance(balance);

  @override
  List<HoldingEntity> getHoldings() => _localDataSource.getHoldings();

  @override
  Future<void> saveHoldings(List<HoldingEntity> holdings) =>
      _localDataSource.saveHoldings(holdings);

  @override
  List<TradeOrderEntity> getOrderHistory() =>
      _localDataSource.getOrderHistory();

  @override
  Future<void> saveOrderHistory(List<TradeOrderEntity> orders) =>
      _localDataSource.saveOrderHistory(orders);

  @override
  Future<void> resetAccount() => _localDataSource.resetAccount();
}
