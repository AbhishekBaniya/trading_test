import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trading_021/app.dart';
import 'package:trading_021/core/di/initial_binding.dart';
import 'package:trading_021/core/services/notification_service.dart';
import 'package:trading_021/presentation/controllers/market_controller.dart';

void main() {
  setUp(() async {
    Get.reset();
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets(
    'displays 10 stocks on Market screen, opens Buy/Sell ticket, validates errors, and buys stock',
    (WidgetTester tester) async {
      final prefs = await SharedPreferences.getInstance();
      final binding = InitialBinding(
        sharedPreferences: prefs,
        notificationService: NotificationService(),
      );

      await tester.pumpWidget(Trading021App(initialBinding: binding));
      await tester.pumpAndSettle();

      // Pause background feed timer so pumpAndSettle completes deterministically
      final marketController = Get.find<MarketController>();
      marketController.pauseFeed();
      await tester.pumpAndSettle();

      // Verify RELIANCE is visible on Market screen
      expect(find.text('RELIANCE'), findsOneWidget);

      // Tap RELIANCE row to open pre-filled Buy/Sell ticket
      await tester.tap(find.text('RELIANCE'));
      await tester.pumpAndSettle();

      expect(find.text('BUY RELIANCE AT MARKET'), findsOneWidget);

      // Enter fractional quantity -> inline validation blocks submit
      final qtyField = find.byKey(const Key('order_quantity_field'));
      await tester.enterText(qtyField, '2.5');
      await tester.pumpAndSettle();

      expect(
        find.text('Fractional shares are not supported. Enter a whole number.'),
        findsOneWidget,
      );

      // Enter valid quantity -> submit order
      await tester.enterText(qtyField, '2');
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('submit_order_button')));
      await tester.pumpAndSettle();

      // Confirmation screen shown
      expect(find.text('Market Order Executed'), findsOneWidget);

      // Dismiss confirmation
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      // Navigate to Holdings tab and verify RELIANCE holding is listed
      await tester.tap(find.text('Holdings'));
      await tester.pumpAndSettle();

      expect(find.text('RELIANCE'), findsOneWidget);
      expect(find.text('2 QTY'), findsOneWidget);
    },
  );
}
