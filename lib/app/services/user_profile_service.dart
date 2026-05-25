import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as fa;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'dart:developer' as developer;
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UserProfileService extends ChangeNotifier {
  final _auth = fa.FirebaseAuth.instance;
  final _picker = ImagePicker();
  final _supabase = Supabase.instance.client;
  StreamSubscription<fa.User?>? _authSub;

  final name = ValueNotifier<String>('User');
  final email = ValueNotifier<String>('');
  final photoUrl = ValueNotifier<String>('');
  final isUploadingPhoto = ValueNotifier<bool>(false);

  final gender = ValueNotifier<String>('Male');
  final age = ValueNotifier<int>(25);
  final weight = ValueNotifier<int>(70);
  final height = ValueNotifier<int>(170);
  final fitnessGoal = ValueNotifier<String>('Muscle Gain');
  final activityLevel = ValueNotifier<String>('Moderately Active');
  final fitnessLevel = ValueNotifier<String>('Intermediate');

  UserProfileService() {
    for (final listenable in <Listenable>[
      name,
      email,
      photoUrl,
      isUploadingPhoto,
      gender,
      age,
      weight,
      height,
      fitnessGoal,
      activityLevel,
      fitnessLevel,
    ]) {
      listenable.addListener(notifyListeners);
    }
  }

  Future<UserProfileService> init() async {
    _applyAuthUser(_auth.currentUser);
    _authSub = _auth.authStateChanges().listen(_applyAuthUser);
    return this;
  }

  void _applyAuthUser(fa.User? user) {
    if (user == null) {
      email.value = '';
      photoUrl.value = '';
      if (name.value.trim().isEmpty) {
        name.value = 'User';
      }
      return;
    }

    final display = user.displayName?.trim() ?? '';
    final mail = user.email?.trim() ?? '';

    if (display.isNotEmpty) {
      name.value = display;
    } else if (mail.isNotEmpty) {
      name.value = mail.split('@').first;
    }

    email.value = mail;
    photoUrl.value = user.photoURL?.trim() ?? '';
  }

  Future<void> updateProfile({
    required String fullName,
    required String selectedGender,
    required int selectedAge,
    required int selectedWeight,
    required int selectedHeight,
    required String selectedGoal,
    required String selectedActivity,
    required String selectedFitness,
  }) async {
    name.value = fullName;
    gender.value = selectedGender;
    age.value = selectedAge;
    weight.value = selectedWeight;
    height.value = selectedHeight;
    fitnessGoal.value = selectedGoal;
    activityLevel.value = selectedActivity;
    fitnessLevel.value = selectedFitness;

    final current = _auth.currentUser;
    if (current != null &&
        fullName.trim().isNotEmpty &&
        current.displayName != fullName.trim()) {
      await current.updateDisplayName(fullName.trim());
    }
  }

  Future<bool> pickAndUploadProfilePhoto() async {
    final current = _auth.currentUser;
    if (current == null) {
      _showMessage(null, 'Login required', 'Please login first to update photo.');
      return false;
    }

    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1280,
      maxHeight: 1280,
    );

    if (picked == null) {
      return false;
    }

    isUploadingPhoto.value = true;
    try {
      final bytes = await picked.readAsBytes();
      final ext = picked.path.split('.').last.toLowerCase();
      final safeExt = ext.isEmpty ? 'jpg' : ext;
      final path =
          'profiles/${current.uid}_${DateTime.now().millisecondsSinceEpoch}.$safeExt';

      await _supabase.storage
          .from('images')
          .uploadBinary(
            path,
            bytes,
            fileOptions: FileOptions(
              upsert: true,
              contentType: _contentTypeFor(safeExt),
            ),
          );

      final publicUrl = _supabase.storage.from('images').getPublicUrl(path);
      await current.updatePhotoURL(publicUrl);
      photoUrl.value = publicUrl;
      _showMessage(null, 'Updated', 'Profile image updated successfully.');
      return true;
    } catch (_) {
      _showMessage(null, 'Upload failed', 'Could not upload profile image.');
      return false;
    } finally {
      isUploadingPhoto.value = false;
    }
  }

  void _showMessage(BuildContext? context, String title, String message) {
    final text = '$title: $message';
    if (context != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
      );
    } else {
      developer.log(text, name: 'UserProfileService');
    }
  }

  String _contentTypeFor(String ext) {
    switch (ext) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'heic':
        return 'image/heic';
      case 'jpeg':
      case 'jpg':
      default:
        return 'image/jpeg';
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    for (final listenable in <Listenable>[
      name,
      email,
      photoUrl,
      isUploadingPhoto,
      gender,
      age,
      weight,
      height,
      fitnessGoal,
      activityLevel,
      fitnessLevel,
    ]) {
      listenable.removeListener(notifyListeners);
      if (listenable is ValueNotifier) {
        listenable.dispose();
      }
    }
    super.dispose();
  }
}
