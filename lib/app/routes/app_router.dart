import 'package:flutter/material.dart';
// Removed GetX dependency from router; Bindings are invoked via dynamic shim during migration.
import 'package:go_router/go_router.dart';

import '../modules/splash/views/splash_view.dart';
import '../modules/onboarding/views/onboarding_view.dart';
import '../modules/favorite/bindings/favorite_binding.dart';
import '../modules/favorite/views/favorite_view.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/login/views/login_view.dart';
import '../modules/forgot_password/views/forgot_password_view.dart';
import '../modules/message_screen/bindings/message_screen_binding.dart';
import '../modules/message_screen/views/message_screen_view.dart';
import '../modules/profile/bindings/profile_binding.dart';
import '../modules/profile/views/profile_screen.dart';
import '../modules/sign_up/views/sign_up_view.dart';
import '../modules/trainer/bindings/trainer_details_binding.dart';
import '../modules/trainer/views/trainer_details_view.dart';
import '../modules/wallet/bindings/wallet_binding.dart';
import '../modules/wallet/views/wallet_screen.dart';
import '../modules/welcome/views/welcome_view.dart';
import '../modules/get_started/views/get_started_view.dart';
import '../modules/gender_selection/bindings/gender_selection_binding.dart';
import '../modules/gender_selection/views/gender_selection_view.dart';
import '../modules/age_input/bindings/age_input_binding.dart';
import '../modules/age_input/views/age_input_view.dart';
import '../modules/weight_input/bindings/weight_input_binding.dart';
import '../modules/weight_input/views/weight_input_view.dart';
import '../modules/height_input/bindings/height_input_binding.dart';
import '../modules/height_input/views/height_input_view.dart';
import '../modules/fitness_goal/bindings/fitness_goal_binding.dart';
import '../modules/fitness_goal/views/fitness_goal_view.dart';
import '../modules/activity_level/bindings/activity_level_binding.dart';
import '../modules/activity_level/views/activity_level_view.dart';
import '../modules/fitness_level/bindings/fitness_level_binding.dart';
import '../modules/fitness_level/views/fitness_level_view.dart';
import '../modules/notification_permission/bindings/notification_permission_binding.dart';
import '../modules/notification_permission/views/notification_permission_view.dart';
import '../modules/profile_summary/bindings/profile_summary_binding.dart';
import '../modules/profile_summary/views/profile_summary_view.dart';
import '../modules/book_session/bindings/book_session_binding.dart';
import '../modules/book_session/views/book_session_view.dart';
import '../modules/my_bookings/bindings/my_bookings_binding.dart';
import '../modules/my_bookings/views/my_bookings_view.dart';
import '../modules/home/views/all_sessions_view.dart';
import '../modules/search/bindings/search_binding.dart';
import '../modules/search/views/search_view.dart';
import '../modules/settings/bindings/settings_binding.dart';
import '../modules/settings/views/settings_view.dart';
import '../modules/notifications/bindings/notifications_binding.dart';
import '../modules/notifications/views/notifications_view.dart';
import '../modules/wallet/views/transaction_history_screen.dart';
import '../modules/trainer_dashboard/bindings/trainer_dashboard_binding.dart';
import '../modules/trainer_dashboard/views/trainer_dashboard_view.dart';
import '../modules/trainer_availability/bindings/trainer_availability_binding.dart';
import '../modules/trainer_availability/views/trainer_availability_view.dart';
import '../modules/admin_dashboard/bindings/admin_dashboard_binding.dart';
import '../modules/admin_dashboard/views/admin_dashboard_view.dart';
import '../modules/streak_details/bindings/streak_details_binding.dart';
import '../modules/streak_details/views/streak_details_view.dart';
import '../modules/goals_details/bindings/goals_details_binding.dart';
import '../modules/goals_details/views/goals_details_view.dart';

import 'app_pages.dart';

class AppRouter {
  AppRouter._();

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();
  static Object? currentExtra;

