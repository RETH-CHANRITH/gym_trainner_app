import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
// GetX removed for DI; use constructor injection
import 'package:gym_trainer/app/utils/app_scaffold_messenger.dart';
import '../../../routes/app_pages.dart';
import '../../../services/user_role_service.dart';

class OnboardingController extends ChangeNotifier {
  final pageController = PageController();
  int currentPage = 0;
  final totalPages = 3;

  final UserRoleService _roleService;

  OnboardingController(this._roleService);

  void onPageChanged(int index) {
    currentPage = index;
    notifyListeners();
  }

  void nextPage() {
    if (currentPage < totalPages - 1) {
      pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      _finish();
    }
  }

  void skip() => _finish();

  Future<void> _finish() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        final role = await _roleService.ensureAndGetRole(user);
        switch (role) {
          case 'trainer':
            navigateToNamedAndRemoveAll(Routes.TRAINER_DASHBOARD);
            break;
          case 'admin':
            navigateToNamedAndRemoveAll(Routes.ADMIN_DASHBOARD);
            break;
          default:
            navigateToNamedAndRemoveAll(Routes.HOME);
        }
      } catch (_) {
        navigateToNamedAndRemoveAll(Routes.HOME);
      }
    } else {
      navigateToNamedAndRemoveAll(Routes.LOGIN);
    }
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }
}
