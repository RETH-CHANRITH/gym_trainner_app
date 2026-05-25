import 'package:flutter/foundation.dart';
import 'package:gym_trainer/app/utils/app_scaffold_messenger.dart';
import 'package:flutter/material.dart';
import '../../../services/user_profile_service.dart';

class FitnessGoalController extends ChangeNotifier {
  final UserProfileService _profile;
  String? selectedGoal;

  final goals = [
    {'id': 'weight_loss', 'label': 'Weight Loss', 'icon': '⚖️'},
    {'id': 'muscle_gain', 'label': 'Muscle Gain', 'icon': '💪'},
    {'id': 'endurance', 'label': 'Build Endurance', 'icon': '🏃'},
    {'id': 'flexibility', 'label': 'Improve Flexibility', 'icon': '🧘'},
  ];

  FitnessGoalController(this._profile);

  void selectGoal(String goal) {
    selectedGoal = goal;
    notifyListeners();
  }

  void nextStep() {
    if (selectedGoal != null) {
      final label =
          goals.firstWhere(
                (g) => g['id'] == selectedGoal,
                orElse: () => {'label': selectedGoal!},
              )['label']
              as String;
      _profile.fitnessGoal.value = label;
      navigateToNamed('/activity-level');
    } else {
      showAppSnackBar('Error', 'Please select your fitness goal');
    }
  }

  void goBack() {
    navigateBack();
  }
}
