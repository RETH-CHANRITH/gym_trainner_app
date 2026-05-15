import 'dart:async';

import 'package:get/get.dart';

import '../../../services/app_bootstrap_service.dart';
import '../controllers/splash_controller.dart';

class SplashBinding extends Bindings {
  @override
  void dependencies() {
    final bootstrap =
        Get.isRegistered<AppBootstrapService>()
            ? Get.find<AppBootstrapService>()
            : Get.put<AppBootstrapService>(AppBootstrapService());
    unawaited(bootstrap.run());
    Get.put<SplashController>(SplashController(bootstrap: bootstrap));
  }
}
