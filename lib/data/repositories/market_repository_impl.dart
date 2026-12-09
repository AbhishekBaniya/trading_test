import 'package:trading_021/data/datasources/mock_market_feed_datasource.dart';
import 'package:trading_021/domain/entities/stock_tick_entity.dart';
import 'package:trading_021/domain/repositories/market_repository.dart';

class MarketRepositoryImpl implements MarketRepository {
  final MockMarketFeedDataSource _dataSource;

  MarketRepositoryImpl(this._dataSource);

  @override
  Map<String, StockTickEntity> get currentSnapshot =>
      _dataSource.currentSnapshot;

  @override
  StockTickEntity getLatestTick(String symbol) =>
      _dataSource.getLatestTick(symbol);

  @override
  Stream<StockTickEntity> get tickStream => _dataSource.tickStream;

  @override
  int get tickIntervalMs => _dataSource.tickIntervalMs;

  @override
  bool get isRunning => _dataSource.isRunning;

  @override
  void startFeed() => _dataSource.start();

  @override
  void pauseFeed() => _dataSource.pause();

  @override
  void setTickInterval(int milliseconds) =>
      _dataSource.setTickInterval(milliseconds);

  @override
  void dispose() => _dataSource.dispose();
}
