// bindings kept for compatibility with route references.
// Settings is now provided via Riverpod; no registration required.
import '../../../routes/bindings_shim.dart';

class SettingsBinding extends Bindings {
  @override
  void dependencies() {
    // no-op: Riverpod providers supply the controller.
  }
}
