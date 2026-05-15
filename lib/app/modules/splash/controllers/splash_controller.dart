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
    await bootstrap.ready;
    await Future.delayed(const Duration(milliseconds: 3000));
    AppRouter.go(Routes.ONBOARDING);
  }
}
