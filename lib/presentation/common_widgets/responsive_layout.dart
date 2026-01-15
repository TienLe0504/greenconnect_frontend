import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// ResponsiveLayout chooses which builder to show depending on
/// current platform (web vs mobile) and screen width.
///
/// Usage:
/// ResponsiveLayout(
///   mobileBuilder: (c) => MobileHome(),
///   tabletBuilder: (c) => TabletHome(), // optional
///   desktopBuilder: (c) => DesktopHome(),
/// )
class ResponsiveLayout extends StatelessWidget {
  // Builder-based API (lazy builders)
  final WidgetBuilder? mobileBuilder;
  final WidgetBuilder? tabletBuilder;
  final WidgetBuilder? desktopBuilder;

  // Body-based API (pass widgets directly)
  final Widget? mobileBody;
  final Widget? tabletBody;
  final Widget? desktopBody;

  /// Width (in logical pixels) under which we consider the layout "mobile".
  final double tabletBreakpoint;

  /// Width at or above which we consider the layout "desktop".
  final double desktopBreakpoint;

  const ResponsiveLayout({
    Key? key,
    // builders
    this.mobileBuilder,
    this.tabletBuilder,
    this.desktopBuilder,
    // bodies
    this.mobileBody,
    this.tabletBody,
    this.desktopBody,
    this.tabletBreakpoint = 1000,
    this.desktopBreakpoint = 1224,
  }) : assert(
         (mobileBuilder != null || mobileBody != null) &&
             (desktopBuilder != null || desktopBody != null),
         'Provide at least mobile and desktop (builder or body).',
       ),
       super(key: key);

  /// Returns true when running on web.
  static bool isWebPlatform() => kIsWeb;

  /// Returns true when current width is considered mobile.
  static bool isMobileWidth(
    BuildContext context, {
    double tabletBreakpoint = 600,
  }) {
    final width = MediaQuery.of(context).size.width;
    return width < tabletBreakpoint;
  }

  /// Returns true when current width is considered desktop.
  static bool isDesktopWidth(
    BuildContext context, {
    double desktopBreakpoint = 1024,
  }) {
    final width = MediaQuery.of(context).size.width;
    return width >= desktopBreakpoint;
  }

  Widget _resolve(Widget? body, WidgetBuilder? builder, BuildContext context) {
    if (body != null) return body;
    if (builder != null) return builder(context);
    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    // Logic này hoạt động đúng cho tất cả các nền tảng.
    if (width >= desktopBreakpoint) {
      return _resolve(desktopBody, desktopBuilder, context);
    }
    if (width >= tabletBreakpoint) {
      // Dùng layout của tablet, nếu không có thì fallback về mobile.
      return _resolve(
        tabletBody ?? mobileBody,
        tabletBuilder ?? mobileBuilder,
        context,
      );
    }
    // Mặc định là layout của mobile.
    return _resolve(mobileBody, mobileBuilder, context);
  }
}
