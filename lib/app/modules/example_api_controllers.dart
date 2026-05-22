import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../routes/app_router.dart';
import '../services/snackbar_service.dart';
import 'package:gym_trainer/infrastructure/api/api_provider.dart';
import 'package:gym_trainer/infrastructure/api/repositories.dart';

class TrainersState {
  const TrainersState({
    this.isLoading = false,
    this.trainers = const [],
    this.error = '',
    this.currentPage = 1,
    this.hasMore = false,
    this.selectedSpecialization = '',
    this.selectedLocation = '',
    this.minRating = 0.0,
  });

  final bool isLoading;
  final List<TrainerDto> trainers;
  final String error;
  final int currentPage;
  final bool hasMore;
  final String selectedSpecialization;
  final String selectedLocation;
  final double minRating;

  TrainersState copyWith({
    bool? isLoading,
    List<TrainerDto>? trainers,
    String? error,
    int? currentPage,
    bool? hasMore,
    String? selectedSpecialization,
    String? selectedLocation,
    double? minRating,
  }) {
    return TrainersState(
      isLoading: isLoading ?? this.isLoading,
      trainers: trainers ?? this.trainers,
      error: error ?? this.error,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      selectedSpecialization:
          selectedSpecialization ?? this.selectedSpecialization,
      selectedLocation: selectedLocation ?? this.selectedLocation,
      minRating: minRating ?? this.minRating,
    );
  }
}

final trainersControllerProvider =
    NotifierProvider<TrainersController, TrainersState>(
      TrainersController.new,
    );

/// Example: Trainers Controller using API Repository
/// This shows how to integrate the professional API pattern
class TrainersController extends Notifier<TrainersState> {
  late final TrainerRepository _trainerRepo;

  @override
  TrainersState build() {
    _trainerRepo = ref.read(trainerRepositoryProvider);
    unawaited(fetchTrainers());
    return const TrainersState();
  }

