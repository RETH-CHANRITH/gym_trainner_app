import 'package:flutter/foundation.dart';
// Get is no longer required here after snackbar migration.
import 'package:gym_trainer/app/utils/app_scaffold_messenger.dart';
import '../../../services/bookings_service.dart';
import '../../wallet/controllers/wallet_controller.dart';

class MyBookingsController extends ChangeNotifier {
  int tabIndex = 0;

  final BookingsService _bookings;
  final WalletController _wallet;

  MyBookingsController(this._bookings, this._wallet);

  /// Live reference — reacts instantly to any change made elsewhere.
  List<Map<String, dynamic>> get upcomingBookings => _bookings.upcomingBookings;

  /// Live reference — reacts instantly to any change made elsewhere.
  List<Map<String, dynamic>> get pastBookings => _bookings.pastBookings;

  void setTab(int index) {
    tabIndex = index;
    notifyListeners();
  }

  void cancelBooking(int index) {
    _bookings.cancelBooking(index);
    showAppSnackBar('Booking Cancelled', 'Your session has been cancelled.');
  }

  void payForSession(int index) {
    final booking = upcomingBookings[index];
    final trainerName = booking['trainer'] as String;
    final price = booking['price'] as int;
    final portrait = booking['portrait'] as int?;
    final success = _wallet.payForSession(
      trainerName,
      price,
      portrait: portrait,
    );
    if (success) {
      _bookings.markPaid(index);
      showAppSnackBar('Payment Successful', '\$$price paid for your session with $trainerName.');
    }
  }
}
