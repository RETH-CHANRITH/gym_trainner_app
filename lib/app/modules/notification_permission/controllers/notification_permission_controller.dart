import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../routes/app_router.dart';

final notificationPermissionControllerProvider =
    NotifierProvider<NotificationPermissionController, bool>(
      NotificationPermissionController.new,
    );

class NotificationPermissionController extends Notifier<bool> {
  @override
  bool build() => false;

  void toggleNotification(bool value) {
    state = value;
  }

  void nextStep() {
    AppRouter.push('/profile-summary');
  }

  void goBack() {
    AppRouter.pop();
  }
}
