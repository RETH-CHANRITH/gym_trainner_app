// Migration note: GetX DI removed. Use Riverpod providers in
// lib/app/providers/app_providers.dart instead.
// repositories are exposed via Riverpod providers in app_providers.dart

/// API Service Provider - handles all API service initialization
class ApiServiceProvider {
  /// Initialize all API services (call this in main.dart)
  static Future<void> initialize() async {
    // Initialize API Client
    // ApiClient initialization moved to Riverpod providers in app_providers.dart
  }

  /// Cleanup services
  static void dispose() {
    // Lifecycle managed by Riverpod providers; nothing to do here.
  }
}
