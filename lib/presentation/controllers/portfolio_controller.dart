import 'package:decimal/decimal.dart';
import 'package:get/get.dart';
import 'package:trading_021/core/constants/app_constants.dart';
import 'package:trading_021/core/error/failures.dart';
import 'package:trading_021/core/services/notification_service.dart';
import 'package:trading_021/core/utils/currency_formatter.dart';
import 'package:trading_021/core/utils/enums/app_enums.dart';
import 'package:trading_021/domain/entities/holding_entity.dart';
import 'package:trading_021/domain/entities/order_entity.dart';
import 'package:trading_021/domain/entities/portfolio_summary_entity.dart';
import 'package:trading_021/domain/repositories/trading_repository.dart';
import 'package:trading_021/presentation/controllers/market_controller.dart';

/*class PortfolioController extends GetxController {
  final TradingRepository _tradingRepository;
  final MarketController _marketController;
  final NotificationService _notificationService;

  PortfolioController(
    this._tradingRepository,
    this._marketController,
    this._notificationService,
  );

  final Rx<Decimal> walletBalance = AppConstants.initialWalletBalance.obs;
  final RxList<HoldingEntity> holdings = <HoldingEntity>[].obs;
  final RxList<TradeOrderEntity> orderHistory = <TradeOrderEntity>[].obs;
  final Rx<HoldingsSortOption> sortOption =
      HoldingsSortOption.pnlDescending.obs;
  // Add inside PortfolioController:
  final RxList<HoldingEntity> displayedHoldings = <HoldingEntity>[].obs;

  @override
  void onInit() {
    super.onInit();
    walletBalance.value = _tradingRepository.getWalletBalance();
    holdings.assignAll(_tradingRepository.getHoldings());
    orderHistory.assignAll(_tradingRepository.getOrderHistory());
  }

  HoldingEntity? getHoldingForSymbol(String symbol) {
    return holdings.firstWhereOrNull((h) => h.symbol == symbol);
  }

  int getHeldQuantity(String symbol) {
    return getHoldingForSymbol(symbol)?.quantity ?? 0;
  }

  void setSortOption(HoldingsSortOption option) {
    sortOption.value = option;
  }

  /// Dynamically sorted holdings list evaluated against latest live ticks.
  List<HoldingEntity> get sortedHoldings {
    final list = List<HoldingEntity>.from(holdings);
    list.sort((a, b) {
      final ltpA = _marketController.getLatestTick(a.symbol).ltp;
      final ltpB = _marketController.getLatestTick(b.symbol).ltp;

      switch (sortOption.value) {
        case HoldingsSortOption.pnlDescending:
          return b.unrealizedPnL(ltpB).compareTo(a.unrealizedPnL(ltpA));
        case HoldingsSortOption.pnlAscending:
          return a.unrealizedPnL(ltpA).compareTo(b.unrealizedPnL(ltpB));
        case HoldingsSortOption.symbolAscending:
          return a.symbol.compareTo(b.symbol);
        case HoldingsSortOption.currentValueDescending:
          return b.currentValue(ltpB).compareTo(a.currentValue(ltpA));
      }
    });
    return list;
  }

  /// Computes aggregate portfolio totals directly from individual rows at current live LTP.
  PortfolioSummaryEntity computeLiveSummary() {
    if (holdings.isEmpty) return PortfolioSummaryEntity.empty();

    var totalInvested = Decimal.zero;
    var currentValue = Decimal.zero;

    for (final h in holdings) {
      final liveLtp = _marketController.getLatestTick(h.symbol).ltp;
      totalInvested += h.investedValue;
      currentValue += h.currentValue(liveLtp);
    }

    return PortfolioSummaryEntity(
      totalInvested: totalInvested.round(scale: 2),
      currentValue: currentValue.round(scale: 2),
    );
  }

  /// Atomically validates and executes a market order at the exact LTP at submit time.
  Future<TradeOrderEntity> executeMarketOrder({
    required String symbol,
    required OrderSide side,
    required int quantity,
  }) async {
    if (quantity <= 0) {
      throw const ValidationFailure('Quantity must be at least 1 share.');
    }

    final seed = AppConstants.stockBySymbol[symbol];
    if (seed == null) {
      throw ValidationFailure('Unsupported stock symbol: $symbol');
    }

    // Capture exact LTP at the moment of submission
    final executionLtp = _marketController.getLatestTick(symbol).ltp;
    final totalOrderValue = (executionLtp * Decimal.fromInt(quantity)).round(
      scale: 2,
    );

    if (side == OrderSide.buy) {
      if (totalOrderValue > walletBalance.value) {
        final shortfall = totalOrderValue - walletBalance.value;
        throw InsufficientBalanceFailure(
          'Insufficient wallet balance. Short by ${CurrencyFormatter.formatINR(shortfall)}.',
        );
      }

      // Deduct wallet balance
      walletBalance.value = (walletBalance.value - totalOrderValue).round(
        scale: 2,
      );

      // Create or update weighted average cost holding
      final existingIdx = holdings.indexWhere((h) => h.symbol == symbol);
      if (existingIdx == -1) {
        holdings.add(
          HoldingEntity(
            symbol: symbol,
            companyName: seed.companyName,
            quantity: quantity,
            averageCost: executionLtp,
          ),
        );
      } else {
        holdings[existingIdx] = holdings[existingIdx].addShares(
          addedQty: quantity,
          buyPrice: executionLtp,
        );
      }
    } else {
      // SELL validation
      final existingIdx = holdings.indexWhere((h) => h.symbol == symbol);
      final heldQty = existingIdx == -1 ? 0 : holdings[existingIdx].quantity;
      if (quantity > heldQty) {
        throw InsufficientHoldingsFailure(
          'Insufficient holdings. You own $heldQty share${heldQty == 1 ? '' : 's'} of $symbol.',
        );
      }

      // Credit proceeds to wallet
      walletBalance.value = (walletBalance.value + totalOrderValue).round(
        scale: 2,
      );

      final remainingQty = heldQty - quantity;
      if (remainingQty == 0) {
        holdings.removeAt(existingIdx);
      } else {
        holdings[existingIdx] = holdings[existingIdx].copyWith(
          quantity: remainingQty,
        );
      }
    }

    final order = TradeOrderEntity(
      id: 'ORD-${DateTime.now().millisecondsSinceEpoch}',
      symbol: symbol,
      side: side,
      quantity: quantity,
      executionPrice: executionLtp,
      totalValue: totalOrderValue,
      timestamp: DateTime.now(),
    );

    orderHistory.insert(0, order);

    // Persist state across app restarts
    await Future.wait(<Future<void>>[
      _tradingRepository.saveWalletBalance(walletBalance.value),
      _tradingRepository.saveHoldings(holdings),
      _tradingRepository.saveOrderHistory(orderHistory),
    ]);

    // Trigger local notification
    final sideLabel = side == OrderSide.buy ? 'BUY' : 'SELL';
    await _notificationService.showOrderExecutedNotification(
      title: 'Order Executed: $sideLabel $symbol',
      body:
          '$sideLabel $quantity $symbol @ ${CurrencyFormatter.formatINR(executionLtp)} (${CurrencyFormatter.formatINR(totalOrderValue)})',
    );

    return order;
  }

  Future<void> resetDemoAccount() async {
    await _tradingRepository.resetAccount();
    walletBalance.value = AppConstants.initialWalletBalance;
    holdings.clear();
    orderHistory.clear();
  }

  // Call _refreshSortedOrder() inside onInit(), setSortOption(), executeMarketOrder(),
  // resetDemoAccount(), and listen to _marketController.totalTicksProcessed ONLY when holdings.length > 1:
  void syncSortedOrderIfNeeded() {
    if (holdings.isEmpty) {
      if (displayedHoldings.isNotEmpty) displayedHoldings.clear();
      return;
    }
    final nextSorted = sortedHoldings;
    final orderChanged =
        nextSorted.length != displayedHoldings.length ||
        Iterable<int>.generate(nextSorted.length)
            .any((i) => nextSorted[i].symbol != displayedHoldings[i].symbol);

    if (orderChanged) {
      displayedHoldings.assignAll(nextSorted);
    }
  }
}*/

