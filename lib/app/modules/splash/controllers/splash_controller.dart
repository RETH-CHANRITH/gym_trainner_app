import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../routes/app_pages.dart';
import '../../../routes/app_router.dart';
import '../../../providers/app_providers.dart';
import '../../../services/app_bootstrap_service.dart';

final splashControllerProvider = Provider<SplashController>((ref) {
  final bootstrap = ref.read(appBootstrapProvider);
  return SplashController(bootstrap: bootstrap);
});

class SplashController {
  SplashController({required this.bootstrap});

  final AppBootstrapService bootstrap;

  Future<void> start() async {
    await _navigate();
  }

  Future<void> _navigate() async {
    final minimumSplash = Future<void>.delayed(
      const Duration(milliseconds: 2000),
    );

    try {
      await bootstrap.ready.timeout(
        const Duration(seconds: 12),
        onTimeout: () {
          debugPrint(
            '⚠️ Bootstrap did not finish in time; continuing past splash',
          );
        },
      );
    } catch (e, st) {
      debugPrint('⚠️ Bootstrap failed on splash: $e\n$st');
    }

    await minimumSplash;
    AppRouter.go(Routes.ONBOARDING);
  }
}