  static final GoRouter router = GoRouter(
    navigatorKey: navigatorKey,
    initialLocation: Routes.SPLASH,
    routes: [
      GoRoute(
        path: Routes.SPLASH,
        builder: (_, __) => const SplashView(),
      ),
      _route(Routes.ONBOARDING, const OnboardingView()),
      _route(Routes.HOME, const HomeView(), HomeBinding()),
      _route(Routes.FAVORITE, const FavouriteView(), FavoriteBinding()),
      _route(Routes.WALLET, WalletScreen(), WalletBinding()),
      _route(Routes.PROFILE, ProfileScreen(), ProfileBinding()),
      _route(Routes.FAVOURITE, const FavouriteView(), FavoriteBinding()),
      _route(
        Routes.MESSAGE_SCREEN,
        const MessagingScreen(),
        MessageScreenBinding(),
      ),
      _route(Routes.TRAINER_DETAILS, TrainerDetailsView(), TrainerDetailsBinding()),
      _route(Routes.LOGIN, const LoginView()),
      _route(
        Routes.FORGOT_PASSWORD,
        const ForgotPasswordView(),
      ),
      _route(Routes.SIGN_UP, const SignUpView()),
      _route(Routes.WELCOME, const WelcomeView()),
      _route(Routes.GET_STARTED, const GetStartedView()),
      _route(
        Routes.GENDER_SELECTION,
        const GenderSelectionView(),
        GenderSelectionBinding(),
      ),
      _route(Routes.AGE_INPUT, const AgeInputView(), AgeInputBinding()),
      _route(Routes.WEIGHT_INPUT, const WeightInputView(), WeightInputBinding()),
      _route(Routes.HEIGHT_INPUT, const HeightInputView(), HeightInputBinding()),
      _route(
        Routes.FITNESS_GOAL,
        const FitnessGoalView(),
        FitnessGoalBinding(),
      ),
      _route(
        Routes.ACTIVITY_LEVEL,
        const ActivityLevelView(),
        ActivityLevelBinding(),
      ),
      _route(
        Routes.FITNESS_LEVEL,
        const FitnessLevelView(),
        FitnessLevelBinding(),
      ),
      _route(
        Routes.NOTIFICATION_PERMISSION,
        const NotificationPermissionView(),
        NotificationPermissionBinding(),
      ),
      _route(
        Routes.PROFILE_SUMMARY,
        const ProfileSummaryView(),
        ProfileSummaryBinding(),
      ),
      _route(Routes.BOOK_SESSION, const BookSessionView(), BookSessionBinding()),
      _route(Routes.MY_BOOKINGS, const MyBookingsView(), MyBookingsBinding()),
      _route(Routes.SEARCH, const SearchView(), SearchBinding()),
      _route(Routes.SETTINGS, const SettingsView(), SettingsBinding()),
      _route(Routes.NOTIFICATIONS, const NotificationsView(), NotificationsBinding()),
      _route(
        Routes.TRAINER_DASHBOARD,
        const TrainerDashboardView(),
        TrainerDashboardBinding(),
      ),
      _route(
        Routes.TRAINER_AVAILABILITY,
        const TrainerAvailabilityView(),
        TrainerAvailabilityBinding(),
      ),
      _route(
        Routes.ADMIN_DASHBOARD,
        const AdminDashboardView(),
        AdminDashboardBinding(),
      ),
      _route(
        Routes.TX_HISTORY,
        const TransactionHistoryScreen(),
        WalletBinding(),
      ),
      GoRoute(
        path: Routes.ALL_SESSIONS,
        builder: (_, __) => const AllSessionsView(),
      ),
      _route(
        Routes.STREAK_DETAILS,
        const StreakDetailsView(),
        StreakDetailsBinding(),
      ),
      _route(
        Routes.GOALS_DETAILS,
        const GoalsDetailsView(),
        GoalsDetailsBinding(),
      ),
    ],
  );

  static void go(String location, {Object? extra}) {
    currentExtra = extra;
    router.go(location, extra: extra);
  }

  static Future<T?> push<T>(String location, {Object? extra}) {
    currentExtra = extra;
    return router.push<T>(location, extra: extra);
  }

  static void pop<T extends Object?>([T? result]) {
    if (router.canPop()) {
      router.pop<T>(result);
    }
  }

  static GoRoute _route(String path, Widget page, [dynamic binding]) {
    return GoRoute(
      path: path,
      builder: (_, __) => _withBinding(binding, page),
    );
  }

  static Widget _withBinding(dynamic binding, Widget child) {
    try {
      binding?.dependencies();
    } catch (_) {
      // ignore: no-op during migration
    }
    return child;
  }
}
