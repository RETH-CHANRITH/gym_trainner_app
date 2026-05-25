import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:gym_trainer/app/utils/app_scaffold_messenger.dart';
import '../../../services/user_profile_service.dart';

class WeightInputController extends ChangeNotifier {
  int? weight;
  final weightController = TextEditingController();
  final UserProfileService _profile;

  WeightInputController(this._profile);

  void setWeight(int value) {
    weight = value;
    weightController.text = value.toString();
    notifyListeners();
  }

  void nextStep() {
    if (weight != null && weight! > 0) {
      _profile.weight.value = weight!;
      navigateToNamed('/height-input');
    } else {
      showAppSnackBar('Error', 'Please enter a valid weight');
    }
  }

  void goBack() {
    navigateBack();
  }

  @override
  void dispose() {
    weightController.dispose();
    super.dispose();
  }
}
