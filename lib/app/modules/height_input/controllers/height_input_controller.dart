import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:gym_trainer/app/utils/app_scaffold_messenger.dart';
import '../../../services/user_profile_service.dart';

class HeightInputController extends ChangeNotifier {
  final UserProfileService _profile;
  int? height;
  final heightController = TextEditingController();

  HeightInputController(this._profile);

  void setHeight(int value) {
    height = value;
    heightController.text = value.toString();
    notifyListeners();
  }

  void nextStep() {
    if (height != null && height! > 0) {
      _profile.height.value = height!;
      navigateToNamed('/fitness-goal');
    } else {
      showAppSnackBar('Error', 'Please enter a valid height');
    }
  }

  void goBack() {
    navigateBack();
  }

  @override
  void dispose() {
    heightController.dispose();
    super.dispose();
  }
}