class PortfolioController extends GetxController {
  final TradingRepository _tradingRepository;
  final MarketController _marketController;
  final NotificationService _notificationService;

  PortfolioController(
    this._tradingRepository,
    this._marketController,
    this._notificationService,
  );

  final Rx<Decimal> walletBalance = AppConstants.initialWalletBalance.obs;
  final RxList<HoldingEntity> holdings = <HoldingEntity>[].obs;
  final RxList<TradeOrderEntity> orderHistory = <TradeOrderEntity>[].obs;
  final Rx<HoldingsSortOption> sortOption =
      HoldingsSortOption.pnlDescending.obs;
  final RxList<HoldingEntity> displayedHoldings = <HoldingEntity>[].obs;

  Worker? _tickSortWorker;

  @override
  void onInit() {
    super.onInit();
    walletBalance.value = _tradingRepository.getWalletBalance();
    holdings.assignAll(_tradingRepository.getHoldings());
    orderHistory.assignAll(_tradingRepository.getOrderHistory());
    syncSortedOrderIfNeeded(forceRefresh: true);

    // Re-check sort order on market ticks only when multiple holdings exist
    _tickSortWorker = ever<int>(_marketController.totalTicksProcessed, (_) {
      if (holdings.length > 1 &&
          (sortOption.value == HoldingsSortOption.pnlDescending ||
              sortOption.value == HoldingsSortOption.pnlAscending ||
              sortOption.value == HoldingsSortOption.currentValueDescending)) {
        syncSortedOrderIfNeeded();
      }
    });
  }

