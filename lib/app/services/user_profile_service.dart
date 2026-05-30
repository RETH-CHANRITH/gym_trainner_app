import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as fa;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'snackbar_service.dart';

class UserProfileState {
  const UserProfileState({
    this.name,
    this.email,
    this.photoUrl,
    this.isUploadingPhoto = false,
    this.gender,
    this.age,
    this.weight,
    this.height,
    this.fitnessGoal,
    this.activityLevel,
    this.fitnessLevel,
  });

  final String? name;
  final String? email;
  final String? photoUrl;
  final bool isUploadingPhoto;
  final String? gender;
  final int? age;
  final int? weight;
  final int? height;
  final String? fitnessGoal;
  final String? activityLevel;
  final String? fitnessLevel;

  UserProfileState copyWith({
    String? name,
    String? email,
    String? photoUrl,
    bool? isUploadingPhoto,
    String? gender,
    int? age,
    int? weight,
    int? height,
    String? fitnessGoal,
    String? activityLevel,
    String? fitnessLevel,
  }) {
    return UserProfileState(
      name: name ?? this.name,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      isUploadingPhoto: isUploadingPhoto ?? this.isUploadingPhoto,
      gender: gender ?? this.gender,
      age: age ?? this.age,
      weight: weight ?? this.weight,
      height: height ?? this.height,
      fitnessGoal: fitnessGoal ?? this.fitnessGoal,
      activityLevel: activityLevel ?? this.activityLevel,
      fitnessLevel: fitnessLevel ?? this.fitnessLevel,
    );
  }
}

final userProfileControllerProvider =
    NotifierProvider<UserProfileController, UserProfileState>(
      UserProfileController.new,
    );

class UserProfileController extends Notifier<UserProfileState> {
  final _auth = fa.FirebaseAuth.instance;
  final _picker = ImagePicker();
  SupabaseClient? _supabase;
  StreamSubscription<fa.User?>? _authSub;

  @override
  UserProfileState build() {
    _authSub ??= _auth.authStateChanges().listen(_applyAuthUser);
    ref.onDispose(() => _authSub?.cancel());
    return _stateForUser(_auth.currentUser);
  }

  UserProfileState _stateForUser(fa.User? user) {
    if (user == null) {
      return const UserProfileState();
    }

    final display = user.displayName?.trim() ?? '';
    final mail = user.email?.trim() ?? '';
    final resolvedName =
        display.isNotEmpty
            ? display
            : (mail.isNotEmpty ? mail.split('@').first : null);

    return UserProfileState(
      name: resolvedName,
      email: mail.isEmpty ? null : mail,
      photoUrl:
          user.photoURL?.trim().isNotEmpty == true ? user.photoURL!.trim() : null,
    );
  }

  void _applyAuthUser(fa.User? user) {
    final next = _stateForUser(user);
    state = state.copyWith(
      name: next.name,
      email: next.email,
      photoUrl: next.photoUrl,
    );
  }

  void setGender(String gender) {
    state = state.copyWith(gender: gender);
  }

  void setAge(int age) {
    state = state.copyWith(age: age);
  }

  void setWeight(int weight) {
    state = state.copyWith(weight: weight);
  }

  void setHeight(int height) {
    state = state.copyWith(height: height);
  }

  void setFitnessGoal(String fitnessGoal) {
    state = state.copyWith(fitnessGoal: fitnessGoal);
  }

  void setActivityLevel(String activityLevel) {
    state = state.copyWith(activityLevel: activityLevel);
  }

  void setFitnessLevel(String fitnessLevel) {
    state = state.copyWith(fitnessLevel: fitnessLevel);
  }

  void updateName(String name) {
    state = state.copyWith(name: name);
  }

  void updateEmail(String email) {
    state = state.copyWith(email: email);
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
    state = state.copyWith(
      name: fullName,
      gender: selectedGender,
      age: selectedAge,
      weight: selectedWeight,
      height: selectedHeight,
      fitnessGoal: selectedGoal,
      activityLevel: selectedActivity,
      fitnessLevel: selectedFitness,
    );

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
      SnackbarService.show(
        'Login required',
        'Please login first to update photo.',
      );
      return false;
    }

    final client = _getSupabaseClient();
    if (client == null) {
      SnackbarService.show(
        'Storage unavailable',
        'Supabase is not initialized for image uploads.',
      );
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

    state = state.copyWith(isUploadingPhoto: true);
    try {
      final bytes = await picked.readAsBytes();
      final ext = picked.path.split('.').last.toLowerCase();
      final safeExt = ext.isEmpty ? 'jpg' : ext;
      final path =
          'profiles/${current.uid}_${DateTime.now().millisecondsSinceEpoch}.$safeExt';

      await client.storage
          .from('images')
          .uploadBinary(
            path,
            bytes,
            fileOptions: FileOptions(
              upsert: true,
              contentType: _contentTypeFor(safeExt),
            ),
          );

      final publicUrl = client.storage.from('images').getPublicUrl(path);
      await current.updatePhotoURL(publicUrl);
      state = state.copyWith(photoUrl: publicUrl);
      SnackbarService.show('Updated', 'Profile image updated successfully.');
      return true;
    } catch (_) {
      SnackbarService.show('Upload failed', 'Could not upload profile image.');
      return false;
    } finally {
      state = state.copyWith(isUploadingPhoto: false);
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

  SupabaseClient? _getSupabaseClient() {
    if (_supabase != null) return _supabase;
    try {
      _supabase = Supabase.instance.client;
      return _supabase;
    } catch (_) {
      return null;
    }
  }
}
