import 'package:flutter/material.dart';

import 'package:go_router/go_router.dart';



import '../modules/splash/views/splash_view.dart';

import '../modules/onboarding/views/onboarding_view.dart';

import '../modules/favorite/views/favorite_view.dart';

import '../modules/home/views/home_view.dart';

import '../modules/login/views/login_view.dart';

import '../modules/forgot_password/views/forgot_password_view.dart';

import '../modules/message_screen/views/message_screen_view.dart';

import '../modules/sign_up/views/sign_up_view.dart';

import '../modules/trainer/views/trainer_details_view.dart';

import '../modules/wallet/views/wallet_screen.dart';

import '../modules/welcome/views/welcome_view.dart';

import '../modules/get_started/views/get_started_view.dart';

import '../modules/gender_selection/views/gender_selection_view.dart';

import '../modules/age_input/views/age_input_view.dart';

import '../modules/weight_input/views/weight_input_view.dart';

import '../modules/height_input/views/height_input_view.dart';

import '../modules/fitness_goal/views/fitness_goal_view.dart';

import '../modules/activity_level/views/activity_level_view.dart';

import '../modules/fitness_level/views/fitness_level_view.dart';

import '../modules/notification_permission/views/notification_permission_view.dart';

import '../modules/profile_summary/views/profile_summary_view.dart';

import '../modules/book_session/views/book_session_view.dart';

import '../modules/my_bookings/views/my_bookings_view.dart';

import '../modules/home/views/all_sessions_view.dart';

import '../modules/search/views/search_view.dart';

import '../modules/settings/views/settings_view.dart';

import '../modules/notifications/views/notifications_view.dart';

import '../modules/wallet/views/transaction_history_screen.dart';

import '../modules/trainer_dashboard/views/trainer_dashboard_view.dart';

import '../modules/trainer_availability/views/trainer_availability_view.dart';

import '../modules/admin_dashboard/views/admin_dashboard_view.dart';

import '../modules/streak_details/views/streak_details_view.dart';

import '../modules/goals_details/views/goals_details_view.dart';



import 'app_pages.dart';



class AppRouter {

  AppRouter._();



  /// Root navigator — full-screen flows (login, profile onboarding, etc.).

  static final GlobalKey<NavigatorState> rootNavigatorKey =

      GlobalKey<NavigatorState>();



  /// Shell navigator — keeps [HomeView] (and bottom nav) mounted underneath overlays.

  static final GlobalKey<NavigatorState> shellNavigatorKey =

      GlobalKey<NavigatorState>();



  /// Backwards-compatible alias used by legacy call sites.

  static GlobalKey<NavigatorState> get navigatorKey => rootNavigatorKey;



  static Object? currentExtra;



  static final GoRouter router = GoRouter(

    navigatorKey: rootNavigatorKey,

    initialLocation: Routes.SPLASH,

    routes: [

      _route(Routes.SPLASH, const SplashView()),

      _route(Routes.ONBOARDING, const OnboardingView()),

      ShellRoute(

        navigatorKey: shellNavigatorKey,

        builder: (_, __, child) => HomeView(shellChild: child),

        routes: [

          GoRoute(

            path: Routes.HOME,

            builder: (_, __) => const SizedBox.shrink(),

          ),

        ],

      ),

      _route(Routes.FAVORITE, const FavouriteView()),

      _overlayRoute(Routes.WALLET, WalletScreen()),

      GoRoute(

        path: Routes.PROFILE,

        redirect: (_, __) => Routes.HOME,

      ),

      _route(Routes.FAVOURITE, const FavouriteView()),

      _overlayRoute(

        Routes.MESSAGE_SCREEN,

        const MessagingScreen(),

      ),

      _overlayRoute(Routes.TRAINER_DETAILS, const TrainerDetailsView()),

      _route(Routes.LOGIN, const LoginView()),

      _route(

        Routes.FORGOT_PASSWORD,

        const ForgotPasswordView(),

      ),

      _route(Routes.SIGN_UP, const SignUpView()),

      _route(Routes.WELCOME, const WelcomeView()),

      _overlayRoute(Routes.GET_STARTED, const GetStartedView()),

      GoRoute(

        path: Routes.EDIT_PROFILE,

        redirect: (_, __) => Routes.GET_STARTED,

      ),

      _overlayRoute(

        Routes.GENDER_SELECTION,

        const GenderSelectionView(),

      ),

      _overlayRoute(Routes.AGE_INPUT, const AgeInputView()),

      _overlayRoute(Routes.WEIGHT_INPUT, const WeightInputView()),

      _overlayRoute(Routes.HEIGHT_INPUT, const HeightInputView()),

      _overlayRoute(

        Routes.FITNESS_GOAL,

        const FitnessGoalView(),

      ),

      _overlayRoute(

        Routes.ACTIVITY_LEVEL,

        const ActivityLevelView(),

      ),

      _overlayRoute(

        Routes.FITNESS_LEVEL,

        const FitnessLevelView(),

      ),

      _overlayRoute(

        Routes.NOTIFICATION_PERMISSION,

        const NotificationPermissionView(),

      ),

      _overlayRoute(

        Routes.PROFILE_SUMMARY,

        const ProfileSummaryView(),

      ),

      _overlayRoute(Routes.BOOK_SESSION, const BookSessionView()),

      _overlayRoute(Routes.MY_BOOKINGS, const MyBookingsView()),

      _overlayRoute(Routes.SEARCH, const SearchView()),

      _overlayRoute(Routes.SETTINGS, const SettingsView()),

      _overlayRoute(Routes.NOTIFICATIONS, const NotificationsView()),

      _route(

        Routes.TRAINER_DASHBOARD,

        const TrainerDashboardView(),

      ),

      _overlayRoute(

        Routes.TRAINER_AVAILABILITY,

        const TrainerAvailabilityView(),

      ),

      _route(

        Routes.ADMIN_DASHBOARD,

        const AdminDashboardView(),

      ),

      _overlayRoute(

        Routes.TX_HISTORY,

        const TransactionHistoryScreen(),

      ),

      GoRoute(

        path: Routes.ALL_SESSIONS,

        parentNavigatorKey: rootNavigatorKey,

        builder: (_, __) => const AllSessionsView(),

      ),

      _overlayRoute(

        Routes.STREAK_DETAILS,

        const StreakDetailsView(),

      ),

      _overlayRoute(

        Routes.GOALS_DETAILS,

        const GoalsDetailsView(),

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



  /// Full-screen route (replaces shell when used with [go]).

  static GoRoute _route(String path, Widget page) {

    return GoRoute(

      path: path,

      builder: (_, __) => page,

    );

  }



  /// Overlay on the root navigator so [HomeView] bottom nav stays in the tree.

  static GoRoute _overlayRoute(String path, Widget page) {

    return GoRoute(

      path: path,

      parentNavigatorKey: rootNavigatorKey,

      builder: (_, __) => page,

    );

  }

}


