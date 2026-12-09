import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trading_021/core/services/local_storage_service.dart';
import 'package:trading_021/core/services/notification_service.dart';
import 'package:trading_021/data/datasources/local_trading_datasource.dart';
import 'package:trading_021/data/datasources/mock_market_feed_datasource.dart';
import 'package:trading_021/data/repositories/market_repository_impl.dart';
import 'package:trading_021/data/repositories/trading_repository_impl.dart';
import 'package:trading_021/data/repositories/watchlist_repository_impl.dart';
import 'package:trading_021/domain/repositories/market_repository.dart';
import 'package:trading_021/domain/repositories/trading_repository.dart';
import 'package:trading_021/domain/repositories/watchlist_repository.dart';
import 'package:trading_021/presentation/controllers/market_controller.dart';
import 'package:trading_021/presentation/controllers/portfolio_controller.dart';
import 'package:trading_021/presentation/controllers/theme_controller.dart';
import 'package:trading_021/presentation/controllers/watchlist_controller.dart';

class InitialBinding extends Bindings {
  final SharedPreferences sharedPreferences;
  final NotificationService notificationService;

  InitialBinding({
    required this.sharedPreferences,
    required this.notificationService,
  });

  @override
  void dependencies() {
    // Core Services
    final storageService = LocalStorageService(sharedPreferences);
    Get.put<LocalStorageService>(storageService, permanent: true);
    Get.put<NotificationService>(notificationService, permanent: true);
    Get.put<ThemeController>(ThemeController(storageService), permanent: true);

    // DataSources
    final mockMarketFeed = MockMarketFeedDataSource();
    final localTradingDataSource = LocalTradingDataSource(storageService);

    // Repositories
    final marketRepo = MarketRepositoryImpl(mockMarketFeed);
    final watchlistRepo = WatchlistRepositoryImpl(localTradingDataSource);
    final tradingRepo = TradingRepositoryImpl(localTradingDataSource);

    Get.put<MarketRepository>(marketRepo, permanent: true);
    Get.put<WatchlistRepository>(watchlistRepo, permanent: true);
    Get.put<TradingRepository>(tradingRepo, permanent: true);

    // Controllers
    final marketController = MarketController(marketRepo);
    Get.put<MarketController>(marketController, permanent: true);

    Get.put<WatchlistController>(
      WatchlistController(watchlistRepo),
      permanent: true,
    );

    Get.put<PortfolioController>(
      PortfolioController(tradingRepo, marketController, notificationService),
      permanent: true,
    );
  }
}
