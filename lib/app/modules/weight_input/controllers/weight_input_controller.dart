import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../routes/app_router.dart';
import '../../../services/snackbar_service.dart';
import '../../../services/user_profile_service.dart';

class WeightInputController extends GetxController {
  var weight = Rx<int?>(null);
  final weightController = TextEditingController();

  void setWeight(int value) {
    weight.value = value;
    weightController.text = value.toString();
  }

  void nextStep() {
    if (weight.value != null && weight.value! > 0) {
      Get.find<UserProfileService>().weight.value = weight.value!;
      AppRouter.push('/height-input');
    } else {
      SnackbarService.show('Error', 'Please enter a valid weight');
    }
  }

  void goBack() {
    AppRouter.pop();
  }

  @override
  void onClose() {
    weightController.dispose();
    super.onClose();
  }
}
