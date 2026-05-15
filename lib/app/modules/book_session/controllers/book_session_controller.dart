import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../routes/app_router.dart';
import '../../../services/snackbar_service.dart';
import '../../../services/bookings_service.dart';

class BookSessionState {
  const BookSessionState({
    this.selectedDate,
    this.selectedSlot = '',
    this.selectedType = '1-on-1',
    this.trainerName = 'Alex Carter',
    this.specialty = 'Strength & HIIT',
    this.portrait,
    this.price = 65,
    this.isSubmitting = false,
  });

  final DateTime? selectedDate;
  final String selectedSlot;
  final String selectedType;
  final String trainerName;
  final String specialty;
  final int? portrait;
  final int price;
  final bool isSubmitting;

  BookSessionState copyWith({
    DateTime? selectedDate,
    String? selectedSlot,
    String? selectedType,
    String? trainerName,
    String? specialty,
    int? portrait,
    int? price,
    bool? isSubmitting,
  }) {
    return BookSessionState(
      selectedDate: selectedDate ?? this.selectedDate,
      selectedSlot: selectedSlot ?? this.selectedSlot,
      selectedType: selectedType ?? this.selectedType,
      trainerName: trainerName ?? this.trainerName,
      specialty: specialty ?? this.specialty,
      portrait: portrait ?? this.portrait,
      price: price ?? this.price,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }
}

final bookSessionControllerProvider =
    AutoDisposeNotifierProvider<BookSessionController, BookSessionState>(
      BookSessionController.new,
    );

class BookSessionController extends AutoDisposeNotifier<BookSessionState> {
  final List<String> sessionTypes = ['1-on-1', 'Group', 'Online'];

  @override
  BookSessionState build() {
    final args = AppRouter.currentExtra;
    if (args is Map<String, dynamic>) {
      return BookSessionState(
        trainerName: args['name'] as String? ?? 'Alex Carter',
        specialty: args['specialty'] as String? ?? 'Strength & HIIT',
        portrait: args['portrait'] as int?,
        price: (args['price'] as int?) ?? 65,
        selectedType:
            args['type'] is String && sessionTypes.contains(args['type'])
                ? args['type'] as String
                : '1-on-1',
        selectedSlot: args['time'] as String? ?? '',
      );
    }

    return const BookSessionState();
  }

  final List<Map<String, dynamic>> morningSlots = [
    {'time': '06:00 AM', 'available': true},
    {'time': '07:00 AM', 'available': true},
    {'time': '08:00 AM', 'available': false},
    {'time': '09:00 AM', 'available': true},
  ];

  final List<Map<String, dynamic>> afternoonSlots = [
    {'time': '12:00 PM', 'available': true},
    {'time': '01:00 PM', 'available': false},
    {'time': '02:00 PM', 'available': true},
    {'time': '03:00 PM', 'available': true},
  ];

  final List<Map<String, dynamic>> eveningSlots = [
    {'time': '05:00 PM', 'available': true},
    {'time': '06:00 PM', 'available': true},
    {'time': '07:00 PM', 'available': false},
    {'time': '08:00 PM', 'available': true},
  ];

  void pickDate(DateTime date) => state = state.copyWith(selectedDate: date);

  void pickQuickDate(int daysFromNow) =>
      state = state.copyWith(
        selectedDate: DateTime.now().add(Duration(days: daysFromNow)),
      );

  void pickSlot(String slot) => state = state.copyWith(selectedSlot: slot);

  void pickType(String type) => state = state.copyWith(selectedType: type);

  bool get canConfirm =>
      state.selectedDate != null && state.selectedSlot.isNotEmpty;

  String _formatBookingDate(DateTime date) {
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    final weekday = weekdays[date.weekday - 1];
    final month = months[date.month - 1];
    return '$weekday, $month ${date.day}, ${date.year}';
  }

  void confirmBooking() {
    if (state.isSubmitting) return;
    if (state.selectedDate == null || state.selectedSlot.isEmpty) {
      SnackbarService.show(
        'Incomplete',
        'Please select a date and time slot',
      );
      return;
    }

    final formattedDate = _formatBookingDate(state.selectedDate!);
    final hasConflict = ref
        .read(bookingsControllerProvider.notifier)
        .hasUpcomingConflict(
      trainer: state.trainerName,
      date: formattedDate,
      time: state.selectedSlot,
    );
    if (hasConflict) {
      SnackbarService.show(
        'Already Booked',
        'You already have this session in upcoming bookings.',
      );
      return;
    }

    state = state.copyWith(isSubmitting: true);

    ref.read(bookingsControllerProvider.notifier).addBooking({
      'trainer': state.trainerName,
      'specialty': state.specialty,
      'date': formattedDate,
      'time': state.selectedSlot,
      'type': state.selectedType,
      'status': 'pending',
      'portrait': state.portrait,
      'price': state.price,
      'paid': false,
    });

    SnackbarService.show(
      'Booking Confirmed',
      '${state.trainerName} has been added to your upcoming bookings.',
    );
    state = state.copyWith(isSubmitting: false);
    AppRouter.go('/my-bookings', extra: {'tab': 0});
  }
}
