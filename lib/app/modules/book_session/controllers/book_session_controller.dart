import 'package:gym_trainer/app/utils/app_scaffold_messenger.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../../services/bookings_service.dart';

class BookSessionController extends ChangeNotifier {
  DateTime? selectedDate;
  String selectedSlot = '';
  String selectedType = '1-on-1';
  String trainerName = 'Alex Carter';
  String specialty = 'Strength & HIIT';
  int? portrait;
  int price = 65;
  bool isSubmitting = false;

  final List<String> sessionTypes = ['1-on-1', 'Group', 'Online'];

  final BookingsService _bookings;

  BookSessionController(this._bookings) {
    final ctx = appNavigatorKey.currentContext;
    final args = ctx != null ? ModalRoute.of(ctx)?.settings.arguments as Map<String, dynamic>? : null;
    if (args != null) {
      trainerName = args['name'] as String? ?? trainerName;
      specialty = args['specialty'] as String? ?? specialty;
      portrait = args['portrait'] as int?;
      price = (args['price'] as int?) ?? price;
      final initialType = args['type'] as String?;
      if (initialType != null && sessionTypes.contains(initialType)) {
        selectedType = initialType;
      }
      final initialTime = args['time'] as String?;
      if (initialTime != null) {
        selectedSlot = initialTime;
      }
    }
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

  void pickDate(DateTime date) {
    selectedDate = date;
    notifyListeners();
  }

  void pickQuickDate(int daysFromNow) {
    selectedDate = DateTime.now().add(Duration(days: daysFromNow));
    notifyListeners();
  }

  void pickSlot(String slot) {
    selectedSlot = slot;
    notifyListeners();
  }

  void pickType(String type) {
    selectedType = type;
    notifyListeners();
  }

  bool get canConfirm => selectedDate != null && selectedSlot.isNotEmpty;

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
    if (isSubmitting) return;
    if (selectedDate == null || selectedSlot.isEmpty) {
      showAppSnackBar('Incomplete', 'Please select a date and time slot');
      return;
    }
    final formattedDate = _formatBookingDate(selectedDate!);
    final hasConflict = _bookings.hasUpcomingConflict(
      trainer: trainerName,
      date: formattedDate,
      time: selectedSlot,
    );
    if (hasConflict) {
      showAppSnackBar('Already Booked', 'You already have this session in upcoming bookings.');
      return;
    }

    isSubmitting = true;

    _bookings.addBooking({
      'trainer': trainerName,
      'specialty': specialty,
      'date': formattedDate,
      'time': selectedSlot,
      'type': selectedType,
      'status': 'pending',
      'portrait': portrait,
      'price': price,
      'paid': false,
    });

    showAppSnackBar('Booking Confirmed', '$trainerName has been added to your upcoming bookings.');
    isSubmitting = false;
    notifyListeners();
    navigateToNamedReplace('/my-bookings', arguments: {'tab': 0});
  }
}
