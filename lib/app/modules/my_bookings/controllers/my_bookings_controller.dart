import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../routes/app_router.dart';
import '../../../services/snackbar_service.dart';
import '../../../services/bookings_service.dart';
import '../../wallet/controllers/wallet_controller.dart';

class MyBookingsState {
  const MyBookingsState({this.tabIndex = 0});

  final int tabIndex;

  MyBookingsState copyWith({int? tabIndex}) {
    return MyBookingsState(tabIndex: tabIndex ?? this.tabIndex);
  }
}

final myBookingsControllerProvider =
    AutoDisposeNotifierProvider<MyBookingsController, MyBookingsState>(
      MyBookingsController.new,
    );

class MyBookingsController extends AutoDisposeNotifier<MyBookingsState> {
  @override
  MyBookingsState build() {
    final args = AppRouter.currentExtra;
    final initialTab = args is Map && args['tab'] == 1 ? 1 : 0;
    return MyBookingsState(tabIndex: initialTab);
  }

  void setTab(int index) => state = state.copyWith(tabIndex: index);

  void cancelBooking(int index) {
    ref.read(bookingsControllerProvider.notifier).cancelBooking(index);
    SnackbarService.show(
      'Booking Cancelled',
      'Your session has been cancelled.',
    );
  }

  void payForSession(int index) {
    final booking = ref.read(bookingsControllerProvider).upcomingBookings[index];
    final trainerName = booking['trainer'] as String;
    final price = booking['price'] as int;
    final portrait = booking['portrait'] as int?;
    final success = ref
        .read(walletControllerProvider.notifier)
        .payForSession(
      trainerName,
      price,
      portrait: portrait,
    );
    if (success) {
      ref.read(bookingsControllerProvider.notifier).markPaid(index);
      SnackbarService.show(
        'Payment Successful',
        '\$$price paid for your session with $trainerName.',
      );
    }
  }
}
