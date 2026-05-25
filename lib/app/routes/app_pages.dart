import 'package:flutter/widgets.dart';

import '../modules/splash/views/splash_view.dart';
import '../modules/onboarding/views/onboarding_view.dart';
import '../modules/favorite/views/favorite_view.dart';
import '../modules/home/views/home_view.dart';
import '../modules/login/views/login_view.dart';
import '../modules/forgot_password/views/forgot_password_view.dart';
import '../modules/message_screen/views/message_screen_view.dart';
import '../modules/profile/views/profile_screen.dart';
import '../modules/sign_up/views/sign_up_view.dart';
import '../modules/trainer/views/trainer_details_view.dart';
// GetX Bindings removed — controllers are provided via Riverpod providers.
import '../modules/settings/views/settings_view.dart';
import '../modules/notifications/views/notifications_view.dart';
import '../modules/wallet/views/transaction_history_screen.dart';
import '../modules/trainer_dashboard/views/trainer_dashboard_view.dart';
import '../modules/trainer_availability/views/trainer_availability_view.dart';
import '../modules/admin_dashboard/views/admin_dashboard_view.dart';
import '../modules/streak_details/views/streak_details_view.dart';
import '../modules/goals_details/views/goals_details_view.dart';
import '../modules/home/views/all_sessions_view.dart';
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
import '../modules/search/views/search_view.dart';

part 'app_routes.dart';

class AppPages {
  static const INITIAL = Routes.SPLASH;

  static final routes = <dynamic>[];

  /// MaterialApp-compatible route map (used while migrating off GetX)
  static final routesMap = <String, WidgetBuilder>{
    Routes.SPLASH: (_) => const SplashView(),
    Routes.ONBOARDING: (_) => const OnboardingView(),
    Routes.HOME: (_) => const HomeView(),
    Routes.FAVORITE: (_) => const FavouriteView(),
    Routes.WALLET: (_) => WalletScreen(),
    Routes.PROFILE: (_) => ProfileScreen(),
    _Paths.MESSAGE_SCREEN: (_) => const MessagingScreen(),
    _Paths.TRAINER_DETAILS: (_) => TrainerDetailsView(),
    _Paths.LOGIN: (_) => const LoginView(),
    _Paths.FORGOT_PASSWORD: (_) => const ForgotPasswordView(),
    _Paths.SIGN_UP: (_) => const SignUpView(),
    _Paths.WELCOME: (_) => const WelcomeView(),
    _Paths.GET_STARTED: (_) => const GetStartedView(),
    _Paths.GENDER_SELECTION: (_) => const GenderSelectionView(),
    _Paths.AGE_INPUT: (_) => const AgeInputView(),
    _Paths.WEIGHT_INPUT: (_) => const WeightInputView(),
    _Paths.HEIGHT_INPUT: (_) => const HeightInputView(),
    _Paths.FITNESS_GOAL: (_) => const FitnessGoalView(),
    _Paths.ACTIVITY_LEVEL: (_) => const ActivityLevelView(),
    _Paths.FITNESS_LEVEL: (_) => const FitnessLevelView(),
    _Paths.NOTIFICATION_PERMISSION: (_) => const NotificationPermissionView(),
    _Paths.PROFILE_SUMMARY: (_) => const ProfileSummaryView(),
    _Paths.BOOK_SESSION: (_) => const BookSessionView(),
    _Paths.MY_BOOKINGS: (_) => const MyBookingsView(),
    _Paths.SEARCH: (_) => const SearchView(),
    _Paths.SETTINGS: (_) => const SettingsView(),
    _Paths.NOTIFICATIONS: (_) => const NotificationsView(),
    _Paths.TRAINER_DASHBOARD: (_) => const TrainerDashboardView(),
    _Paths.TRAINER_AVAILABILITY: (_) => const TrainerAvailabilityView(),
    _Paths.ADMIN_DASHBOARD: (_) => const AdminDashboardView(),
    _Paths.TX_HISTORY: (_) => const TransactionHistoryScreen(),
    _Paths.ALL_SESSIONS: (_) => const AllSessionsView(),
    _Paths.STREAK_DETAILS: (_) => const StreakDetailsView(),
    _Paths.GOALS_DETAILS: (_) => const GoalsDetailsView(),
  };
}
