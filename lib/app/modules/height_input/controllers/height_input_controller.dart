import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../routes/app_router.dart';
import '../../../services/snackbar_service.dart';
import '../../../services/user_profile_service.dart';

class HeightInputController extends GetxController {
  var height = Rx<int?>(null);
  final heightController = TextEditingController();

  void setHeight(int value) {
    height.value = value;
    heightController.text = value.toString();
  }

  void nextStep() {
    if (height.value != null && height.value! > 0) {
      Get.find<UserProfileService>().height.value = height.value!;
      AppRouter.push('/fitness-goal');
    } else {
      SnackbarService.show('Error', 'Please enter a valid height');
    }
  }

  void goBack() {
    AppRouter.pop();
  }

  @override
  void onClose() {
    heightController.dispose();
    super.onClose();
  }
}
