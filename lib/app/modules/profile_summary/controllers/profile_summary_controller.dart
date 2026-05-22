import 'package:get/get.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../routes/app_pages.dart';
import '../../../routes/app_router.dart';
import '../../../services/snackbar_service.dart';
import '../../../services/user_profile_service.dart';

class ProfileSummaryController extends GetxController {
  // Access the profile state and controller via Riverpod providers
  UserProfileState get profile => ProviderContainer().read(userProfileControllerProvider);
  UserProfileController get profileController => ProviderContainer().read(userProfileControllerProvider.notifier);
  Worker? _profileWorker;

  @override
  void onInit() {
    super.onInit();
    _profileWorker = everAll(
      [
        // use state values from Riverpod provider
        profile.name,
        profile.email,
        profile.photoUrl,
        profile.gender,
        profile.age,
        profile.weight,
        profile.height,
        profile.fitnessGoal,
        profile.activityLevel,
        profile.fitnessLevel,
        profile.isUploadingPhoto,
      ],
      (_) {
        update();
      },
    );
  }

  Future<void> changeProfileImage() async {
    await profileController.pickAndUploadProfilePhoto();
  }

  Future<bool> saveProfile({
    required String fullName,
    required String selectedGender,
    required String ageText,
    required String weightText,
    required String heightText,
    required String selectedGoal,
    required String selectedActivity,
    required String selectedFitness,
  }) async {
    final age = int.tryParse(ageText.trim());
    final weight = int.tryParse(weightText.trim());
    final height = int.tryParse(heightText.trim());

    if (fullName.trim().isEmpty ||
        age == null ||
        weight == null ||
        height == null) {
      SnackbarService.show(
        'Invalid Input',
        'Please fill all fields correctly.',
      );
      return false;
    }

    await profileController.updateProfile(
      fullName: fullName.trim(),
      selectedGender: selectedGender,
      selectedAge: age,
      selectedWeight: weight,
      selectedHeight: height,
      selectedGoal: selectedGoal,
      selectedActivity: selectedActivity,
      selectedFitness: selectedFitness,
    );

    SnackbarService.show('Saved', 'Your profile has been updated.');
    return true;
  }

  void completeProfile() {
    // Navigate to profile screen and clear previous routes
    AppRouter.go(Routes.PROFILE);
  }

  void goBack() {
    AppRouter.pop();
  }

  @override
  void onClose() {
    _profileWorker?.dispose();
    super.onClose();
  }
}
