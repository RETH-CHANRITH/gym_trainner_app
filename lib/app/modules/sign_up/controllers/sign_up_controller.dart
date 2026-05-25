import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
// GetX removed for DI; inject services via constructors
import 'package:gym_trainer/app/utils/app_scaffold_messenger.dart';
// flutter_riverpod not used in this controller

import '../../../routes/app_pages.dart';
import '../../../services/user_role_service.dart';

class SignUpController extends ChangeNotifier {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  bool isLoading = false;

  final _auth = FirebaseAuth.instance;

  final UserRoleService _roleService;

  SignUpController(this._roleService);

  Future<void> signUp() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();

    if (name.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      showAppSnackBar(
        'Error',
        'Please fill in all fields',
        backgroundColor: const Color(0xFFFF5C5C),
        textColor: Colors.white,
      );
      return;
    }
    if (password != confirmPassword) {
      showAppSnackBar(
        'Error',
        'Passwords do not match',
        backgroundColor: const Color(0xFFFF5C5C),
        textColor: Colors.white,
      );
      return;
    }
    if (password.length < 6) {
      showAppSnackBar(
        'Error',
        'Password must be at least 6 characters',
        backgroundColor: const Color(0xFFFF5C5C),
        textColor: Colors.white,
      );
      return;
    }

    isLoading = true;
    notifyListeners();
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await credential.user?.updateDisplayName(name);
      if (credential.user != null) {
        await _roleService.ensureAndGetRole(credential.user!);
      }
      await _auth.signOut();
      showAppSnackBar(
        'Account Created!',
        'Please sign in to continue',
        backgroundColor: const Color(0xFFCBFF47),
        textColor: const Color(0xFF0A0A0F),
      );
      navigateToNamedAndRemoveAll(Routes.LOGIN, arguments: {'email': email});
    } on FirebaseAuthException catch (e) {
      String message = 'Registration failed. Please try again.';
      if (e.code == 'email-already-in-use')
        message = 'An account already exists with this email.';
      if (e.code == 'invalid-email') message = 'Invalid email address.';
      if (e.code == 'weak-password') message = 'Password is too weak.';
      showAppSnackBar(
        'Error',
        message,
        backgroundColor: const Color(0xFFFF5C5C),
        textColor: Colors.white,
      );
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }
}
