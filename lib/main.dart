import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trading_021/app.dart';
import 'package:trading_021/core/di/initial_binding.dart';
import 'package:trading_021/core/services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final sharedPreferences = await SharedPreferences.getInstance();
  final notificationService = NotificationService();
  await notificationService.init();

  runApp(
    Trading021App(
      initialBinding: InitialBinding(
        sharedPreferences: sharedPreferences,
        notificationService: notificationService,
      ),
    ),
  );
}
