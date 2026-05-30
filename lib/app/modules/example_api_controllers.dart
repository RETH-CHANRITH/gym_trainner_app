import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/snackbar_service.dart';
import 'package:gym_trainer/infrastructure/api/repositories.dart';

/// Example: Trainers Controller using API Repository
class TrainersState {
  final bool isLoading;
  final List<TrainerDto> trainers;
  final String error;
  final int currentPage;
  final bool hasMore;
  final String selectedSpecialization;
  final String selectedLocation;
  final double minRating;

  TrainersState({
    this.isLoading = false,
    this.trainers = const [],
    this.error = '',
    this.currentPage = 1,
    this.hasMore = false,
    this.selectedSpecialization = '',
    this.selectedLocation = '',
    this.minRating = 0.0,
  });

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
      selectedSpecialization: selectedSpecialization ?? this.selectedSpecialization,
      selectedLocation: selectedLocation ?? this.selectedLocation,
      minRating: minRating ?? this.minRating,
    );
  }
}

class TrainersController extends Notifier<TrainersState> {
  @override
  TrainersState build() {
    Future.microtask(() => fetchTrainers());
    return TrainersState();
  }

  TrainerRepository get _trainerRepo => ref.read(trainerRepositoryProvider);

  Future<void> fetchTrainers({int? page}) async {
    state = state.copyWith(isLoading: true, error: '', currentPage: page ?? 1);

    try {
      final response = await _trainerRepo.getTrainers(
        specialization: state.selectedSpecialization.isEmpty ? null : state.selectedSpecialization,
        location: state.selectedLocation.isEmpty ? null : state.selectedLocation,
        minRating: state.minRating > 0 ? state.minRating : null,
        page: state.currentPage,
        pageSize: 20,
      );

      if (response.success && response.data != null) {
        final newItems = response.data!.items;
        state = state.copyWith(
          trainers: state.currentPage == 1 ? newItems : [...state.trainers, ...newItems],
          hasMore: response.data!.hasMore,
          isLoading: false,
        );
      } else {
        state = state.copyWith(error: response.error ?? 'Failed to load trainers', isLoading: false);
      }
    } catch (e) {
      state = state.copyWith(error: 'Error: ${e.toString()}', isLoading: false);
    }
  }

  Future<void> loadMore() async {
    if (!state.hasMore || state.isLoading) return;
    await fetchTrainers(page: state.currentPage + 1);
  }

  Future<void> applyFilters({String? specialization, String? location, double? rating}) async {
    state = state.copyWith(
      selectedSpecialization: specialization ?? '',
      selectedLocation: location ?? '',
      minRating: rating ?? 0.0,
      currentPage: 1,
    );
    await fetchTrainers();
  }

  Future<void> resetFilters() async {
    state = state.copyWith(
      selectedSpecialization: '',
      selectedLocation: '',
      minRating: 0.0,
      currentPage: 1,
    );
    await fetchTrainers();
  }

  Future<void> search(String query) async {
    state = state.copyWith(isLoading: true, error: '');

    try {
      final response = await _trainerRepo.getTrainers(page: 1, pageSize: 20);

      if (response.success && response.data != null) {
        final q = query.toLowerCase();
        final filtered = response.data!.items.where((trainer) =>
            trainer.name.toLowerCase().contains(q) ||
            trainer.specialization.toLowerCase().contains(q)).toList();

        state = state.copyWith(trainers: filtered, isLoading: false);
      } else {
        state = state.copyWith(error: response.error ?? 'Search failed', isLoading: false);
      }
    } catch (e) {
      state = state.copyWith(error: 'Error: ${e.toString()}', isLoading: false);
    }
  }
}

final trainersControllerProvider = NotifierProvider<TrainersController, TrainersState>(TrainersController.new);

/// Example: Trainer Details Controller
class TrainerDetailsState {
  final bool isLoading;
  final TrainerAvailabilityDto? availability;
  final String error;

