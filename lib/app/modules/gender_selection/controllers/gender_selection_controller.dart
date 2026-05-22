import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../routes/app_router.dart';
import '../../../services/snackbar_service.dart';
import '../../../services/user_profile_service.dart';

class GenderSelectionState {
  const GenderSelectionState({this.selectedGender});

  final String? selectedGender;

  GenderSelectionState copyWith({String? selectedGender}) {
    return GenderSelectionState(
      selectedGender: selectedGender ?? this.selectedGender,
    );
  }
}

final genderSelectionControllerProvider =
    NotifierProvider<GenderSelectionController, GenderSelectionState>(
      GenderSelectionController.new,
    );

class GenderSelectionController extends Notifier<GenderSelectionState> {
  @override
  GenderSelectionState build() {
    return const GenderSelectionState();
  }

  void selectGender(String gender) {
    state = state.copyWith(selectedGender: gender);
  }

  void nextStep() {
    final selectedGender = state.selectedGender;
    if (selectedGender != null) {
      try {
        ref.read(userProfileControllerProvider.notifier).setGender(selectedGender);
        AppRouter.push('/age-input');
      } catch (err, st) {
        // Defensive: log and show snackbar so we can detect Dart-level errors
        // that may be happening during profile update or navigation.
        // Native crashes won't be caught here, but this helps isolate issues.
        // ignore: avoid_print
        print('GenderSelectionController.nextStep error: $err\n$st');
        SnackbarService.show('Error', 'An unexpected error occurred');
      }
    } else {
      SnackbarService.show('Error', 'Please select your gender');
    }
  }

  void goBack() {
    AppRouter.pop();
  }
}