  /// Fetch trainers with current filters
  Future<void> fetchTrainers({int? page}) async {
    state = state.copyWith(isLoading: true, error: '', currentPage: page ?? 1);

    try {
      final response = await _trainerRepo.getTrainers(
        specialization:
            state.selectedSpecialization.isEmpty
                ? null
                : state.selectedSpecialization,
        location: state.selectedLocation.isEmpty ? null : state.selectedLocation,
        minRating: state.minRating > 0 ? state.minRating : null,
        page: state.currentPage,
        pageSize: 20,
      );

      if (response.success && response.data != null) {
        final items = response.data!.items;
        final nextList =
            state.currentPage == 1
                ? items
                : [...state.trainers, ...items];
        state = state.copyWith(
          trainers: nextList,
          hasMore: response.data!.hasMore,
        );
      } else {
        state = state.copyWith(
          error: response.error ?? 'Failed to load trainers',
        );
      }
    } catch (e) {
      state = state.copyWith(error: 'Error: ${e.toString()}');
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  /// Load more trainers (pagination)
  Future<void> loadMore() async {
    if (!state.hasMore || state.isLoading) return;
    await fetchTrainers(page: state.currentPage + 1);
  }

  /// Apply filter and refresh
  Future<void> applyFilters({
    String? specialization,
    String? location,
    double? rating,
  }) async {
    state = state.copyWith(
      selectedSpecialization: specialization ?? '',
      selectedLocation: location ?? '',
      minRating: rating ?? 0.0,
      currentPage: 1,
    );
    await fetchTrainers();
  }

  /// Reset filters
  Future<void> resetFilters() async {
    state = state.copyWith(
      selectedSpecialization: '',
      selectedLocation: '',
      minRating: 0.0,
      currentPage: 1,
    );
    await fetchTrainers();
  }

  /// Search trainers
  Future<void> search(String query) async {
    state = state.copyWith(isLoading: true, error: '');

    try {
      final response = await _trainerRepo.getTrainers(page: 1, pageSize: 20);

      if (response.success && response.data != null) {
        // Client-side filtering by name
        final q = query.toLowerCase();
        final filtered =
            response.data!.items
                .where(
                  (trainer) =>
                      trainer.name.toLowerCase().contains(q) ||
                      trainer.specialization.toLowerCase().contains(q),
                )
                .toList();

        state = state.copyWith(trainers: filtered);
      } else {
        state = state.copyWith(error: response.error ?? 'Search failed');
      }
    } catch (e) {
      state = state.copyWith(error: 'Error: ${e.toString()}');
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }
}

/// Example: Trainer Details Controller
class TrainerDetailsState {
  const TrainerDetailsState({
    this.trainerId = '',
    this.availability,
    this.isLoading = false,
    this.error = '',
  });

  final String trainerId;
  final TrainerAvailabilityDto? availability;
  final bool isLoading;
  final String error;

  TrainerDetailsState copyWith({
    String? trainerId,
    TrainerAvailabilityDto? availability,
    bool? isLoading,
    String? error,
  }) {
    return TrainerDetailsState(
      trainerId: trainerId ?? this.trainerId,
      availability: availability ?? this.availability,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

final trainerDetailsControllerProvider =
    NotifierProvider<TrainerDetailsController, TrainerDetailsState>(
      TrainerDetailsController.new,
    );

/// Example: Trainer Details Controller
class TrainerDetailsController extends Notifier<TrainerDetailsState> {
  late final TrainerRepository _trainerRepo;

  @override
  TrainerDetailsState build() {
    _trainerRepo = ref.read(trainerRepositoryProvider);
    final extra = AppRouter.currentExtra;
    final trainerId = extra is String ? extra : '';
    final next = state.copyWith(trainerId: trainerId);
    state = next;
    if (trainerId.isNotEmpty) {
      unawaited(fetchAvailability());
    }
    return state;
  }

  /// Fetch trainer availability
  Future<void> fetchAvailability() async {
    if (state.trainerId.isEmpty) return;
    state = state.copyWith(isLoading: true, error: '');

    try {
      final response = await _trainerRepo.getAvailability(state.trainerId);

      if (response.success && response.data != null) {
        state = state.copyWith(availability: response.data);
      } else {
        state = state.copyWith(
          error: response.error ?? 'Failed to load availability',
        );
      }
    } catch (e) {
      state = state.copyWith(error: 'Error: ${e.toString()}');
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }
}

/// Example: Bookings Controller using API
class BookingsState {
  const BookingsState({
    this.bookings = const [],
    this.isLoading = false,
    this.error = '',
    this.selectedStatus = 'upcoming',
  });

  final List<BookingDto> bookings;
  final bool isLoading;
  final String error;
  final String selectedStatus;

  BookingsState copyWith({
    List<BookingDto>? bookings,
    bool? isLoading,
    String? error,
    String? selectedStatus,
  }) {
    return BookingsState(
      bookings: bookings ?? this.bookings,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      selectedStatus: selectedStatus ?? this.selectedStatus,
    );
  }
}

final apiBookingsControllerProvider =
    NotifierProvider<ApiBookingsController, BookingsState>(
      ApiBookingsController.new,
    );

/// Example: Bookings Controller using API
class ApiBookingsController extends Notifier<BookingsState> {
  late final BookingRepository _bookingRepo;

  @override
  BookingsState build() {
    _bookingRepo = ref.read(bookingRepositoryProvider);
    unawaited(fetchBookings());
    return const BookingsState();
  }

  /// Fetch user's bookings
  Future<void> fetchBookings() async {
    state = state.copyWith(isLoading: true, error: '');

    try {
      final response = await _bookingRepo.getBookings(
        status: state.selectedStatus,
      );

      if (response.success && response.data != null) {
        state = state.copyWith(bookings: response.data!.items);
      } else {
        state = state.copyWith(
          error: response.error ?? 'Failed to load bookings',
        );
      }
    } catch (e) {
      state = state.copyWith(error: 'Error: ${e.toString()}');
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  /// Create new booking
  Future<bool> createBooking({
    required String trainerId,
    required DateTime scheduledAt,
    required int duration,
  }) async {
    state = state.copyWith(isLoading: true);

    try {
      final request = CreateBookingRequest(
        trainerId: trainerId,
        scheduledAt: scheduledAt,
        durationMinutes: duration,
      );

      final response = await _bookingRepo.createBooking(request);

      if (response.success) {
        SnackbarService.show('Success', 'Booking created successfully');
        await fetchBookings();
        return true;
      } else {
        SnackbarService.show('Error', response.error ?? 'Booking failed');
        return false;
      }
    } catch (e) {
      SnackbarService.show('Error', e.toString());
      return false;
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  /// Cancel booking
  Future<void> cancelBooking(String bookingId) async {
    try {
      final response = await _bookingRepo.cancelBooking(bookingId);

      if (response.success) {
        SnackbarService.show('Success', 'Booking cancelled');
        state = state.copyWith(
          bookings: state.bookings.where((b) => b.id != bookingId).toList(),
        );
      } else {
        SnackbarService.show('Error', response.error ?? 'Cancellation failed');
      }
    } catch (e) {
      SnackbarService.show('Error', e.toString());
    }
  }

  /// Filter by status
  Future<void> filterByStatus(String status) async {
    state = state.copyWith(selectedStatus: status);
    await fetchBookings();
  }
}
