import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers/app_providers.dart';
import '../../../routes/app_pages.dart';
import '../../../routes/app_router.dart';

class OnboardingState {
  const OnboardingState({this.currentPage = 0});

  final int currentPage;

  OnboardingState copyWith({int? currentPage}) {
    return OnboardingState(currentPage: currentPage ?? this.currentPage);
  }
}

final onboardingControllerProvider =
    AutoDisposeNotifierProvider<OnboardingController, OnboardingState>(
      OnboardingController.new,
    );

class OnboardingController extends AutoDisposeNotifier<OnboardingState> {
  static const int totalPages = 3;
  late final PageController pageController;

  @override
  OnboardingState build() {
    pageController = PageController();
    ref.onDispose(pageController.dispose);
    return const OnboardingState();
  }

  void onPageChanged(int index) {
    state = state.copyWith(currentPage: index);
  }

  void nextPage() {
    if (state.currentPage < totalPages - 1) {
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
        final role = await ref
            .read(userRoleServiceProvider)
            .ensureAndGetRole(user);
        switch (role) {
          case 'trainer':
            AppRouter.go(Routes.TRAINER_DASHBOARD);
            break;
          case 'admin':
            AppRouter.go(Routes.ADMIN_DASHBOARD);
            break;
          default:
            AppRouter.go(Routes.HOME);
        }
      } catch (_) {
        AppRouter.go(Routes.HOME);
      }
    } else {
      AppRouter.go(Routes.LOGIN);
    }
  }
}
