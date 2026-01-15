import 'package:flutter/material.dart';
import 'device_utils.dart';

/// Helper class để chọn widget/logic phù hợp với platform
/// Sử dụng để tách biệt UI giữa Mobile và Web, tái sử dụng code chung
class PlatformAdapter {
  PlatformAdapter._();

  /// Chọn widget dựa trên platform hiện tại
  ///
  /// Example:
  /// ```dart
  /// PlatformAdapter.adaptive(
  ///   mobile: HomeScreenMobile(),
  ///   web: HomeScreenWeb(),
  /// )
  /// ```
  static Widget adaptive({
    required Widget mobile,
    required Widget web,
    Widget? tablet,
  }) {
    if (DeviceUtils.isMobilePlatform) {
      return mobile;
    }

    // Nếu là web nhưng có tablet layout và đang ở kích thước tablet
    if (tablet != null) {
      return Builder(
        builder: (context) {
          if (DeviceUtils.isTablet(context)) {
            return tablet;
          }
          return web;
        },
      );
    }

    return web;
  }

  /// Chọn builder dựa trên platform
  ///
  /// Example:
  /// ```dart
  /// PlatformAdapter.adaptiveBuilder(
  ///   mobile: (context) => HomeScreenMobile(),
  ///   web: (context) => HomeScreenWeb(),
  /// )
  /// ```
  static WidgetBuilder adaptiveBuilder({
    required WidgetBuilder mobile,
    required WidgetBuilder web,
    WidgetBuilder? tablet,
  }) {
    return (context) {
      if (DeviceUtils.isMobilePlatform) {
        return mobile(context);
      }

      if (tablet != null && DeviceUtils.isTablet(context)) {
        return tablet(context);
      }

      return web(context);
    };
  }

  /// Navigation adaptive - điều hướng với animation phù hợp từng platform
  /// Mobile: slide transition
  /// Web: no animation (instant)
  static Future<T?> navigateTo<T>(
    BuildContext context,
    String routeName, {
    Object? arguments,
  }) {
    return Navigator.pushNamed<T>(context, routeName, arguments: arguments);
  }

  /// Replace route adaptive
  static Future<T?> navigateReplace<T>(
    BuildContext context,
    String routeName, {
    Object? arguments,
  }) {
    return Navigator.pushReplacementNamed<T, Object?>(
      context,
      routeName,
      arguments: arguments,
    );
  }

  /// Pop with result
  static void pop<T>(BuildContext context, [T? result]) {
    Navigator.pop(context, result);
  }

  /// Chọn giá trị dựa trên platform
  ///
  /// Example:
  /// ```dart
  /// final columns = PlatformAdapter.value(
  ///   mobile: 2,
  ///   web: 4,
  /// );
  /// ```
  static T value<T>({required T mobile, required T web, T? tablet}) {
    if (DeviceUtils.isMobilePlatform) {
      return mobile;
    }

    // Nếu có giá trị tablet và không thể check context
    // thì return web (safe fallback)
    return web;
  }

  /// Chọn giá trị với context để check tablet
  static T valueWithContext<T>(
    BuildContext context, {
    required T mobile,
    required T web,
    T? tablet,
  }) {
    if (DeviceUtils.isMobilePlatform) {
      return mobile;
    }

    if (tablet != null && DeviceUtils.isTablet(context)) {
      return tablet;
    }

    return web;
  }
}
