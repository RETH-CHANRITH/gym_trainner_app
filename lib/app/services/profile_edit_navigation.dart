import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../modules/home/controllers/home_controller.dart';
import '../routes/app_pages.dart';
import '../routes/app_router.dart';
import 'user_profile_service.dart';

/// True while the user is editing profile from the home shell (profile tab).
final profileEditFromHomeProvider = StateProvider<bool>((ref) => false);

const int homeProfileTabIndex = 3;

bool _hasExistingProfile(UserProfileState profile) {
  return (profile.name?.trim().isNotEmpty ?? false) &&
      (profile.gender?.trim().isNotEmpty ?? false) &&
      (profile.age ?? 0) > 0;
}

void startProfileEditFromHome(WidgetRef ref) {
  ref.read(profileEditFromHomeProvider.notifier).state = true;
  ref.read(homeControllerProvider.notifier).changeTab(homeProfileTabIndex);

  final path = AppRouter.router.routerDelegate.currentConfiguration.uri.path;
  if (path != Routes.HOME) {
    AppRouter.go(Routes.HOME);
  }

  final profile = ref.read(userProfileControllerProvider);
  if (_hasExistingProfile(profile)) {
    AppRouter.push(Routes.PROFILE_SUMMARY);
  } else {
    AppRouter.push(Routes.GET_STARTED);
  }
}

void finishProfileEditFlow(WidgetRef ref) {
  ref.read(profileEditFromHomeProvider.notifier).state = false;
  ref.read(homeControllerProvider.notifier).changeTab(homeProfileTabIndex);

  // Dismiss overlays; [HomeView] shell (with bottom nav) stays mounted below.
  while (AppRouter.router.canPop()) {
    AppRouter.pop();
  }

  final path = AppRouter.router.routerDelegate.currentConfiguration.uri.path;
  if (path != Routes.HOME) {
    AppRouter.go(Routes.HOME);
  }
}