  TrainerDetailsState({this.isLoading = false, this.availability, this.error = ''});

  TrainerDetailsState copyWith({bool? isLoading, TrainerAvailabilityDto? availability, String? error}) {
    return TrainerDetailsState(
      isLoading: isLoading ?? this.isLoading,
      availability: availability ?? this.availability,
      error: error ?? this.error,
    );
  }
}

class TrainerDetailsController extends FamilyNotifier<TrainerDetailsState, String> {
  @override
  TrainerDetailsState build(String arg) {
    if (arg.isNotEmpty) {
      Future.microtask(() => fetchAvailability());
    }
    return TrainerDetailsState();
  }

  TrainerRepository get _trainerRepo => ref.read(trainerRepositoryProvider);

  Future<void> fetchAvailability() async {
    state = state.copyWith(isLoading: true, error: '');

    try {
      final response = await _trainerRepo.getAvailability(arg);
      if (response.success && response.data != null) {
        state = state.copyWith(availability: response.data, isLoading: false);
      } else {
        state = state.copyWith(error: response.error ?? 'Failed to load availability', isLoading: false);
      }
    } catch (e) {
      state = state.copyWith(error: 'Error: ${e.toString()}', isLoading: false);
    }
  }
}

final trainerDetailsControllerProvider = NotifierProvider.family<TrainerDetailsController, TrainerDetailsState, String>(TrainerDetailsController.new);

/// Example: Bookings Controller using API
class BookingsState {
  final bool isLoading;
  final List<BookingDto> bookings;
  final String error;
  final String selectedStatus;

  BookingsState({this.isLoading = false, this.bookings = const [], this.error = '', this.selectedStatus = 'upcoming'});

  BookingsState copyWith({bool? isLoading, List<BookingDto>? bookings, String? error, String? selectedStatus}) {
    return BookingsState(
      isLoading: isLoading ?? this.isLoading,
      bookings: bookings ?? this.bookings,
      error: error ?? this.error,
      selectedStatus: selectedStatus ?? this.selectedStatus,
    );
  }
}

class BookingsApiController extends Notifier<BookingsState> {
  @override
  BookingsState build() {
    Future.microtask(() => fetchBookings());
    return BookingsState();
  }

  BookingRepository get _bookingRepo => ref.read(bookingRepositoryProvider);

  Future<void> fetchBookings() async {
    state = state.copyWith(isLoading: true, error: '');

    try {
      final response = await _bookingRepo.getBookings(status: state.selectedStatus);
      if (response.success && response.data != null) {
        state = state.copyWith(bookings: response.data!.items, isLoading: false);
      } else {
        state = state.copyWith(error: response.error ?? 'Failed to load bookings', isLoading: false);
      }
    } catch (e) {
      state = state.copyWith(error: 'Error: ${e.toString()}', isLoading: false);
    }
  }

  Future<bool> createBooking({required String trainerId, required DateTime scheduledAt, required int duration}) async {
    state = state.copyWith(isLoading: true);
    try {
      final request = CreateBookingRequest(trainerId: trainerId, scheduledAt: scheduledAt, durationMinutes: duration);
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

  Future<void> cancelBooking(String bookingId) async {
    try {
      final response = await _bookingRepo.cancelBooking(bookingId);
      if (response.success) {
        SnackbarService.show('Success', 'Booking cancelled');
        state = state.copyWith(bookings: state.bookings.where((b) => b.id != bookingId).toList());
      } else {
        SnackbarService.show('Error', response.error ?? 'Cancellation failed');
      }
    } catch (e) {
      SnackbarService.show('Error', e.toString());
    }
  }

  Future<void> filterByStatus(String status) async {
    state = state.copyWith(selectedStatus: status);
    await fetchBookings();
  }
}

final bookingsApiControllerProvider = NotifierProvider<BookingsApiController, BookingsState>(BookingsApiController.new);
