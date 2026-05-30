import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../routes/app_router.dart';

class NotificationPermissionController extends Notifier<bool> {
  @override
  bool build() {
    return false;
  }

  Future<void> toggleNotification(bool value) async {
    state = value;
    if (value) {
      try {
        final settings = await FirebaseMessaging.instance.requestPermission(
          alert: true,
          badge: true,
          sound: true,
        );
        if (settings.authorizationStatus == AuthorizationStatus.authorized) {
          final token = await FirebaseMessaging.instance.getToken();
          final currentUser = FirebaseAuth.instance.currentUser;
          if (currentUser != null && token != null) {
            await FirebaseFirestore.instance
                .collection('users')
                .doc(currentUser.uid)
                .update({'fcmToken': token});
          }
        }
      } catch (_) {
        // Fail silently or ignore permission errors
      }
    }
  }

  void nextStep() {
    AppRouter.push('/profile-summary');
  }

  void goBack() {
    AppRouter.pop();
  }
}

final notificationPermissionControllerProvider = NotifierProvider<NotificationPermissionController, bool>(
  NotificationPermissionController.new,
);
