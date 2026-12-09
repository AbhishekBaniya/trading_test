import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trading_021/app.dart';
import 'package:trading_021/core/di/initial_binding.dart';
import 'package:trading_021/core/services/notification_service.dart';
import 'package:trading_021/presentation/controllers/market_controller.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'End-to-end trading flow across Market, Watchlist, Ticket, and Holdings',
    (WidgetTester tester) async {
      Get.reset();
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        Trading021App(
          initialBinding: InitialBinding(
            sharedPreferences: prefs,
            notificationService: NotificationService(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Pause periodic ticks during deterministic UI assertions
      Get.find<MarketController>().pauseFeed();
      await tester.pumpAndSettle();

      // 1. Open Watchlist tab & verify preloaded watchlists
      await tester.tap(find.text('Watchlist'));
      await tester.pumpAndSettle();
      expect(find.text('RELIANCE'), findsOneWidget);

      // 2. Tap RELIANCE in Watchlist to open Buy/Sell Ticket
      await tester.tap(find.text('RELIANCE'));
      await tester.pumpAndSettle();

      // 3. Place BUY order for 4 shares
      await tester.enterText(
        find.byKey(const Key('order_quantity_field')),
        '4',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('submit_order_button')));
      await tester.pumpAndSettle();

      expect(find.text('Market Order Executed'), findsOneWidget);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      // 4. Verify Holding appears in Holdings tab
      await tester.tap(find.text('Holdings'));
      await tester.pumpAndSettle();
      expect(find.text('4 QTY'), findsOneWidget);

      // 5. Verify Order appears in Orders tab
      await tester.tap(find.text('Orders'));
      await tester.pumpAndSettle();
      expect(find.text('FILLED'), findsOneWidget);
    },
  );
}
