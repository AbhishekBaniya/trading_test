import 'package:material_ui/material_ui.dart';
import 'package:trading_021/core/utils/enums/app_enums.dart';

class ResponsiveHelper {
  ResponsiveHelper._();

  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 1024;

  static DeviceScreenType getScreenType(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= tabletBreakpoint) return DeviceScreenType.desktop;
    if (width >= mobileBreakpoint) return DeviceScreenType.tablet;
    return DeviceScreenType.mobile;
  }

  static bool isMobile(BuildContext context) =>
      getScreenType(context) == DeviceScreenType.mobile;

  static bool isTabletOrLarger(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= mobileBreakpoint;

  static double horizontalPadding(BuildContext context) {
    switch (getScreenType(context)) {
      case DeviceScreenType.desktop:
        return 32.0;
      case DeviceScreenType.tablet:
        return 24.0;
      case DeviceScreenType.mobile:
        return 16.0;
    }
  }

  static double maxContentWidth(BuildContext context) {
    switch (getScreenType(context)) {
      case DeviceScreenType.desktop:
        return 1120.0;
      case DeviceScreenType.tablet:
        return 840.0;
      case DeviceScreenType.mobile:
        return double.infinity;
    }
  }
}
