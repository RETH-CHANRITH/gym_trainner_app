import 'package:flutter/foundation.dart';
import 'package:gym_trainer/app/utils/app_scaffold_messenger.dart';
import 'package:flutter/material.dart';
import '../../../services/user_profile_service.dart';

class GenderSelectionController extends ChangeNotifier {
  final UserProfileService _profile;
  String? selectedGender;

  GenderSelectionController(this._profile);

  void selectGender(String gender) {
    selectedGender = gender;
    notifyListeners();
  }

  void nextStep() {
    if (selectedGender != null) {
      _profile.gender.value = selectedGender!;
      navigateToNamed('/age-input');
    } else {
      showAppSnackBar('Error', 'Please select your gender');
    }
  }

  void goBack() {
    navigateBack();
  }
}
