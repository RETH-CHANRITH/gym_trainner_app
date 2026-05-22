import 'dart:async';

import '../../../services/app_bootstrap_service.dart';
import '../../../routes/bindings_shim.dart';

class SplashBinding extends Bindings {
  @override
  void dependencies() {
    final bootstrap = AppBootstrapService();
    unawaited(bootstrap.run());
  }
}
