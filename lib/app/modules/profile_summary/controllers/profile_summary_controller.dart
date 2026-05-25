import 'package:gym_trainer/app/utils/app_scaffold_messenger.dart';
import 'package:flutter/foundation.dart';
import '../../../routes/app_pages.dart';
import '../../../services/user_profile_service.dart';

class ProfileSummaryController extends ChangeNotifier {
  final UserProfileService profile;
  final _listeners = <Listenable>[];
  final _callbacks = <Listenable, VoidCallback>{};

  ProfileSummaryController(this.profile) {
    // UserProfileService exposes ValueNotifiers; listen to them and call notifyListeners()
    _listeners.addAll([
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
    ]);
    for (final l in _listeners) {
      final cb = () => notifyListeners();
      _callbacks[l] = cb;
      l.addListener(cb);
    }
  }

  Future<void> changeProfileImage() async {
    await profile.pickAndUploadProfilePhoto();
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
      showAppSnackBar('Invalid Input', 'Please fill all fields correctly.');
      return false;
    }

    await profile.updateProfile(
      fullName: fullName.trim(),
      selectedGender: selectedGender,
      selectedAge: age,
      selectedWeight: weight,
      selectedHeight: height,
      selectedGoal: selectedGoal,
      selectedActivity: selectedActivity,
      selectedFitness: selectedFitness,
    );

    showAppSnackBar('Saved', 'Your profile has been updated.');
    return true;
  }

  void completeProfile() {
    // Navigate to profile screen and clear previous routes
    navigateToNamedAndRemoveAll(Routes.PROFILE);
  }

  void goBack() {
    navigateBack();
  }

  @override
  void dispose() {
    for (final l in _listeners) {
      final cb = _callbacks.remove(l);
      if (cb != null) {
        l.removeListener(cb);
      }
    }
    _listeners.clear();
    super.dispose();
  }
}
