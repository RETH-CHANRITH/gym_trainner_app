import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers/app_providers.dart';
import '../../../routes/app_pages.dart';
import '../../../routes/app_router.dart';
import '../../../services/snackbar_service.dart';

class SignUpState {
  const SignUpState({this.isLoading = false});

  final bool isLoading;

  SignUpState copyWith({bool? isLoading}) {
    return SignUpState(isLoading: isLoading ?? this.isLoading);
  }
}

final signUpControllerProvider =
    AutoDisposeNotifierProvider<SignUpController, SignUpState>(
      SignUpController.new,
    );

class SignUpController extends AutoDisposeNotifier<SignUpState> {
  late final TextEditingController nameController;
  late final TextEditingController emailController;
  late final TextEditingController passwordController;
  late final TextEditingController confirmPasswordController;

  final _auth = FirebaseAuth.instance;

  @override
  SignUpState build() {
    nameController = TextEditingController();
    emailController = TextEditingController();
    passwordController = TextEditingController();
    confirmPasswordController = TextEditingController();
    ref.onDispose(() {
      nameController.dispose();
      emailController.dispose();
      passwordController.dispose();
      confirmPasswordController.dispose();
    });
    return const SignUpState();
  }

  Future<void> signUp() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();

    if (name.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      SnackbarService.show(
        'Error',
        'Please fill in all fields',
        backgroundColor: const Color(0xFFFF5C5C),
        textColor: Colors.white,
      );
      return;
    }
    if (password != confirmPassword) {
      SnackbarService.show(
        'Error',
        'Passwords do not match',
        backgroundColor: const Color(0xFFFF5C5C),
        textColor: Colors.white,
      );
      return;
    }
    if (password.length < 6) {
      SnackbarService.show(
        'Error',
        'Password must be at least 6 characters',
        backgroundColor: const Color(0xFFFF5C5C),
        textColor: Colors.white,
      );
      return;
    }

    state = state.copyWith(isLoading: true);
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await credential.user?.updateDisplayName(name);
      if (credential.user != null) {
        await ref
            .read(userRoleServiceProvider)
            .ensureAndGetRole(credential.user!);
      }
      await _auth.signOut();
      SnackbarService.show(
        'Account Created!',
        'Please sign in to continue',
        backgroundColor: const Color(0xFFCBFF47),
        textColor: const Color(0xFF0A0A0F),
      );
      AppRouter.go(Routes.LOGIN, extra: {'email': email});
    } on FirebaseAuthException catch (e) {
      String message = 'Registration failed. Please try again.';
      if (e.code == 'email-already-in-use')
        message = 'An account already exists with this email.';
      if (e.code == 'invalid-email') message = 'Invalid email address.';
      if (e.code == 'weak-password') message = 'Password is too weak.';
      SnackbarService.show(
        'Error',
        message,
        backgroundColor: const Color(0xFFFF5C5C),
        textColor: Colors.white,
      );
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }
  // Disposal handled by ref.onDispose.
}
