import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../routes/app_router.dart';
import '../../../services/snackbar_service.dart';
import '../../../services/user_profile_service.dart';

class AgeInputController extends GetxController {
  var age = Rx<int?>(null);
  final ageController = TextEditingController();

  void setAge(int value) {
    age.value = value;
    ageController.text = value.toString();
  }

  void nextStep() {
    if (age.value != null && age.value! > 0 && age.value! < 150) {
      Get.find<UserProfileService>().age.value = age.value!;
      AppRouter.push('/weight-input');
    } else {
      SnackbarService.show('Error', 'Please enter a valid age');
    }
  }

  void goBack() {
    AppRouter.pop();
  }

  @override
  void onClose() {
    ageController.dispose();
    super.onClose();
  }
}
