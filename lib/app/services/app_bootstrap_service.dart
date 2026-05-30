import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../config.dart';

// Background message handler for Firebase Cloud Messaging
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  debugPrint('🔔 Handling background message: ${message.messageId}');
}

class AppBootstrapService {
  final Completer<void> _ready = Completer<void>();

  Future<void> get ready => _ready.future;

  Future<void> run() async {
    var firebaseInitialized = false;
    try {
      await _initSupabase();
      firebaseInitialized = await _initFirebase();
    } catch (e, st) {
      debugPrint('⚠️ Bootstrap error: $e\n$st');
    } finally {
      if (!_ready.isCompleted) {
        _ready.complete();
      }
    }

    // FCM can hang on emulators (getToken / requestPermission). Never block splash.
    if (firebaseInitialized) {
      unawaited(_initMessaging());
    }
  }

  Future<bool> _initFirebase() async {
    bool firebaseInitialized = false;
    int retryCount = 0;
    while (!firebaseInitialized && retryCount < 3) {
      try {
        await Firebase.initializeApp().timeout(const Duration(seconds: 10));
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
      ).timeout(const Duration(seconds: 10));
      debugPrint('✅ Supabase initialized');
    } on TimeoutException {
      debugPrint('⚠️ Supabase initialization timed out');
    } catch (e) {
      debugPrint('⚠️ Supabase initialization error: $e');
    }
  }

  Future<void> _initMessaging() async {
    try {
      final messaging = FirebaseMessaging.instance;
      const timeout = Duration(seconds: 8);

      await messaging
          .requestPermission(
            alert: true,
            announcement: false,
            badge: true,
            sound: true,
          )
          .timeout(timeout);

      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      final fcmToken = await messaging.getToken().timeout(timeout);
      debugPrint('✅ FCM Token: $fcmToken');

      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint('🔔 Got foreground message: ${message.notification?.title}');
      });

      debugPrint('✅ Firebase Cloud Messaging initialized');
    } on TimeoutException {
      debugPrint('⚠️ FCM initialization timed out (common on emulators)');
    } catch (e) {
      debugPrint('⚠️ FCM initialization error: $e');
    }
  }

}
