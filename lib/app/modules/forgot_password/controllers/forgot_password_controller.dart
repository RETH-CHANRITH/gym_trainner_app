import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../routes/app_pages.dart';
import '../../../routes/app_router.dart';
import '../../../services/snackbar_service.dart';

class ForgotPasswordState {
  const ForgotPasswordState({
    this.currentStep = 0,
    this.contactMethod,
    this.isLoading = false,
    this.isOtpSent = false,
    this.showPassword = false,
    this.showConfirmPassword = false,
    this.otpResendCountdown = 0,
  });

  final int currentStep;
  final String? contactMethod;
  final bool isLoading;
  final bool isOtpSent;
  final bool showPassword;
  final bool showConfirmPassword;
  final int otpResendCountdown;

  ForgotPasswordState copyWith({
    int? currentStep,
    String? contactMethod,
    bool? isLoading,
    bool? isOtpSent,
    bool? showPassword,
    bool? showConfirmPassword,
    int? otpResendCountdown,
  }) {
    return ForgotPasswordState(
      currentStep: currentStep ?? this.currentStep,
      contactMethod: contactMethod ?? this.contactMethod,
      isLoading: isLoading ?? this.isLoading,
      isOtpSent: isOtpSent ?? this.isOtpSent,
      showPassword: showPassword ?? this.showPassword,
      showConfirmPassword: showConfirmPassword ?? this.showConfirmPassword,
      otpResendCountdown: otpResendCountdown ?? this.otpResendCountdown,
    );
  }
}

final forgotPasswordControllerProvider =
    AutoDisposeNotifierProvider<ForgotPasswordController, ForgotPasswordState>(
      ForgotPasswordController.new,
    );