  @override
  void onClose() {
    _tickSortWorker?.dispose();
    super.onClose();
  }

  HoldingEntity? getHoldingForSymbol(String symbol) {
    return holdings.firstWhereOrNull((h) => h.symbol == symbol);
  }

  int getHeldQuantity(String symbol) {
    return getHoldingForSymbol(symbol)?.quantity ?? 0;
  }

  void setSortOption(HoldingsSortOption option) {
    sortOption.value = option;
    syncSortedOrderIfNeeded(forceRefresh: true);
  }

  /// Dynamically sorted holdings list evaluated against latest live ticks.
  List<HoldingEntity> get sortedHoldings {
    final list = List<HoldingEntity>.from(holdings);
    list.sort((a, b) {
      final ltpA = _marketController.getLatestTick(a.symbol).ltp;
      final ltpB = _marketController.getLatestTick(b.symbol).ltp;

      switch (sortOption.value) {
        case HoldingsSortOption.pnlDescending:
          return b.unrealizedPnL(ltpB).compareTo(a.unrealizedPnL(ltpA));
        case HoldingsSortOption.pnlAscending:
          return a.unrealizedPnL(ltpA).compareTo(b.unrealizedPnL(ltpB));
        case HoldingsSortOption.symbolAscending:
          return a.symbol.compareTo(b.symbol);
        case HoldingsSortOption.currentValueDescending:
          return b.currentValue(ltpB).compareTo(a.currentValue(ltpA));
      }
    });
    return list;
  }

  /// Computes aggregate portfolio totals directly from individual rows at current live LTP.
  PortfolioSummaryEntity computeLiveSummary() {
    if (holdings.isEmpty) return PortfolioSummaryEntity.empty();

    var totalInvested = Decimal.zero;
    var currentValue = Decimal.zero;

    for (final h in holdings) {
      final liveLtp = _marketController.getLatestTick(h.symbol).ltp;
      totalInvested += h.investedValue;
      currentValue += h.currentValue(liveLtp);
    }

    return PortfolioSummaryEntity(
      totalInvested: totalInvested.round(scale: 2),
      currentValue: currentValue.round(scale: 2),
    );
  }

