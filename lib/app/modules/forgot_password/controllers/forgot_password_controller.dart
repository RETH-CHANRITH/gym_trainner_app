import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:gym_trainer/app/utils/app_scaffold_messenger.dart';
import '../../../routes/app_pages.dart';

class ForgotPasswordController extends ChangeNotifier {
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final otpController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  int currentStep = 0; // 0: Choose method, 1: Enter email/phone, 2: OTP, 3: Reset password
  String? contactMethod; // 'email' or 'phone'
  bool isLoading = false;
  bool isOtpSent = false;
  bool showPassword = false;
  bool showConfirmPassword = false;
  int otpResendCountdown = 0;

  final _auth = FirebaseAuth.instance;
  String? _verificationId;
  int? _tokenResend;

  @override
  void dispose() {
    emailController.dispose();
    phoneController.dispose();
    otpController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  // ─── Step 1: User chooses email or phone ───────────────────────────────────
  void selectContactMethod(String method) {
    contactMethod = method;
    currentStep = 1;
    notifyListeners();
  }

  // ─── Step 2: Send OTP ───────────────────────────────────────────────────────
  Future<void> sendOtp() async {
    if (contactMethod == 'email') {
      await _sendEmailOtp();
    } else {
      await _sendPhoneOtp();
    }
  }

  Future<void> _sendEmailOtp() async {
    if (emailController.text.isEmpty) {
      showAppSnackBar('Error', 'Please enter your email address');
      return;
    }

    isLoading = true;
    notifyListeners();
    try {
      // Check if user exists with this email
      final signinMethods = await _auth.fetchSignInMethodsForEmail(
        emailController.text,
      );

      if (signinMethods.isEmpty) {
        showAppSnackBar('Error', 'No account found with this email');
        isLoading = false;
        return;
      }

      // Send password reset email
      await _auth.sendPasswordResetEmail(email: emailController.text);

      isOtpSent = true;
      currentStep = 2;
      _startOtpResendCountdown();

      showAppSnackBar(
        'Email Sent',
        'Password reset link sent to ${emailController.text}',
        top: true,
      );
    } on FirebaseAuthException catch (e) {
      showAppSnackBar('Error', e.message ?? 'Failed to send reset email');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _sendPhoneOtp() async {
    if (phoneController.text.isEmpty) {
      showAppSnackBar('Error', 'Please enter your phone number');
      return;
    }

    // Ensure phone number has country code
    String phoneNumber = phoneController.text;
    if (!phoneNumber.startsWith('+')) {
      phoneNumber = '+${phoneNumber}';
    }

    isLoading = true;
    notifyListeners();
    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          // Auto-retrieve SMS code
          await _auth.signInWithCredential(credential);
          isOtpSent = true;
          currentStep = 3;
          notifyListeners();
        },
        verificationFailed: (FirebaseAuthException e) {
          showAppSnackBar('Error', e.message ?? 'Phone verification failed');
          isLoading = false;
        },
        codeSent: (String verificationId, int? resendToken) {
          _verificationId = verificationId;
          _tokenResend = resendToken;
          isOtpSent = true;
          currentStep = 2;
          _startOtpResendCountdown();
          showAppSnackBar('Code Sent', 'OTP sent to $phoneNumber', top: true);
          isLoading = false;
          notifyListeners();
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
        },
        timeout: const Duration(minutes: 2),
      );
    } catch (e) {
      showAppSnackBar('Error', 'Failed to send OTP');
      isLoading = false;
      notifyListeners();
    }
  }

  // ─── Step 3: Verify OTP and proceed to password reset ───────────────────────
  Future<void> verifyOtp() async {
    if (otpController.text.isEmpty) {
      showAppSnackBar('Error', 'Please enter the OTP');
      return;
    }

    if (contactMethod == 'email') {
      // For email, OTP verification is handled via the reset link
      // so we just move to password reset step
      currentStep = 3;
      return;
    }

    if (_verificationId == null) {
      showAppSnackBar('Error', 'Verification ID not found');
      return;
    }

    isLoading = true;
    notifyListeners();
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: otpController.text,
      );

      await _auth.signInWithCredential(credential);
      currentStep = 3;
      showAppSnackBar('Success', 'OTP verified successfully');
      notifyListeners();
    } on FirebaseAuthException catch (e) {
      showAppSnackBar('Error', e.message ?? 'Invalid OTP');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // ─── Step 4: Reset Password ────────────────────────────────────────────────
  Future<void> resetPassword() async {
    if (newPasswordController.text.isEmpty) {
      showAppSnackBar('Error', 'Please enter new password');
      return;
    }

    if (newPasswordController.text != confirmPasswordController.text) {
      showAppSnackBar('Error', 'Passwords do not match');
      return;
    }

    if (newPasswordController.text.length < 6) {
      showAppSnackBar('Error', 'Password must be at least 6 characters');
      return;
    }

    isLoading = true;
    notifyListeners();
    try {
      final user = _auth.currentUser;
      if (user != null) {
        await user.updatePassword(newPasswordController.text);
        // Sign out to allow login with new password
        await _auth.signOut();

        showAppSnackBar(
          'Success',
          'Password reset successfully. Please login with your new password.',
          top: true,
        );

        await Future.delayed(const Duration(seconds: 1));
        navigateToNamedAndRemoveAll(Routes.LOGIN);
      }
    } on FirebaseAuthException catch (e) {
      showAppSnackBar('Error', e.message ?? 'Failed to reset password');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // ─── Resend OTP ────────────────────────────────────────────────────────────
  Future<void> resendOtp() async {
    if (otpResendCountdown > 0) return;

    if (contactMethod == 'email') {
      await _sendEmailOtp();
    } else {
      // Resend phone OTP with token
      if (_tokenResend != null) {
        await _sendPhoneOtp();
      }
    }
  }

  // ─── Helper: Start resend countdown ────────────────────────────────────────
  void _startOtpResendCountdown() {
    otpResendCountdown = 60;
    notifyListeners();
    Future.delayed(const Duration(seconds: 1), () {
      if (otpResendCountdown > 0) {
        otpResendCountdown--;
        _startOtpResendCountdown();
      }
    });
  }

  // ─── Go back to previous step ──────────────────────────────────────────────
  void goBack() {
    if (currentStep > 0) {
      currentStep--;
      isOtpSent = false;
      otpResendCountdown = 0;
      notifyListeners();
    } else {
      navigateBack();
    }
  }

  void setShowPassword(bool v) {
    showPassword = v;
    notifyListeners();
  }

  void setShowConfirmPassword(bool v) {
    showConfirmPassword = v;
    notifyListeners();
  }
}