class ForgotPasswordController
    extends AutoDisposeNotifier<ForgotPasswordState> {
  late final TextEditingController emailController;
  late final TextEditingController phoneController;
  late final TextEditingController otpController;
  late final TextEditingController newPasswordController;
  late final TextEditingController confirmPasswordController;

  final _auth = FirebaseAuth.instance;
  String? _verificationId;
  int? _tokenResend;
  Timer? _otpTimer;

  @override
  ForgotPasswordState build() {
    emailController = TextEditingController();
    phoneController = TextEditingController();
    otpController = TextEditingController();
    newPasswordController = TextEditingController();
    confirmPasswordController = TextEditingController();

    ref.onDispose(() {
      _otpTimer?.cancel();
      emailController.dispose();
      phoneController.dispose();
      otpController.dispose();
      newPasswordController.dispose();
      confirmPasswordController.dispose();
    });

    return const ForgotPasswordState();
  }

  // ─── Step 1: User chooses email or phone ───────────────────────────────────
  void selectContactMethod(String method) {
    state = state.copyWith(contactMethod: method, currentStep: 1);
  }

  void setShowPassword(bool value) {
    state = state.copyWith(showPassword: value);
  }

  void setShowConfirmPassword(bool value) {
    state = state.copyWith(showConfirmPassword: value);
  }

  // ─── Step 2: Send OTP ───────────────────────────────────────────────────────
  Future<void> sendOtp() async {
    if (state.contactMethod == 'email') {
      await _sendEmailOtp();
    } else {
      await _sendPhoneOtp();
    }
  }

  Future<void> _sendEmailOtp() async {
    if (emailController.text.isEmpty) {
      SnackbarService.show('Error', 'Please enter your email address');
      return;
    }

    state = state.copyWith(isLoading: true);
    try {
      // Check if user exists with this email
      final signinMethods = await _auth.fetchSignInMethodsForEmail(
        emailController.text,
      );

      if (signinMethods.isEmpty) {
        SnackbarService.show('Error', 'No account found with this email');
        state = state.copyWith(isLoading: false);
        return;
      }

      // Send password reset email
      await _auth.sendPasswordResetEmail(email: emailController.text);

      state = state.copyWith(isOtpSent: true, currentStep: 2);
      _startOtpResendCountdown();

      SnackbarService.show(
        'Email Sent',
        'Password reset link sent to ${emailController.text}',
      );
    } on FirebaseAuthException catch (e) {
      SnackbarService.show(
        'Error',
        e.message ?? 'Failed to send reset email',
      );
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> _sendPhoneOtp() async {
    if (phoneController.text.isEmpty) {
      SnackbarService.show('Error', 'Please enter your phone number');
      return;
    }

    // Ensure phone number has country code
    String phoneNumber = phoneController.text;
    if (!phoneNumber.startsWith('+')) {
      phoneNumber = '+${phoneNumber}';
    }

    state = state.copyWith(isLoading: true);
    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          // Auto-retrieve SMS code
          await _auth.signInWithCredential(credential);
          state = state.copyWith(isOtpSent: true, currentStep: 3);
        },
        verificationFailed: (FirebaseAuthException e) {
          SnackbarService.show(
            'Error',
            e.message ?? 'Phone verification failed',
          );
          state = state.copyWith(isLoading: false);
        },
        codeSent: (String verificationId, int? resendToken) {
          _verificationId = verificationId;
          _tokenResend = resendToken;
          state = state.copyWith(isOtpSent: true, currentStep: 2);
          _startOtpResendCountdown();
          SnackbarService.show('Code Sent', 'OTP sent to $phoneNumber');
          state = state.copyWith(isLoading: false);
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
        },
        timeout: const Duration(minutes: 2),
      );
    } catch (e) {
      SnackbarService.show('Error', 'Failed to send OTP');
      state = state.copyWith(isLoading: false);
    }
  }

  // ─── Step 3: Verify OTP and proceed to password reset ───────────────────────
  Future<void> verifyOtp() async {
    if (otpController.text.isEmpty) {
      SnackbarService.show('Error', 'Please enter the OTP');
      return;
    }

    if (state.contactMethod == 'email') {
      // For email, OTP verification is handled via the reset link
      // so we just move to password reset step
      state = state.copyWith(currentStep: 3);
      return;
    }

    if (_verificationId == null) {
      SnackbarService.show('Error', 'Verification ID not found');
      return;
    }

    state = state.copyWith(isLoading: true);
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: otpController.text,
      );

      await _auth.signInWithCredential(credential);
      state = state.copyWith(currentStep: 3);
      SnackbarService.show('Success', 'OTP verified successfully');
    } on FirebaseAuthException catch (e) {
      SnackbarService.show('Error', e.message ?? 'Invalid OTP');
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  // ─── Step 4: Reset Password ────────────────────────────────────────────────
  Future<void> resetPassword() async {
    if (newPasswordController.text.isEmpty) {
      SnackbarService.show('Error', 'Please enter new password');
      return;
    }

    if (newPasswordController.text != confirmPasswordController.text) {
      SnackbarService.show('Error', 'Passwords do not match');
      return;
    }

    if (newPasswordController.text.length < 6) {
      SnackbarService.show('Error', 'Password must be at least 6 characters');
      return;
    }

    state = state.copyWith(isLoading: true);
    try {
      final user = _auth.currentUser;
      if (user != null) {
        await user.updatePassword(newPasswordController.text);
        // Sign out to allow login with new password
        await _auth.signOut();

        SnackbarService.show(
          'Success',
          'Password reset successfully. Please login with your new password.',
        );

        await Future.delayed(const Duration(seconds: 1));
        AppRouter.go(Routes.LOGIN);
      }
    } on FirebaseAuthException catch (e) {
      SnackbarService.show('Error', e.message ?? 'Failed to reset password');
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  // ─── Resend OTP ────────────────────────────────────────────────────────────
  Future<void> resendOtp() async {
    if (state.otpResendCountdown > 0) return;

    if (state.contactMethod == 'email') {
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
    _otpTimer?.cancel();
    state = state.copyWith(otpResendCountdown: 60);
    _otpTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final next = state.otpResendCountdown - 1;
      if (next <= 0) {
        timer.cancel();
        state = state.copyWith(otpResendCountdown: 0);
      } else {
        state = state.copyWith(otpResendCountdown: next);
      }
    });
  }

  // ─── Go back to previous step ──────────────────────────────────────────────
  void goBack() {
    if (state.currentStep > 0) {
      state = state.copyWith(
        currentStep: state.currentStep - 1,
        isOtpSent: false,
        otpResendCountdown: 0,
      );
    } else {
      AppRouter.pop();
    }
  }
}
