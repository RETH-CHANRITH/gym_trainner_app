import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../routes/app_router.dart';
import '../../../services/snackbar_service.dart';
import '../../../services/user_profile_service.dart';

class FitnessLevelState {
  const FitnessLevelState({this.selectedLevel});

  final String? selectedLevel;

  FitnessLevelState copyWith({String? selectedLevel}) {
    return FitnessLevelState(selectedLevel: selectedLevel ?? this.selectedLevel);
  }
}

final fitnessLevelControllerProvider =
    NotifierProvider<FitnessLevelController, FitnessLevelState>(
      FitnessLevelController.new,
    );

class FitnessLevelController extends Notifier<FitnessLevelState> {
  @override
  FitnessLevelState build() {
    return const FitnessLevelState();
  }

  final levels = [
    {'id': 'beginner', 'label': 'Beginner', 'description': 'Just starting out'},
    {
      'id': 'intermediate',
      'label': 'Intermediate',
      'description': 'Some experience',
    },
    {'id': 'advanced', 'label': 'Advanced', 'description': 'Very experienced'},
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
      ref.read(userProfileControllerProvider.notifier).setFitnessLevel(label);
      AppRouter.push('/notification-permission');
    } else {
      SnackbarService.show('Error', 'Please select your fitness level');
    }
  }

  void goBack() {
    AppRouter.pop();
  }
}
