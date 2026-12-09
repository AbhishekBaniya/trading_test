import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trading_021/core/constants/app_constants.dart';
import 'package:trading_021/core/di/initial_binding.dart';
import 'package:trading_021/core/di/initial_binding.dart';
import 'package:trading_021/core/services/notification_service.dart';
import 'package:trading_021/core/theme/app_themes.dart';
import 'package:trading_021/presentation/controllers/theme_controller.dart';
import 'package:trading_021/presentation/navigation/main_shell_page.dart';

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

class Trading021App extends StatelessWidget {
  final InitialBinding initialBinding;

  const Trading021App({super.key, required this.initialBinding});

  @override
  Widget build(BuildContext context) {
    // Initialize dependencies eagerly so ThemeController is ready on first frame
    initialBinding.dependencies();
    final themeController = Get.find<ThemeController>();

    return Obx(
      () => GetMaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppThemes.themeLight,
        darkTheme: DarkTheme.theme,
        themeMode: themeController.themeMode.value,
        home: const MainShellPage(),
      ),
    );
  }
}
