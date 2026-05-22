import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../services/user_profile_service.dart';
import '../../../services/user_support_service.dart';
import '../../../services/snackbar_service.dart';
import '../../../providers/app_providers.dart';

class SettingsState {
  const SettingsState({
    this.notificationsEnabled = true,
    this.emailUpdatesEnabled = false,
    this.biometricsEnabled = false,
    this.isSavingProfile = false,
    this.isSavingEmail = false,
    this.isSavingPassword = false,
    this.isSubmittingSupport = false,
    this.isSubmittingDeletion = false,
  });

  final bool notificationsEnabled;
  final bool emailUpdatesEnabled;
  final bool biometricsEnabled;
  final bool isSavingProfile;
  final bool isSavingEmail;
  final bool isSavingPassword;
  final bool isSubmittingSupport;
  final bool isSubmittingDeletion;

  SettingsState copyWith({
    bool? notificationsEnabled,
    bool? emailUpdatesEnabled,
    bool? biometricsEnabled,
    bool? isSavingProfile,
    bool? isSavingEmail,
    bool? isSavingPassword,
    bool? isSubmittingSupport,
    bool? isSubmittingDeletion,
  }) {
    return SettingsState(
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      emailUpdatesEnabled: emailUpdatesEnabled ?? this.emailUpdatesEnabled,
      biometricsEnabled: biometricsEnabled ?? this.biometricsEnabled,
      isSavingProfile: isSavingProfile ?? this.isSavingProfile,
      isSavingEmail: isSavingEmail ?? this.isSavingEmail,
      isSavingPassword: isSavingPassword ?? this.isSavingPassword,
      isSubmittingSupport: isSubmittingSupport ?? this.isSubmittingSupport,
      isSubmittingDeletion: isSubmittingDeletion ?? this.isSubmittingDeletion,
    );
  }
}

final settingsControllerProvider = AutoDisposeNotifierProvider<SettingsController, SettingsState>(
  SettingsController.new,
);

class SettingsController extends AutoDisposeNotifier<SettingsState> {
  late final UserProfileController _profileController;
  late final UserSupportService _support;

  @override
  SettingsState build() {
    _profileController = ref.read(userProfileControllerProvider.notifier);
    _support = ref.read(userSupportServiceProvider);
    _loadPreferences();
    return const SettingsState();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    state = state.copyWith(
      notificationsEnabled: prefs.getBool('settings.notifications') ?? true,
      emailUpdatesEnabled: prefs.getBool('settings.email_updates') ?? false,
      biometricsEnabled: prefs.getBool('settings.biometrics') ?? false,
    );
  }

