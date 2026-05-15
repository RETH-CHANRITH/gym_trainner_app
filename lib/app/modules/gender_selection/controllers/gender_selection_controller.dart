import 'package:get/get.dart';
import '../../../routes/app_router.dart';
import '../../../services/snackbar_service.dart';
import '../../../services/user_profile_service.dart';

class GenderSelectionController extends GetxController {
  var selectedGender = Rx<String?>(null);

  void selectGender(String gender) {
    selectedGender.value = gender;
  }

  void nextStep() {
    if (selectedGender.value != null) {
      Get.find<UserProfileService>().gender.value = selectedGender.value!;
      AppRouter.push('/age-input');
    } else {
      SnackbarService.show('Error', 'Please select your gender');
    }
  }

  void goBack() {
    AppRouter.pop();
  }
}
