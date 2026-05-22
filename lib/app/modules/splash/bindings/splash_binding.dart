import 'dart:async';

import 'package:get/get.dart';

import '../../../services/app_bootstrap_service.dart';
import '../controllers/splash_controller.dart';

class SplashBinding extends Bindings {
  @override
  void dependencies() {
    final bootstrap = AppBootstrapService();
    unawaited(bootstrap.run());
  }
}
