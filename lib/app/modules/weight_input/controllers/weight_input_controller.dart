import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../routes/app_router.dart';
import '../../../services/snackbar_service.dart';
import '../../../services/user_profile_service.dart';

class WeightInputState {
  const WeightInputState({this.weight});

  final int? weight;

  WeightInputState copyWith({int? weight}) {
    return WeightInputState(weight: weight ?? this.weight);
  }
}

final weightInputControllerProvider =
    AutoDisposeNotifierProvider<WeightInputController, WeightInputState>(
      WeightInputController.new,
    );

class WeightInputController extends AutoDisposeNotifier<WeightInputState> {
  late final TextEditingController weightController;

  @override
  WeightInputState build() {
    weightController = TextEditingController();
    ref.onDispose(weightController.dispose);
    return const WeightInputState();
  }

  void setWeight(int value) {
    state = state.copyWith(weight: value);
    weightController.text = value.toString();
  }

  void nextStep() {
    final value = state.weight;
    if (value != null && value > 0) {
      ref.read(userProfileControllerProvider.notifier).setWeight(value);
      AppRouter.push('/height-input');
    } else {
      SnackbarService.show('Error', 'Please enter a valid weight');
    }
  }

  void goBack() {
    AppRouter.pop();
  }
}
