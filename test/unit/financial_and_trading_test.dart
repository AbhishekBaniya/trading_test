import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trading_021/core/constants/app_constants.dart';
import 'package:trading_021/core/error/failures.dart';
import 'package:trading_021/core/services/local_storage_service.dart';
import 'package:trading_021/core/services/notification_service.dart';
import 'package:trading_021/core/utils/currency_formatter.dart';
import 'package:trading_021/core/utils/enums/app_enums.dart';
import 'package:trading_021/data/datasources/local_trading_datasource.dart';
import 'package:trading_021/data/datasources/mock_market_feed_datasource.dart';
import 'package:trading_021/data/repositories/market_repository_impl.dart';
import 'package:trading_021/data/repositories/trading_repository_impl.dart';
import 'package:trading_021/data/repositories/watchlist_repository_impl.dart';
import 'package:trading_021/domain/entities/holding_entity.dart';
import 'package:trading_021/presentation/controllers/market_controller.dart';
import 'package:trading_021/presentation/controllers/portfolio_controller.dart';
import 'package:trading_021/presentation/controllers/watchlist_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Decimal Financial Math & Formatting', () {
    test('avoids floating-point drift on decimal multiplication and P&L', () {
      final holding = HoldingEntity(
        symbol: 'RELIANCE',
        companyName: 'Reliance Industries Ltd.',
        quantity: 3,
        averageCost: Decimal.parse('2950.10'),
      );

      // 3 * 2950.10 = 8850.30 (exact, no .2999999999999998 drift)
      expect(holding.investedValue, Decimal.parse('8850.30'));

      final ltp = Decimal.parse('2960.45');
      // 3 * 2960.45 = 8881.35
      expect(holding.currentValue(ltp), Decimal.parse('8881.35'));
      // 8881.35 - 8850.30 = 31.05
      expect(holding.unrealizedPnL(ltp), Decimal.parse('31.05'));
      expect(
        CurrencyFormatter.formatSignedINR(holding.unrealizedPnL(ltp)),
        '+₹31.05',
      );
    });

    test('recalculates weighted average cost accurately on multiple buys', () {
      final initial = HoldingEntity(
        symbol: 'TCS',
        companyName: 'Tata Consultancy Services Ltd.',
        quantity: 2,
        averageCost: Decimal.parse('3800.00'),
      );

      // Buy 3 more at 3900.00 -> (7600 + 11700) / 5 = 3860.00
      final updated = initial.addShares(
        addedQty: 3,
        buyPrice: Decimal.parse('3900.00'),
      );

      expect(updated.quantity, 5);
      expect(updated.averageCost, Decimal.parse('3860.00'));
    });
  });

  group('PortfolioController Order Execution & Persistence', () {
    late SharedPreferences prefs;
    late MockMarketFeedDataSource feed;
    late MarketController marketController;
    late TradingRepositoryImpl tradingRepo;
    late PortfolioController portfolioController;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      final storage = LocalStorageService(prefs);
      final localDs = LocalTradingDataSource(storage);
      tradingRepo = TradingRepositoryImpl(localDs);

      feed = MockMarketFeedDataSource();
      marketController = MarketController(MarketRepositoryImpl(feed));
      marketController.onInit();
      marketController.pauseFeed();

      portfolioController = PortfolioController(
        tradingRepo,
        marketController,
        NotificationService(),
      );
      portfolioController.onInit();
    });

    tearDown(() {
      portfolioController.onClose();
      marketController.onClose();
    });

    test(
      'executes BUY order, deducts exact balance, creates holding & persists',
      () async {
        feed.emitManualTick('INFY', overridePrice: Decimal.parse('1600.00'));
        await Future<void>.delayed(Duration.zero);

        final order = await portfolioController.executeMarketOrder(
          symbol: 'INFY',
          side: OrderSide.buy,
          quantity: 5,
        );

        expect(order.totalValue, Decimal.parse('8000.00'));
        expect(
          portfolioController.walletBalance.value,
          AppConstants.initialWalletBalance - Decimal.parse('8000.00'),
        );
        expect(portfolioController.holdings.length, 1);
        expect(portfolioController.holdings.first.quantity, 5);
        expect(
          portfolioController.holdings.first.averageCost,
          Decimal.parse('1600.00'),
        );

        // Simulate app restart by creating a fresh controller from the same storage
        final restartedController = PortfolioController(
          tradingRepo,
          marketController,
          NotificationService(),
        );
        restartedController.onInit();

        expect(restartedController.holdings.length, 1);
        expect(restartedController.holdings.first.symbol, 'INFY');
        expect(restartedController.orderHistory.length, 1);

        restartedController.onClose();
      },
    );

    test(
      'blocks BUY when order value exceeds available wallet balance',
      () async {
        feed.emitManualTick('TCS', overridePrice: Decimal.parse('4000.00'));
        await Future<void>.delayed(Duration.zero);

        // 200 * 4000 = 8,00,000 > 5,00,000 balance
        expect(
          () => portfolioController.executeMarketOrder(
            symbol: 'TCS',
            side: OrderSide.buy,
            quantity: 200,
          ),
          throwsA(isA<InsufficientBalanceFailure>()),
        );
      },
    );

    test(
      'blocks SELL when quantity exceeds held shares and removes on 0 qty',
      () async {
        feed.emitManualTick('SBIN', overridePrice: Decimal.parse('800.00'));
        await Future<void>.delayed(Duration.zero);

        await portfolioController.executeMarketOrder(
          symbol: 'SBIN',
          side: OrderSide.buy,
          quantity: 10,
        );

        expect(
          () => portfolioController.executeMarketOrder(
            symbol: 'SBIN',
            side: OrderSide.sell,
            quantity: 11,
          ),
          throwsA(isA<InsufficientHoldingsFailure>()),
        );

        await portfolioController.executeMarketOrder(
          symbol: 'SBIN',
          side: OrderSide.sell,
          quantity: 10,
        );

        expect(portfolioController.holdings, isEmpty);
        expect(portfolioController.displayedHoldings, isEmpty);
        expect(
          portfolioController.walletBalance.value,
          AppConstants.initialWalletBalance,
        );
      },
    );
  });

  group('WatchlistController CRUD & Reorder Persistence', () {
    test(
      'creates, reorders, removes stocks and restores across restarts',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final repo = WatchlistRepositoryImpl(
          LocalTradingDataSource(LocalStorageService(prefs)),
        );

        final controller = WatchlistController(repo);
        controller.onInit();

        final err = await controller.createWatchlist('IT Leaders');
        expect(err, isNull);
        await controller.toggleStockInActiveWatchlist('TCS');
        await controller.toggleStockInActiveWatchlist('INFY');

        final activeId = controller.activeWatchlist!.id;
        await controller.reorderStocks(activeId, 0, 2); // Move TCS below INFY
        expect(controller.activeWatchlist!.symbols, ['INFY', 'TCS']);

        // Simulate restart
        final restarted = WatchlistController(repo);
        restarted.onInit();
        expect(restarted.activeWatchlist!.name, 'IT Leaders');
        expect(restarted.activeWatchlist!.symbols, ['INFY', 'TCS']);

        restarted.onClose();
        controller.onClose();
      },
    );
  });
}
