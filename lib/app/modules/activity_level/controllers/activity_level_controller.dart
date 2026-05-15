import 'package:get/get.dart';
import '../../../routes/app_router.dart';
import '../../../services/snackbar_service.dart';
import '../../../services/user_profile_service.dart';

class ActivityLevelController extends GetxController {
  var selectedLevel = Rx<String?>(null);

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
    selectedLevel.value = level;
  }

  void nextStep() {
    if (selectedLevel.value != null) {
      final label =
          levels.firstWhere(
                (l) => l['id'] == selectedLevel.value,
                orElse: () => {'label': selectedLevel.value!},
              )['label']
              as String;
      Get.find<UserProfileService>().activityLevel.value = label;
      AppRouter.push('/fitness-level');
    } else {
      SnackbarService.show('Error', 'Please select your activity level');
    }
  }

  void goBack() {
    AppRouter.pop();
  }
}
