import 'dart:async';
import 'dart:math';

import 'package:decimal/decimal.dart';
import 'package:trading_021/core/constants/app_constants.dart';
import 'package:trading_021/core/utils/enums/app_enums.dart';
import 'package:trading_021/domain/entities/stock_tick_entity.dart';

/// Single source of truth for real-time simulated NSE stock ticks.
/// Emits realistic paise-quantized ticks across all 10 stocks at configurable intervals.
class MockMarketFeedDataSource {
  final Random _random;
  final Map<String, StockTickEntity> _latestTicks = <String, StockTickEntity>{};
  final StreamController<StockTickEntity> _controller =
      StreamController<StockTickEntity>.broadcast();

  Timer? _timer;
  int _tickIntervalMs;
  bool _isRunning = false;
  int _roundRobinIndex = 0;

  MockMarketFeedDataSource({
    int initialIntervalMs = AppConstants.defaultTickIntervalMs,
    Random? random,
  }) : _tickIntervalMs = initialIntervalMs,
       _random = random ?? Random() {
    _seedInitialPrices();
  }

  void _seedInitialPrices() {
    final now = DateTime.now();
    for (final seed in AppConstants.supportedStocks) {
      _latestTicks[seed.symbol] = StockTickEntity(
        symbol: seed.symbol,
        companyName: seed.companyName,
        sector: seed.sector,
        previousClose: seed.initialPrice,
        ltp: seed.initialPrice,
        direction: TickDirection.neutral,
        timestamp: now,
      );
    }
  }

  Map<String, StockTickEntity> get currentSnapshot =>
      Map<String, StockTickEntity>.unmodifiable(_latestTicks);

  StockTickEntity getLatestTick(String symbol) {
    final tick = _latestTicks[symbol];
    if (tick == null) {
      throw ArgumentError('Unsupported stock symbol: $symbol');
    }
    return tick;
  }

  Stream<StockTickEntity> get tickStream => _controller.stream;

  int get tickIntervalMs => _tickIntervalMs;

  bool get isRunning => _isRunning;

  void start() {
    if (_isRunning) return;
    _isRunning = true;
    _scheduleTimer();
  }

  void pause() {
    _isRunning = false;
    _timer?.cancel();
    _timer = null;
  }

  void setTickInterval(int milliseconds) {
    final clamped = milliseconds.clamp(20, 10000);
    if (_tickIntervalMs == clamped) return;
    _tickIntervalMs = clamped;
    if (_isRunning) {
      _timer?.cancel();
      _scheduleTimer();
    }
  }

  /// Schedules timer so that each stock receives approximately 1 tick per [_tickIntervalMs].
  /// For 10 stocks: if [_tickIntervalMs] = 100ms, timer fires every 10ms updating 1 stock per cycle
  /// (10 ticks/sec/stock = 100 ticks/sec overall) without batch-spiking a single frame.
  void _scheduleTimer() {
    final stockCount = AppConstants.supportedStocks.length;
    final perTickMs = (_tickIntervalMs / stockCount).round().clamp(5, 2000);

    _timer = Timer.periodic(Duration(milliseconds: perTickMs), (_) {
      if (!_isRunning || _controller.isClosed) return;
      _emitNextTick();
    });
  }

  void _emitNextTick() {
    final stocks = AppConstants.supportedStocks;
    final seed = stocks[_roundRobinIndex % stocks.length];
    _roundRobinIndex = (_roundRobinIndex + 1) % stocks.length;

    final current = _latestTicks[seed.symbol]!;
    final updated = _computeNextTick(current);
    _latestTicks[seed.symbol] = updated;
    _controller.add(updated);
  }

  /// Manually triggers a deterministic or random tick for a specific symbol (useful for tests).
  StockTickEntity emitManualTick(String symbol, {Decimal? overridePrice}) {
    final current = getLatestTick(symbol);
    final updated = overridePrice != null
        ? current.copyWith(
            ltp: overridePrice.round(scale: 2),
            direction: overridePrice > current.ltp
                ? TickDirection.up
                : (overridePrice < current.ltp
                      ? TickDirection.down
                      : TickDirection.neutral),
            timestamp: DateTime.now(),
          )
        : _computeNextTick(current);

    _latestTicks[symbol] = updated;
    if (!_controller.isClosed) {
      _controller.add(updated);
    }
    return updated;
  }

  StockTickEntity _computeNextTick(StockTickEntity current) {
    // Realistic NSE tick movement between -0.35% and +0.35%, quantized to ₹0.05 paise
    final pctMove = (_random.nextDouble() * 0.007) - 0.0035;
    final currentDouble = current.ltp.toDouble();
    double rawNext = currentDouble * (1.0 + pctMove);

    // Keep within +/- 15% circuit breaker band of previousClose
    final minBound = current.previousClose.toDouble() * 0.85;
    final maxBound = current.previousClose.toDouble() * 1.15;
    rawNext = rawNext.clamp(minBound, maxBound);

    // Quantize to nearest 0.05 INR (5 paise)
    final quantizedPaise = (rawNext * 20).round() * 5;
    final nextLtp = (Decimal.fromInt(quantizedPaise) / Decimal.fromInt(100))
        .toDecimal(scaleOnInfinitePrecision: 2)
        .round(scale: 2);

    TickDirection dir;
    if (nextLtp > current.ltp) {
      dir = TickDirection.up;
    } else if (nextLtp < current.ltp) {
      dir = TickDirection.down;
    } else {
      // Ensure visible movement on tick by nudging ±0.05
      final nudge = _random.nextBool()
          ? Decimal.parse('0.05')
          : Decimal.parse('-0.05');
      final nudgedLtp = (current.ltp + nudge).round(scale: 2);
      dir = nudge > Decimal.zero ? TickDirection.up : TickDirection.down;
      return current.copyWith(
        ltp: nudgedLtp,
        direction: dir,
        timestamp: DateTime.now(),
      );
    }

    return current.copyWith(
      ltp: nextLtp,
      direction: dir,
      timestamp: DateTime.now(),
    );
  }

  void dispose() {
    pause();
    _controller.close();
  }
}
