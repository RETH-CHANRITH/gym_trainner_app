import 'package:flutter/material.dart';

class SnackbarService {
  SnackbarService._();

  static final messengerKey = GlobalKey<ScaffoldMessengerState>();

  static void show(
    String title,
    String message, {
    Color? backgroundColor,
    Color? textColor,
    Duration duration = const Duration(seconds: 3),
  }) {
    final messenger = messengerKey.currentState;
    if (messenger == null) return;

    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          title.isEmpty ? message : '$title\n$message',
          style: TextStyle(color: textColor ?? Colors.white),
        ),
        backgroundColor: backgroundColor ?? Colors.black87,
        duration: duration,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
