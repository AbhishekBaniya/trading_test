import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trading_021/core/constants/app_constants.dart';
import 'package:trading_021/core/di/initial_binding.dart';
import 'package:trading_021/core/theme/app_themes.dart';
import 'package:trading_021/presentation/controllers/theme_controller.dart';
import 'package:trading_021/presentation/navigation/main_shell_page.dart';

class Trading021App extends StatelessWidget {
  final InitialBinding initialBinding;

  const Trading021App({super.key, required this.initialBinding});

  @override
  Widget build(BuildContext context) {
    initialBinding.dependencies();
    final themeController = Get.find<ThemeController>();

    return Obx(
      () => GetMaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppThemes.themeLight,
        darkTheme: AppThemes.themeDark,
        themeMode: themeController.themeMode.value,
        home: const MainShellPage(),
      ),
    );
  }
}
/*
import 'package:flutter/material.dart' show ThemeData;
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart' hide ThemeData;
import 'package:trading_021/core/constants/app_constants.dart';
import 'package:trading_021/core/di/initial_binding.dart';
import 'package:trading_021/core/theme/app_themes.dart';
import 'package:trading_021/presentation/controllers/theme_controller.dart';
import 'package:trading_021/presentation/navigation/main_shell_page.dart';

class Trading021App extends StatelessWidget {
  final InitialBinding initialBinding;

  const Trading021App({super.key, required this.initialBinding});

  @override
  Widget build(BuildContext context) {
    initialBinding.dependencies();
    final themeController = Get.find<ThemeController>();

    return Obx(
      () => GetMaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppThemes.themeLight as ThemeData?,
        darkTheme: AppThemes.themeDark as ThemeData?,
        themeMode: themeController.themeMode.value,
        home: const MainShellPage(),
      ),
    );
  }
}*/
