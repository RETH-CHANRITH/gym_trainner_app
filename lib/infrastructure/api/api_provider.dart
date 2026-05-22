import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_trainer/infrastructure/api/api_client.dart';
import 'package:gym_trainer/infrastructure/api/repositories.dart';

/// Riverpod providers for API client and repositories.
/// Use these providers (read/watch) from widgets and controllers instead of Get.put/find.

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(
    baseUrl: 'https://gym-trainer-backend-9lxr.onrender.com/api/v1',
  );
});

final userRepositoryProvider = Provider<UserRepository>((ref) {
  final client = ref.read(apiClientProvider);
  return UserRepository(client);
});

final trainerRepositoryProvider = Provider<TrainerRepository>((ref) {
  final client = ref.read(apiClientProvider);
  return TrainerRepository(client);
});

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  final client = ref.read(apiClientProvider);
  return BookingRepository(client);
});

// Note: No explicit dispose is needed for these simple providers. If any resource
// requires cleanup, convert to a `Provider` with `ref.onDispose` or use `AutoDispose` variants.

