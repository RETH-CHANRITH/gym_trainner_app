// Temporary shim replacing package:get during incremental Riverpod migration.
// Keeps the code compiling but throws helpful errors if `Get.find` is used.
// Replace usages with Riverpod providers and remove this shim once migration completes.

class Bindings {
  void dependencies() {}
}

class Get {
  static void lazyPut<T>(T Function() builder) {}
  static T find<T>() => throw UnimplementedError(
      'Get.find() was called. Replace with Riverpod provider read(ref.read(...))');
}
