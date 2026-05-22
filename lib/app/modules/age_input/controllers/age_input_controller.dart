import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../routes/app_router.dart';
import '../../../services/snackbar_service.dart';
import '../../../services/user_profile_service.dart';

class AgeInputState {
  const AgeInputState({this.age});

  final int? age;

  AgeInputState copyWith({int? age}) {
    return AgeInputState(age: age ?? this.age);
  }
}

final ageInputControllerProvider =
    AutoDisposeNotifierProvider<AgeInputController, AgeInputState>(
      AgeInputController.new,
    );

class AgeInputController extends AutoDisposeNotifier<AgeInputState> {
  late final TextEditingController ageController;

  @override
  AgeInputState build() {
    ageController = TextEditingController();
    ref.onDispose(ageController.dispose);
    return const AgeInputState();
  }

  void setAge(int value) {
    state = state.copyWith(age: value);
    ageController.text = value.toString();
  }

  void nextStep() {
    final value = state.age;
    if (value != null && value > 0 && value < 150) {
      ref.read(userProfileControllerProvider.notifier).setAge(value);
      AppRouter.push('/weight-input');
    } else {
      SnackbarService.show('Error', 'Please enter a valid age');
    }
  }

  void goBack() {
    AppRouter.pop();
  }
}
