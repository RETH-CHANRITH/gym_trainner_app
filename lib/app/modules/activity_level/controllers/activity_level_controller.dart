import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../routes/app_router.dart';
import '../../../services/snackbar_service.dart';
import '../../../services/user_profile_service.dart';

class ActivityLevelState {
  const ActivityLevelState({this.selectedLevel});

  final String? selectedLevel;

  ActivityLevelState copyWith({String? selectedLevel}) {
    return ActivityLevelState(selectedLevel: selectedLevel ?? this.selectedLevel);
  }
}

final activityLevelControllerProvider =
    NotifierProvider<ActivityLevelController, ActivityLevelState>(
      ActivityLevelController.new,
    );

class ActivityLevelController extends Notifier<ActivityLevelState> {
  @override
  ActivityLevelState build() {
    return const ActivityLevelState();
  }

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

  void selectLevel(String level) {
    state = state.copyWith(selectedLevel: level);
  }

  void nextStep() {
    final selectedLevel = state.selectedLevel;
    if (selectedLevel != null) {
      final label =
          levels.firstWhere(
                (l) => l['id'] == selectedLevel,
                orElse: () => {'label': selectedLevel},
              )['label']
              as String;
      ref.read(userProfileControllerProvider.notifier).setActivityLevel(label);
      AppRouter.push('/fitness-level');
    } else {
      SnackbarService.show('Error', 'Please select your activity level');
    }
  }

  void goBack() {
    AppRouter.pop();
  }
}
