import 'package:get/get.dart';
import '../../../routes/app_router.dart';
import '../../../services/snackbar_service.dart';
import '../../../services/user_profile_service.dart';

class FitnessLevelController extends GetxController {
  var selectedLevel = Rx<String?>(null);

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
      Get.find<UserProfileService>().fitnessLevel.value = label;
      AppRouter.push('/notification-permission');
    } else {
      SnackbarService.show('Error', 'Please select your fitness level');
    }
  }

  void goBack() {
    AppRouter.pop();
  }
}
