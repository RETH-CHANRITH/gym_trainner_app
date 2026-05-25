import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
// GetX removed for DI; use constructor injection
import 'package:gym_trainer/app/utils/app_scaffold_messenger.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../routes/app_pages.dart';
import '../../../services/user_profile_service.dart';
import '../../../services/user_support_service.dart';

class SettingsController extends ChangeNotifier {
  bool notificationsEnabled = true;
  bool emailUpdatesEnabled = false;
  bool biometricsEnabled = false;
  bool isSavingProfile = false;
  bool isSavingEmail = false;
  bool isSavingPassword = false;
  bool isSubmittingSupport = false;
  bool isSubmittingDeletion = false;

  final UserProfileService profile;
  final UserSupportService support;

  SettingsController(this.profile, this.support) {
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    notificationsEnabled = prefs.getBool('settings.notifications') ?? true;
    emailUpdatesEnabled = prefs.getBool('settings.email_updates') ?? false;
    biometricsEnabled = prefs.getBool('settings.biometrics') ?? false;
    notifyListeners();
  }

  Future<void> _savePreference(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  Future<void> toggleNotifications(bool val) async {
    notificationsEnabled = val;
    await _savePreference('settings.notifications', val);
    showAppSnackBar(
      'Preferences',
      'Push notifications ${val ? 'enabled' : 'disabled'}.',
      duration: const Duration(seconds: 1),
    );
    notifyListeners();
  }

  Future<void> toggleEmailUpdates(bool val) async {
    emailUpdatesEnabled = val;
    await _savePreference('settings.email_updates', val);
    showAppSnackBar(
      'Preferences',
      'Email updates ${val ? 'enabled' : 'disabled'}.',
      duration: const Duration(seconds: 1),
    );
    notifyListeners();
  }

  Future<void> toggleBiometrics(bool val) async {
    biometricsEnabled = val;
    await _savePreference('settings.biometrics', val);
    showAppSnackBar(
      'Preferences',
      'Biometric login ${val ? 'enabled' : 'disabled'}.',
      duration: const Duration(seconds: 1),
    );
    notifyListeners();
  }

  void openAppVersion() {
    showAppSnackBar('App Version', 'Gym Trainer v1.0.0', duration: const Duration(seconds: 2));
  }

  Future<bool> saveAccountIdentity({
    required String fullName,
    required String email,
    required String currentPassword,
  }) async {
    final current = FirebaseAuth.instance.currentUser;
    if (current == null) {
      showAppSnackBar('Not logged in', 'Please log in and try again.');
      return false;
    }

    final trimmedName = fullName.trim();
    final trimmedEmail = email.trim();

    final emailValid = RegExp(r"^[\w\.-]+@([\w-]+\.)+[\w-]{2,4}").hasMatch(trimmedEmail);
    if (trimmedName.isEmpty || !emailValid) {
      showAppSnackBar('Invalid input', 'Please enter valid name and email.');
      return false;
    }

    isSavingProfile = true;
    isSavingEmail = true;
    try {
      final currentName = current.displayName?.trim() ?? '';
      final currentEmail = current.email?.trim() ?? '';

      if (trimmedName != currentName) {
        await current.updateDisplayName(trimmedName);
        profile.name.value = trimmedName;
      }

      if (trimmedEmail != currentEmail) {
        final providers = current.providerData.map((p) => p.providerId).toSet();
        final hasPasswordProvider = providers.contains('password');
        if (!hasPasswordProvider) {
          showAppSnackBar('Google account', 'Gmail for Google Sign-In accounts must be changed in your Google account settings.', top: true);
          return false;
        }

        if (currentPassword.trim().isEmpty) {
          showAppSnackBar('Password required', 'Enter your current password to change Gmail instantly.', top: true);
          return false;
        }

        final credential = EmailAuthProvider.credential(
          email: currentEmail,
          password: currentPassword,
        );
        await current.reauthenticateWithCredential(credential);
        await current.updateEmail(trimmedEmail);
        profile.email.value = trimmedEmail;
        showAppSnackBar('Saved', 'Gmail changed successfully.');
      } else {
        showAppSnackBar('Saved', 'Profile updated successfully.');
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
      showAppSnackBar('Update failed', message, top: true);
      return false;
    } finally {
      isSavingProfile = false;
      isSavingEmail = false;
      notifyListeners();
    }
  }

  Future<void> changeProfileImage() async {
    await profile.pickAndUploadProfilePhoto();
  }

  Future<bool> updatePasswordRealtime({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email?.trim() ?? '';

    if (user == null) {
      showAppSnackBar('Not logged in', 'Please login and try again.');
      return false;
    }

    final providers = user.providerData.map((p) => p.providerId).toSet();
    final hasPasswordProvider = providers.contains('password');
    final isGoogleOnly =
        providers.contains('google.com') && !hasPasswordProvider;

    if (isGoogleOnly) {
      showAppSnackBar(
        'Google account',
        'This account uses Google Sign-In. Change your password from Google account settings.',
        top: true,
        duration: const Duration(seconds: 4),
      );
      return false;
    }

    if (email.isEmpty) {
      showAppSnackBar('No email', 'No email is linked to this account.');
      return false;
    }

    if (currentPassword.trim().isEmpty ||
        newPassword.trim().isEmpty ||
        confirmPassword.trim().isEmpty) {
      showAppSnackBar('Invalid input', 'Please fill all password fields.');
      return false;
    }

    if (newPassword.trim().length < 6) {
      showAppSnackBar('Weak password', 'New password must be at least 6 characters.');
      return false;
    }

    if (newPassword.trim() != confirmPassword.trim()) {
      showAppSnackBar('Mismatch', 'New password and confirm password do not match.');
      return false;
    }

    isSavingPassword = true;
    try {
      final credential = EmailAuthProvider.credential(
        email: email,
        password: currentPassword.trim(),
      );
      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword.trim());
      showAppSnackBar('Success', 'Password changed successfully.');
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
      showAppSnackBar('Failed', message, top: true);
      return false;
    } finally {
      isSavingPassword = false;
      notifyListeners();
    }
  }

  Future<void> changePassword() async {
    // UI handled in Settings view bottom sheet; keep this for backward compatibility.
    showAppSnackBar('Open Change Password', 'Use the Change Password form to update instantly.', duration: const Duration(seconds: 2));
  }

  void openPaymentMethods() {
    navigateToNamed(Routes.WALLET);
  }

  Future<void> openPrivacyPolicy() async {
    await _launchUrl(
      'https://www.termsfeed.com/live/17f6a095-6f8b-45b6-bdcf-9f9f6146cfa2',
    );
  }

  Future<void> openTermsOfService() async {
    await _launchUrl(
      'https://www.termsfeed.com/live/e188f17e-179f-478f-ae79-331dd882f84f',
    );
  }

  Future<void> _launchUrl(String rawUrl) async {
    final uri = Uri.parse(rawUrl);
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok) {
      showAppSnackBar('Error', 'Could not open link.');
    }
  }

  Future<void> logout() async {
    final confirmed = await showDialog<bool>(
      context: appNavigatorKey.currentContext!,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A0330),
        title: const Text('Log Out', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Are you sure you want to log out?',
          style: TextStyle(color: Color(0xFF8484A0)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Color(0xFF8484A0)),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Log Out',
              style: TextStyle(color: Color(0xFFFF4F4F)),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
      await FirebaseAuth.instance.signOut();
    navigateToNamedAndRemoveAll('/login');
  }

  Future<void> openSupportCenter() async {
    final subjectCtrl = TextEditingController();
    final messageCtrl = TextEditingController();

    final submitted = await showDialog<bool>(
      context: appNavigatorKey.currentContext!,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A0330),
        title: const Text(
          'Contact Support',
          style: TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: subjectCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'Subject',
                hintStyle: TextStyle(color: Color(0xFF8484A0)),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: messageCtrl,
              maxLines: 4,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'Describe your issue',
                hintStyle: TextStyle(color: Color(0xFF8484A0)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Color(0xFF8484A0)),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Submit',
              style: TextStyle(color: Color(0xFFCBFF47)),
            ),
          ),
        ],
      ),
    );

    if (submitted != true) return;

    isSubmittingSupport = true;
    try {
      final ok = await support.createSupportTicket(
        subject: subjectCtrl.text,
        message: messageCtrl.text,
        category: 'in_app_support',
      );
      if (ok) {
        showAppSnackBar('Ticket submitted', 'Our support team will respond as soon as possible.');
      }
    } finally {
      isSubmittingSupport = false;
      notifyListeners();
    }
  }

  Future<void> deleteAccount() async {
    final reasonCtrl = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: appNavigatorKey.currentContext!,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A0330),
        title: const Text(
          'Delete Account',
          style: TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Your request will be reviewed by support before permanent deletion.',
              style: TextStyle(color: Color(0xFF8484A0)),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: reasonCtrl,
              maxLines: 3,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'Reason for deletion',
                hintStyle: TextStyle(color: Color(0xFF8484A0)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Color(0xFF8484A0)),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Submit Request',
              style: TextStyle(color: Color(0xFFFF4F4F)),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    isSubmittingDeletion = true;
    try {
      final ok = await support.requestAccountDeletion(reason: reasonCtrl.text);
      if (!ok) return;

      showAppSnackBar('Request submitted', 'Your account deletion request has been recorded.');

      await FirebaseAuth.instance.signOut();
      navigateToNamedAndRemoveAll(Routes.LOGIN);
    } finally {
      isSubmittingDeletion = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    super.dispose();
  }
}
