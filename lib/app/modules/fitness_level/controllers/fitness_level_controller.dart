import 'package:flutter/foundation.dart';
import 'package:gym_trainer/app/utils/app_scaffold_messenger.dart';
import '../../../services/user_profile_service.dart';

class FitnessLevelController extends ChangeNotifier {
  final UserProfileService _profile;
  String? selectedLevel;

  final levels = [
    {'id': 'beginner', 'label': 'Beginner', 'description': 'Just starting out'},
    {
      'id': 'intermediate',
      'label': 'Intermediate',
      'description': 'Some experience',
    },
    {'id': 'advanced', 'label': 'Advanced', 'description': 'Very experienced'},
  ];

  FitnessLevelController(this._profile);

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
      _profile.fitnessLevel.value = label;
      navigateToNamed('/notification-permission');
    } else {
      showAppSnackBar('Error', 'Please select your fitness level');
    }
  }

  void goBack() {
    navigateBack();
  }
}
