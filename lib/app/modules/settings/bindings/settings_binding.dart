// bindings kept for compatibility with route references.
// Settings is now provided via Riverpod; no Get.lazyPut registration required.
import 'package:get/get.dart';

class SettingsBinding extends Bindings {
  @override
  void dependencies() {
    // no-op: Riverpod providers supply the controller.
  }
}
