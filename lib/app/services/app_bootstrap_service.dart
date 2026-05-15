import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../config.dart';
import 'bookings_service.dart';
import 'favourites_service.dart';
import 'user_profile_service.dart';
import 'user_role_service.dart';
import 'user_support_service.dart';

// Background message handler for Firebase Cloud Messaging
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  debugPrint('🔔 Handling background message: ${message.messageId}');
}

class AppBootstrapService extends GetxService {
  final Completer<void> _ready = Completer<void>();

  Future<void> get ready => _ready.future;

  Future<void> run() async {
    try {
      await _initSupabase();
      final initialized = await _initFirebase();
      if (initialized) {
        await _initMessaging();
        _registerServices();
      }
    } finally {
      if (!_ready.isCompleted) {
        _ready.complete();
      }
    }
  }

  Future<bool> _initFirebase() async {
    bool firebaseInitialized = false;
    int retryCount = 0;
    while (!firebaseInitialized && retryCount < 3) {
      try {
        await Firebase.initializeApp();
        firebaseInitialized = true;
        debugPrint('✅ Firebase initialized successfully');
      } catch (e) {
        retryCount++;
        debugPrint('⚠️ Firebase init attempt $retryCount failed: $e');
        if (retryCount < 3) {
          await Future.delayed(const Duration(milliseconds: 500));
        }
      }
    }

    if (!firebaseInitialized) {
      debugPrint('❌ Firebase initialization failed after 3 attempts');
    }

    return firebaseInitialized;
  }

  Future<void> _initSupabase() async {
    try {
      await Supabase.initialize(
        url: SupabaseConfig.url,
        anonKey: SupabaseConfig.anonKey,
      );
      debugPrint('✅ Supabase initialized');
    } catch (e) {
      debugPrint('⚠️ Supabase initialization error: $e');
    }
  }

  Future<void> _initMessaging() async {
    try {
      final messaging = FirebaseMessaging.instance;

      // Request notification permissions (iOS)
      await messaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        sound: true,
      );

      // Set background message handler
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      // Get FCM token for device
      final fcmToken = await messaging.getToken();
      debugPrint('✅ FCM Token: $fcmToken');

      // Listen for foreground messages
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint('🔔 Got foreground message: ${message.notification?.title}');
        // TODO: Show notification in app
      });

      debugPrint('✅ Firebase Cloud Messaging initialized');
    } catch (e) {
      debugPrint('⚠️ FCM initialization error: $e');
    }
  }

  void _registerServices() {
    if (!Get.isRegistered<UserSupportService>()) {
      Get.put<UserSupportService>(UserSupportService());
    }
    if (!Get.isRegistered<UserRoleService>()) {
      Get.put<UserRoleService>(UserRoleService());
    }
    if (!Get.isRegistered<BookingsService>()) {
      Get.put<BookingsService>(BookingsService());
    }
    if (!Get.isRegistered<FavouritesService>()) {
      Get.put<FavouritesService>(FavouritesService());
    }

    final profileService =
        Get.isRegistered<UserProfileService>()
            ? Get.find<UserProfileService>()
            : Get.put<UserProfileService>(UserProfileService());
    unawaited(profileService.init());
  }
}
