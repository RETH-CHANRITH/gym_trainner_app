import 'package:flutter/foundation.dart';
import 'package:gym_trainer/app/utils/app_scaffold_messenger.dart';
import 'package:flutter/material.dart';
import '../../../services/user_profile_service.dart';

class ActivityLevelController extends ChangeNotifier {
  final UserProfileService _profile;
  String? selectedLevel;

  final levels = [
    {
      'id': 'sedentary',
      'label': 'Sedentary',
      'description': 'Little or no exercise',
    },
    {
      'id': 'lightly_active',
      'label': 'Lightly Active',
      'description': '1-3 days per week',
    },
    {
      'id': 'moderately_active',
      'label': 'Moderately Active',
      'description': '3-5 days per week',
    },
    {
      'id': 'very_active',
      'label': 'Very Active',
      'description': '6-7 days per week',
    },
  ];

  ActivityLevelController(this._profile);

  void selectLevel(String level) {
    selectedLevel = level;
    notifyListeners();
  }

  void nextStep() {
    if (selectedLevel != null) {
      final label =
          levels.firstWhere(
                (l) => l['id'] == selectedLevel,
                orElse: () => {'label': selectedLevel!},
              )['label']
              as String;
      _profile.activityLevel.value = label;
      navigateToNamed('/fitness-level');
    } else {
      showAppSnackBar('Error', 'Please select your activity level');
    }
  }

  void goBack() {
    navigateBack();
  }
}
