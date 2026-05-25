import 'package:flutter/material.dart';

/// Global scaffold messenger key used by non-widget code to show SnackBars.
final GlobalKey<ScaffoldMessengerState> appScaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();
/// Global navigator key used by non-widget code to navigate without BuildContext.
final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

/// Show a lightweight app snack bar from non-widget code (controllers/services).
/// - `top`: attempt to show near the top (uses floating SnackBar with top margin).
void showAppSnackBar(
  String title,
  String message, {
  Color? backgroundColor,
  Color? textColor,
  Duration? duration,
  bool top = false,
}) {
  final state = appScaffoldMessengerKey.currentState;
  final ctx = appScaffoldMessengerKey.currentContext;
  if (state == null) return;

  final content = Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: textColor ?? Colors.white)),
      const SizedBox(height: 4),
      Text(message, style: TextStyle(color: textColor ?? Colors.white)),
    ],
  );

  final snack = SnackBar(
    content: content,
    backgroundColor: backgroundColor,
    duration: duration ?? const Duration(seconds: 3),
    behavior: SnackBarBehavior.floating,
    margin: top && ctx != null
        ? EdgeInsets.fromLTRB(16, MediaQuery.of(ctx).padding.top + 16, 16, 0)
        : null,
  );

  state.showSnackBar(snack);
}

/// Navigation helpers for non-widget code.
Future<void>? navigateToNamed(String route, {Object? arguments}) {
  return appNavigatorKey.currentState?.pushNamed(route, arguments: arguments);
}

Future<void>? navigateToNamedAndRemoveAll(String route, {Object? arguments}) {
  return appNavigatorKey.currentState?.pushNamedAndRemoveUntil(route, (route) => false, arguments: arguments);
}

Future<void>? navigateToNamedReplace(String route, {Object? arguments}) {
  return appNavigatorKey.currentState?.pushReplacementNamed(route, arguments: arguments);
}

bool navigateBack() {
  final state = appNavigatorKey.currentState;
  if (state == null) return false;
  if (state.canPop()) {
    state.pop();
    return true;
  }
  return false;
}
