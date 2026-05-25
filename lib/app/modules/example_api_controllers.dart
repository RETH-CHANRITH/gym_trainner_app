import 'package:gym_trainer/infrastructure/api/api_client.dart';
import 'package:gym_trainer/app/utils/app_scaffold_messenger.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:gym_trainer/infrastructure/api/repositories.dart';

/// Example: Trainers Controller using API Repository (converted to ChangeNotifier)
class TrainersController extends ChangeNotifier {
  final TrainerRepository _trainerRepo;

  bool isLoading = false;
  List<TrainerDto> trainers = [];
  String error = '';
  int currentPage = 1;
  bool hasMore = false;

  // Filters
  String selectedSpecialization = '';
  String selectedLocation = '';
  double minRating = 0.0;

  TrainersController([TrainerRepository? trainerRepo]) : _trainerRepo = trainerRepo ?? TrainerRepository(ApiClient(baseUrl: 'https://gym-trainer-backend-9lxr.onrender.com/api/v1')) {
    // kick off initial load similarly to previous onReady
    fetchTrainers();
  }

  /// Fetch trainers with current filters
  Future<void> fetchTrainers({int? page}) async {
    isLoading = true;
    error = '';
    currentPage = page ?? 1;
    notifyListeners();

    try {
      final response = await _trainerRepo.getTrainers(
        specialization: selectedSpecialization.isEmpty ? null : selectedSpecialization,
        location: selectedLocation.isEmpty ? null : selectedLocation,
        minRating: minRating > 0 ? minRating : null,
        page: currentPage,
        pageSize: 20,
      );

      if (response.success && response.data != null) {
        if (currentPage == 1) {
          trainers = response.data!.items;
        } else {
          trainers.addAll(response.data!.items);
        }
        hasMore = response.data!.hasMore;
      } else {
        error = response.error ?? 'Failed to load trainers';
      }
    } catch (e) {
      error = 'Error: ${e.toString()}';
      if (kDebugMode) print('Error fetching trainers: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// Load more trainers (pagination)
  Future<void> loadMore() async {
    if (!hasMore || isLoading) return;
    await fetchTrainers(page: currentPage + 1);
  }

  /// Apply filter and refresh
  Future<void> applyFilters({
    String? specialization,
    String? location,
    double? rating,
  }) async {
    selectedSpecialization = specialization ?? '';
    selectedLocation = location ?? '';
    minRating = rating ?? 0.0;
    currentPage = 1;
    await fetchTrainers();
  }

  /// Reset filters
  Future<void> resetFilters() async {
    selectedSpecialization = '';
    selectedLocation = '';
    minRating = 0.0;
    currentPage = 1;
    await fetchTrainers();
  }

  /// Search trainers
  Future<void> search(String query) async {
    isLoading = true;
    error = '';
    notifyListeners();

    try {
      final response = await _trainerRepo.getTrainers(page: 1, pageSize: 20);

      if (response.success && response.data != null) {
        // Client-side filtering by name
        final q = query.toLowerCase();
        final filtered = response.data!.items.where((trainer) {
          return trainer.name.toLowerCase().contains(q) || trainer.specialization.toLowerCase().contains(q);
        }).toList();

        trainers = filtered;
      } else {
        error = response.error ?? 'Search failed';
      }
    } catch (e) {
      error = 'Error: ${e.toString()}';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}

/// Example: Trainer Details Controller (converted to ChangeNotifier)
class TrainerDetailsController extends ChangeNotifier {
  final TrainerRepository _trainerRepo;

  String trainerId = '';
  TrainerAvailabilityDto? availability;
  bool isLoading = false;
  String error = '';

  TrainerDetailsController([String? id, TrainerRepository? trainerRepo]) : _trainerRepo = trainerRepo ?? TrainerRepository(ApiClient(baseUrl: 'https://gym-trainer-backend-9lxr.onrender.com/api/v1')) {
    final ctx = appNavigatorKey.currentContext;
    final routeArg = ctx != null ? ModalRoute.of(ctx)?.settings.arguments as String? : null;
    trainerId = id ?? (routeArg ?? '');
    if (trainerId.isNotEmpty) fetchAvailability();
  }

  /// Fetch trainer availability
  Future<void> fetchAvailability() async {
    isLoading = true;
    error = '';
    notifyListeners();

    try {
      final response = await _trainerRepo.getAvailability(trainerId);

      if (response.success && response.data != null) {
        availability = response.data;
      } else {
        error = response.error ?? 'Failed to load availability';
      }
    } catch (e) {
      error = 'Error: ${e.toString()}';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}

/// Example: Bookings Controller using API (converted to ChangeNotifier)
class BookingsController extends ChangeNotifier {
  final BookingRepository _bookingRepo;

  List<BookingDto> bookings = [];
  bool isLoading = false;
  String error = '';
  String selectedStatus = 'upcoming';

  BookingsController([BookingRepository? bookingRepo]) : _bookingRepo = bookingRepo ?? BookingRepository(ApiClient(baseUrl: 'https://gym-trainer-backend-9lxr.onrender.com/api/v1')) {
    fetchBookings();
  }

  /// Fetch user's bookings
  Future<void> fetchBookings() async {
    isLoading = true;
    error = '';
    notifyListeners();

    try {
      final response = await _bookingRepo.getBookings(
        status: selectedStatus,
      );

      if (response.success && response.data != null) {
        bookings = response.data!.items;
      } else {
        error = response.error ?? 'Failed to load bookings';
      }
    } catch (e) {
      error = 'Error: ${e.toString()}';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// Create new booking
  Future<bool> createBooking({
    required String trainerId,
    required DateTime scheduledAt,
    required int duration,
  }) async {
    isLoading = true;
    notifyListeners();

    try {
      final request = CreateBookingRequest(
        trainerId: trainerId,
        scheduledAt: scheduledAt,
        durationMinutes: duration,
      );

      final response = await _bookingRepo.createBooking(request);

      if (response.success) {
        showAppSnackBar('Success', 'Booking created successfully');
        await fetchBookings();
        return true;
      } else {
        showAppSnackBar('Error', response.error ?? 'Booking failed');
        return false;
      }
    } catch (e) {
      showAppSnackBar('Error', e.toString());
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// Cancel booking
  Future<void> cancelBooking(String bookingId) async {
    try {
      final response = await _bookingRepo.cancelBooking(bookingId);

      if (response.success) {
        showAppSnackBar('Success', 'Booking cancelled');
        bookings.removeWhere((b) => b.id == bookingId);
        notifyListeners();
      } else {
        showAppSnackBar('Error', response.error ?? 'Cancellation failed');
      }
    } catch (e) {
      showAppSnackBar('Error', e.toString());
    }
  }

  /// Filter by status
  Future<void> filterByStatus(String status) async {
    selectedStatus = status;
    await fetchBookings();
  }
}
