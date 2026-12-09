import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trading_021/core/constants/storage_keys_constants.dart';
import 'package:trading_021/core/services/local_storage_service.dart';

class ThemeController extends GetxController {
  final LocalStorageService _storage;

  ThemeController(this._storage);

  final Rx<ThemeMode> themeMode = ThemeMode.system.obs;

  @override
  void onInit() {
    super.onInit();
    _loadTheme();
  }

  void _loadTheme() {
    final saved = _storage.getString(StorageKeys.themeMode);
    switch (saved) {
      case 'light':
        themeMode.value = ThemeMode.light;
        break;
      case 'dark':
        themeMode.value = ThemeMode.dark;
        break;
      default:
        themeMode.value = ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode.value = mode;
    Get.changeThemeMode(mode);
    final raw = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await _storage.setString(StorageKeys.themeMode, raw);
  }
}