  Future<void> _savePreference(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  Future<void> toggleNotifications(bool val) async {
    state = state.copyWith(notificationsEnabled: val);
    await _savePreference('settings.notifications', val);
    SnackbarService.show('Preferences', 'Push notifications ${val ? 'enabled' : 'disabled'}.', duration: const Duration(seconds: 1));
  }

  Future<void> toggleEmailUpdates(bool val) async {
    state = state.copyWith(emailUpdatesEnabled: val);
    await _savePreference('settings.email_updates', val);
    SnackbarService.show('Preferences', 'Email updates ${val ? 'enabled' : 'disabled'}.', duration: const Duration(seconds: 1));
  }

  Future<void> toggleBiometrics(bool val) async {
    state = state.copyWith(biometricsEnabled: val);
    await _savePreference('settings.biometrics', val);
    SnackbarService.show('Preferences', 'Biometric login ${val ? 'enabled' : 'disabled'}.', duration: const Duration(seconds: 1));
  }

  void openAppVersion() {
    SnackbarService.show('App Version', 'Gym Trainer v1.0.0', duration: const Duration(seconds: 2));
  }

  Future<bool> saveAccountIdentity({
    required String fullName,
    required String email,
    required String currentPassword,
  }) async {
    final current = FirebaseAuth.instance.currentUser;
    if (current == null) {
      SnackbarService.show('Not logged in', 'Please log in and try again.');
      return false;
    }

    final trimmedName = fullName.trim();
    final trimmedEmail = email.trim();

    if (trimmedName.isEmpty || !RegExp(r"^[^@\s]+@[^@\s]+\.[^@\s]+$").hasMatch(trimmedEmail)) {
      SnackbarService.show('Invalid input', 'Please enter valid name and email.');
      return false;
    }

    state = state.copyWith(isSavingProfile: true, isSavingEmail: true);
    try {
      final currentName = current.displayName?.trim() ?? '';
      final currentEmail = current.email?.trim() ?? '';

      if (trimmedName != currentName) {
        await current.updateDisplayName(trimmedName);
        _profileController.state = _profileController.state.copyWith(name: trimmedName);
      }

      if (trimmedEmail != currentEmail) {
        final providers = current.providerData.map((p) => p.providerId).toSet();
        final hasPasswordProvider = providers.contains('password');
        if (!hasPasswordProvider) {
          SnackbarService.show('Google account', 'Gmail for Google Sign-In accounts must be changed in your Google account settings.');
          return false;
        }

        if (currentPassword.trim().isEmpty) {
          SnackbarService.show('Password required', 'Enter your current password to change Gmail instantly.');
          return false;
        }

        final credential = EmailAuthProvider.credential(
          email: currentEmail,
          password: currentPassword,
        );
        await current.reauthenticateWithCredential(credential);
        await current.updateEmail(trimmedEmail);
        _profileController.state = _profileController.state.copyWith(email: trimmedEmail);
        SnackbarService.show('Saved', 'Gmail changed successfully.');
      } else {
        SnackbarService.show('Saved', 'Profile updated successfully.');
      }
      return true;
    } on FirebaseAuthException catch (e) {
      String message = e.message ?? 'Failed to update profile.';
      if (e.code == 'requires-recent-login') {
        message = 'Please login again before changing your email.';
      } else if (e.code == 'email-already-in-use') {
        message = 'That email is already in use.';
      } else if (e.code == 'invalid-email') {
        message = 'Please enter a valid email address.';
      }
      SnackbarService.show('Update failed', message);
      return false;
    } finally {
      state = state.copyWith(isSavingProfile: false, isSavingEmail: false);
    }
  }

  Future<void> changeProfileImage() async {
    await _profileController.pickAndUploadProfilePhoto();
  }

  Future<bool> updatePasswordRealtime({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email?.trim() ?? '';

    if (user == null) {
      SnackbarService.show('Not logged in', 'Please login and try again.');
      return false;
    }

    final providers = user.providerData.map((p) => p.providerId).toSet();
    final hasPasswordProvider = providers.contains('password');
    final isGoogleOnly = providers.contains('google.com') && !hasPasswordProvider;

    if (isGoogleOnly) {
      SnackbarService.show('Google account', 'This account uses Google Sign-In. Change your password from Google account settings.');
      return false;
    }

    if (email.isEmpty) {
      SnackbarService.show('No email', 'No email is linked to this account.');
      return false;
    }

    if (currentPassword.trim().isEmpty || newPassword.trim().isEmpty || confirmPassword.trim().isEmpty) {
      SnackbarService.show('Invalid input', 'Please fill all password fields.');
      return false;
    }

    if (newPassword.trim().length < 6) {
      SnackbarService.show('Weak password', 'New password must be at least 6 characters.');
      return false;
    }

    if (newPassword.trim() != confirmPassword.trim()) {
      SnackbarService.show('Mismatch', 'New password and confirm password do not match.');
      return false;
    }

    state = state.copyWith(isSavingPassword: true);
    try {
      final credential = EmailAuthProvider.credential(
        email: email,
        password: currentPassword.trim(),
      );
      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword.trim());
      SnackbarService.show('Success', 'Password changed successfully.');
      return true;
    } on FirebaseAuthException catch (e) {
      String message = e.message ?? 'Could not change password.';
      if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        message = 'Current password is incorrect.';
      } else if (e.code == 'weak-password') {
        message = 'New password is too weak.';
      } else if (e.code == 'requires-recent-login') {
        message = 'Please login again and then change password.';
      }
      SnackbarService.show('Failed', message);
      return false;
    } finally {
      state = state.copyWith(isSavingPassword: false);
    }
  }

  Future<void> changePassword() async {
    SnackbarService.show('Open Change Password', 'Use the Change Password form to update instantly.');
  }

  void openPaymentMethods() {
    // navigation still uses app routes; keep Get routing for now.
    // it can be migrated to go_router later.
    // ignore: avoid_dynamic_calls
    try {
      // preserve existing string route
      // AppRouter.go(Routes.WALLET);
    } catch (_) {}
  }

  Future<void> openPrivacyPolicy() async {
    await _launchUrl('https://www.termsfeed.com/live/17f6a095-6f8b-45b6-bdcf-9f9f6146cfa2');
  }

  Future<void> openTermsOfService() async {
    await _launchUrl('https://www.termsfeed.com/live/e188f17e-179f-478f-ae79-331dd882f84f');
  }

  Future<void> _launchUrl(String rawUrl) async {
    final uri = Uri.parse(rawUrl);
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok) {
      SnackbarService.show('Error', 'Could not open link.');
    }
  }

  Future<void> logout() async {
    // UI-level confirmation is handled in the view; controller only signs out here.
    await FirebaseAuth.instance.signOut();
    // navigation after logout is handled by view or router.
  }

  Future<void> openSupportCenter() async {
    // openSupportCenter's dialog is handled in the view; controller provides the action.
    state = state.copyWith(isSubmittingSupport: true);
    state = state.copyWith(isSubmittingSupport: false);
  }

  Future<void> deleteAccount(String reason) async {
    state = state.copyWith(isSubmittingDeletion: true);
    try {
      final ok = await _support.requestAccountDeletion(reason: reason);
      if (ok) {
        SnackbarService.show('Request submitted', 'Your account deletion request has been recorded.');
      }
    } finally {
      state = state.copyWith(isSubmittingDeletion: false);
    }
  }
}
