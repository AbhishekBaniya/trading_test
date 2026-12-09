import 'dart:async';

import 'package:get/get.dart';
import 'package:trading_021/core/constants/app_constants.dart';
import 'package:trading_021/domain/entities/stock_tick_entity.dart';
import 'package:trading_021/domain/repositories/market_repository.dart';

class MarketController extends GetxController {
  final MarketRepository _marketRepository;

  MarketController(this._marketRepository);

  /// Per-symbol reactive tick holders so individual rows/cells rebuild in isolation.
  final Map<String, Rx<StockTickEntity>> _tickMap =
      <String, Rx<StockTickEntity>>{};

  final RxInt tickIntervalMs = AppConstants.defaultTickIntervalMs.obs;
  final RxBool isFeedRunning = false.obs;
  final RxInt totalTicksProcessed = 0.obs;

  StreamSubscription<StockTickEntity>? _subscription;

  List<String> get allSymbols =>
      AppConstants.supportedStocks.map((s) => s.symbol).toList(growable: false);

  @override
  void onInit() {
    super.onInit();
    final snapshot = _marketRepository.currentSnapshot;
    for (final entry in snapshot.entries) {
      _tickMap[entry.key] = entry.value.obs;
    }
    tickIntervalMs.value = _marketRepository.tickIntervalMs;

    _subscription = _marketRepository.tickStream.listen((tick) {
      final rx = _tickMap[tick.symbol];
      if (rx != null) {
        rx.value = tick;
        totalTicksProcessed.value++;
      }
    });

    startFeed();
  }

  /// Granular reactive accessor for a single [symbol].
  Rx<StockTickEntity> observeTick(String symbol) {
    final rx = _tickMap[symbol];
    if (rx == null) {
      throw ArgumentError('Symbol not found in market feed: $symbol');
    }
    return rx;
  }

  StockTickEntity getLatestTick(String symbol) => observeTick(symbol).value;

  void startFeed() {
    _marketRepository.startFeed();
    isFeedRunning.value = _marketRepository.isRunning;
  }

  void pauseFeed() {
    _marketRepository.pauseFeed();
    isFeedRunning.value = _marketRepository.isRunning;
  }

  void toggleFeed() {
    if (isFeedRunning.value) {
      pauseFeed();
    } else {
      startFeed();
    }
  }

  void setTickInterval(int milliseconds) {
    _marketRepository.setTickInterval(milliseconds);
    tickIntervalMs.value = _marketRepository.tickIntervalMs;
  }

  @override
  void onClose() {
    _subscription?.cancel();
    _marketRepository.dispose();
    super.onClose();
  }
}
