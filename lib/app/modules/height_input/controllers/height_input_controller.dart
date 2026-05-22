import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../routes/app_router.dart';
import '../../../services/snackbar_service.dart';
import '../../../services/user_profile_service.dart';

class HeightInputState {
  const HeightInputState({this.height});

  final int? height;

  HeightInputState copyWith({int? height}) {
    return HeightInputState(height: height ?? this.height);
  }
}

final heightInputControllerProvider =
    AutoDisposeNotifierProvider<HeightInputController, HeightInputState>(
      HeightInputController.new,
    );

class HeightInputController extends AutoDisposeNotifier<HeightInputState> {
  late final TextEditingController heightController;

  @override
  HeightInputState build() {
    heightController = TextEditingController();
    ref.onDispose(heightController.dispose);
    return const HeightInputState();
  }

  void setHeight(int value) {
    state = state.copyWith(height: value);
    heightController.text = value.toString();
  }

  void nextStep() {
    final value = state.height;
    if (value != null && value > 0) {
      ref.read(userProfileControllerProvider.notifier).setHeight(value);
      AppRouter.push('/fitness-goal');
    } else {
      SnackbarService.show('Error', 'Please enter a valid height');
    }
  }

  void goBack() {
    AppRouter.pop();
  }
}
