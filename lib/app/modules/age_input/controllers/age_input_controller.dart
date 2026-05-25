import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:gym_trainer/app/utils/app_scaffold_messenger.dart';
import '../../../services/user_profile_service.dart';

class AgeInputController extends ChangeNotifier {
  final UserProfileService _profile;
  int? age;
  final ageController = TextEditingController();

  AgeInputController(this._profile);

  void setAge(int value) {
    age = value;
    ageController.text = value.toString();
    notifyListeners();
  }

  void nextStep() {
    if (age != null && age! > 0 && age! < 150) {
      _profile.age.value = age!;
      navigateToNamed('/weight-input');
    } else {
      showAppSnackBar('Error', 'Please enter a valid age');
    }
  }

  void goBack() {
    navigateBack();
  }

  @override
  void dispose() {
    ageController.dispose();
    super.dispose();
  }
}
