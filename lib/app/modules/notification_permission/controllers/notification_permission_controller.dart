import 'package:get/get.dart';
import '../../../routes/app_router.dart';

class NotificationPermissionController extends GetxController {
  var notificationEnabled = Rx<bool>(false);

  void toggleNotification(bool value) {
    notificationEnabled.value = value;
  }

  void nextStep() {
    AppRouter.push('/profile-summary');
  }

  void goBack() {
    AppRouter.pop();
  }
}
