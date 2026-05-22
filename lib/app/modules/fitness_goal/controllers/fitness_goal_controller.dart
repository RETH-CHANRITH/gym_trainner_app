import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../routes/app_router.dart';
import '../../../services/snackbar_service.dart';
import '../../../services/user_profile_service.dart';

class FitnessGoalState {
  const FitnessGoalState({this.selectedGoal});

  final String? selectedGoal;

  FitnessGoalState copyWith({String? selectedGoal}) {
    return FitnessGoalState(selectedGoal: selectedGoal ?? this.selectedGoal);
  }
}

final fitnessGoalControllerProvider =
    NotifierProvider<FitnessGoalController, FitnessGoalState>(
      FitnessGoalController.new,
    );

class FitnessGoalController extends Notifier<FitnessGoalState> {
  @override
  FitnessGoalState build() {
    return const FitnessGoalState();
  }

  final goals = [
    {'id': 'weight_loss', 'label': 'Weight Loss', 'icon': '⚖️'},
    {'id': 'muscle_gain', 'label': 'Muscle Gain', 'icon': '💪'},
    {'id': 'endurance', 'label': 'Build Endurance', 'icon': '🏃'},
    {'id': 'flexibility', 'label': 'Improve Flexibility', 'icon': '🧘'},
  ];

  void selectGoal(String goal) {
    state = state.copyWith(selectedGoal: goal);
  }

  void nextStep() {
    final selectedGoal = state.selectedGoal;
    if (selectedGoal != null) {
      final label =
          goals.firstWhere(
                (g) => g['id'] == selectedGoal,
                orElse: () => {'label': selectedGoal},
              )['label']
              as String;
      ref.read(userProfileControllerProvider.notifier).setFitnessGoal(label);
      AppRouter.push('/activity-level');
    } else {
      SnackbarService.show('Error', 'Please select your fitness goal');
    }
  }

  void goBack() {
    AppRouter.pop();
  }
}
