import 'package:trading_021/domain/entities/stock_tick_entity.dart';

abstract class MarketRepository {
  /// Returns the latest synchronous snapshot for all 10 supported stocks.
  Map<String, StockTickEntity> get currentSnapshot;

  /// Returns the latest tick for a single [symbol].
  StockTickEntity getLatestTick(String symbol);

  /// Stream of individual stock tick updates across the market.
  Stream<StockTickEntity> get tickStream;

  /// Current tick emission interval in milliseconds.
  int get tickIntervalMs;

  /// Whether the live mock feed is actively ticking.
  bool get isRunning;

  /// Starts or resumes the mock market feed.
  void startFeed();

  /// Pauses the mock market feed.
  void pauseFeed();

  /// Dynamically updates the tick frequency (e.g., 1000ms normal, 100ms stress test).
  void setTickInterval(int milliseconds);

  void dispose();
}
