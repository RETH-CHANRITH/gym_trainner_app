import 'package:flutter/foundation.dart';
import 'package:gym_trainer/app/utils/app_scaffold_messenger.dart';
import 'package:flutter/material.dart';

class NotificationPermissionController extends ChangeNotifier {
  bool notificationEnabled = false;

  void toggleNotification(bool value) {
    notificationEnabled = value;
    notifyListeners();
  }

  void nextStep() {
    navigateToNamed('/profile-summary');
  }

  void goBack() {
    navigateBack();
  }
}
