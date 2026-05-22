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
      ref.read(userProfileControllerProvider.notifier).setGender(selectedGender);
      AppRouter.push('/age-input');
    } else {
      SnackbarService.show('Error', 'Please select your gender');
    }
  }

  void goBack() {
    AppRouter.pop();
  }
}