  /// Atomically validates and executes a market order at the exact LTP at submit time.
  Future<TradeOrderEntity> executeMarketOrder({
    required String symbol,
    required OrderSide side,
    required int quantity,
  }) async {
    if (quantity <= 0) {
      throw const ValidationFailure('Quantity must be at least 1 share.');
    }

    final seed = AppConstants.stockBySymbol[symbol];
    if (seed == null) {
      throw ValidationFailure('Unsupported stock symbol: $symbol');
    }

    // Capture exact LTP at the moment of submission
    final executionLtp = _marketController.getLatestTick(symbol).ltp;
    final totalOrderValue = (executionLtp * Decimal.fromInt(quantity)).round(
      scale: 2,
    );

    if (side == OrderSide.buy) {
      if (totalOrderValue > walletBalance.value) {
        final shortfall = totalOrderValue - walletBalance.value;
        throw InsufficientBalanceFailure(
          'Insufficient wallet balance. Short by ${CurrencyFormatter.formatINR(shortfall)}.',
        );
      }

      walletBalance.value = (walletBalance.value - totalOrderValue).round(
        scale: 2,
      );

      final existingIdx = holdings.indexWhere((h) => h.symbol == symbol);
      if (existingIdx == -1) {
        holdings.add(
          HoldingEntity(
            symbol: symbol,
            companyName: seed.companyName,
            quantity: quantity,
            averageCost: executionLtp,
          ),
        );
      } else {
        holdings[existingIdx] = holdings[existingIdx].addShares(
          addedQty: quantity,
          buyPrice: executionLtp,
        );
      }
    } else {
      final existingIdx = holdings.indexWhere((h) => h.symbol == symbol);
      final heldQty = existingIdx == -1 ? 0 : holdings[existingIdx].quantity;
      if (quantity > heldQty) {
        throw InsufficientHoldingsFailure(
          'Insufficient holdings. You own $heldQty share${heldQty == 1 ? '' : 's'} of $symbol.',
        );
      }

      walletBalance.value = (walletBalance.value + totalOrderValue).round(
        scale: 2,
      );

      final remainingQty = heldQty - quantity;
      if (remainingQty == 0) {
        holdings.removeAt(existingIdx);
      } else {
        holdings[existingIdx] = holdings[existingIdx].copyWith(
          quantity: remainingQty,
        );
      }
    }

    // Refresh displayedHoldings immediately on any buy/sell execution
    syncSortedOrderIfNeeded(forceRefresh: true);

    final order = TradeOrderEntity(
      id: 'ORD-${DateTime.now().millisecondsSinceEpoch}',
      symbol: symbol,
      side: side,
      quantity: quantity,
      executionPrice: executionLtp,
      totalValue: totalOrderValue,
      timestamp: DateTime.now(),
    );

    orderHistory.insert(0, order);

    await Future.wait(<Future<void>>[
      _tradingRepository.saveWalletBalance(walletBalance.value),
      _tradingRepository.saveHoldings(holdings),
      _tradingRepository.saveOrderHistory(orderHistory),
    ]);

    final sideLabel = side == OrderSide.buy ? 'BUY' : 'SELL';
    await _notificationService.showOrderExecutedNotification(
      title: 'Order Executed: $sideLabel $symbol',
      body:
          '$sideLabel $quantity $symbol @ ${CurrencyFormatter.formatINR(executionLtp)} (${CurrencyFormatter.formatINR(totalOrderValue)})',
    );

    return order;
  }

  Future<void> resetDemoAccount() async {
    await _tradingRepository.resetAccount();
    walletBalance.value = AppConstants.initialWalletBalance;
    holdings.clear();
    displayedHoldings.clear();
    orderHistory.clear();
  }

  void syncSortedOrderIfNeeded({bool forceRefresh = false}) {
    if (holdings.isEmpty) {
      if (displayedHoldings.isNotEmpty) displayedHoldings.clear();
      return;
    }
    final nextSorted = sortedHoldings;
    final orderChanged =
        forceRefresh ||
        nextSorted.length != displayedHoldings.length ||
        Iterable<int>.generate(nextSorted.length)
            .any((i) => nextSorted[i].symbol != displayedHoldings[i].symbol);

    if (orderChanged) {
      displayedHoldings.assignAll(nextSorted);
    }
  }
}
