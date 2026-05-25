import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_trainer/infrastructure/api/api_client.dart';
import 'package:gym_trainer/infrastructure/api/repositories.dart';
import '../services/user_support_service.dart';
import '../modules/book_session/controllers/book_session_controller.dart';
import '../modules/profile_summary/controllers/profile_summary_controller.dart';

import '../modules/activity_level/controllers/activity_level_controller.dart';
import '../modules/age_input/controllers/age_input_controller.dart';
import '../modules/wallet/controllers/wallet_controller.dart';
import '../modules/fitness_goal/controllers/fitness_goal_controller.dart';
import '../modules/fitness_level/controllers/fitness_level_controller.dart';
import '../modules/gender_selection/controllers/gender_selection_controller.dart';
import '../modules/height_input/controllers/height_input_controller.dart';
import '../modules/notification_permission/controllers/notification_permission_controller.dart';
import '../modules/notifications/controllers/notifications_controller.dart';
import '../modules/weight_input/controllers/weight_input_controller.dart';
import '../services/bookings_service.dart';
import '../services/favourites_service.dart';
import '../services/user_profile_service.dart';
import '../services/user_role_service.dart';
import '../modules/search/controllers/search_controller.dart';
import '../modules/trainer/controllers/trainer_details_controller.dart';
import '../modules/login/controllers/login_controller.dart';
import '../modules/trainer_availability/controllers/trainer_availability_controller.dart';
import '../modules/home/controllers/home_controller.dart';
import '../modules/messaging/controllers/messaging_controller.dart';
import '../modules/my_bookings/controllers/my_bookings_controller.dart';
import '../modules/message_screen/controllers/message_screen_controller.dart';
import '../modules/trainer_dashboard/controllers/trainer_dashboard_controller.dart';
import '../modules/sign_up/controllers/sign_up_controller.dart';
import '../modules/forgot_password/controllers/forgot_password_controller.dart';
import '../modules/splash/controllers/splash_controller.dart';
import '../modules/favorite/controllers/favorite_controller.dart';
import '../modules/get_started/controllers/get_started_controller.dart';
import '../modules/profile/controllers/profile_controller.dart';
import '../modules/admin_dashboard/controllers/admin_dashboard_controller.dart';
import '../modules/welcome/controllers/welcome_controller.dart';
import '../modules/onboarding/controllers/onboarding_controller.dart';
import '../modules/goals_details/controllers/goals_details_controller.dart';
import '../modules/streak_details/controllers/streak_details_controller.dart';
import '../modules/settings/controllers/settings_controller.dart';

final userProfileServiceProvider = ChangeNotifierProvider<UserProfileService>((ref) {
  final svc = UserProfileService();
  // initialize async listeners but return immediately
  svc.init();
  return svc;
});

final favouritesServiceProvider = ChangeNotifierProvider<FavouritesService>((ref) {
  final svc = FavouritesService();
  return svc;
});

final userSupportServiceProvider = Provider<UserSupportService>((ref) {
  return UserSupportService();
});

final bookingsServiceProvider = ChangeNotifierProvider<BookingsService>((ref) {
  final svc = BookingsService();
  return svc;
});

final userRoleServiceProvider = Provider<UserRoleService>((ref) {
  final svc = UserRoleService();
  return svc;
});

final walletControllerProvider = ChangeNotifierProvider<WalletController>((ref) {
  final notifications = ref.read(notificationsControllerProvider);
  final ctl = WalletController(notifications);
  return ctl;
});

final genderSelectionControllerProvider =
    ChangeNotifierProvider.autoDispose<GenderSelectionController>((ref) {
  final profile = ref.read(userProfileServiceProvider);
  return GenderSelectionController(profile);
});

final ageInputControllerProvider =
    ChangeNotifierProvider.autoDispose<AgeInputController>((ref) {
  final profile = ref.read(userProfileServiceProvider);
  return AgeInputController(profile);
});

final heightInputControllerProvider =
    ChangeNotifierProvider.autoDispose<HeightInputController>((ref) {
  final profile = ref.read(userProfileServiceProvider);
  return HeightInputController(profile);
});

final fitnessGoalControllerProvider =
    ChangeNotifierProvider.autoDispose<FitnessGoalController>((ref) {
  final profile = ref.read(userProfileServiceProvider);
  return FitnessGoalController(profile);
});

final activityLevelControllerProvider =
    ChangeNotifierProvider.autoDispose<ActivityLevelController>((ref) {
  final profile = ref.read(userProfileServiceProvider);
  return ActivityLevelController(profile);
});

final fitnessLevelControllerProvider =
    ChangeNotifierProvider.autoDispose<FitnessLevelController>((ref) {
  final profile = ref.read(userProfileServiceProvider);
  return FitnessLevelController(profile);
});

final notificationPermissionControllerProvider =
    ChangeNotifierProvider.autoDispose<NotificationPermissionController>((ref) {
  return NotificationPermissionController();
});

final notificationsControllerProvider =
    ChangeNotifierProvider<NotificationsController>((ref) {
  final ctl = NotificationsController();
  return ctl;
});

final searchControllerProvider =
    ChangeNotifierProvider.autoDispose<SearchController>((ref) {
  return SearchController();
});

final weightInputControllerProvider =
    ChangeNotifierProvider.autoDispose<WeightInputController>((ref) {
  final profile = ref.read(userProfileServiceProvider);
  return WeightInputController(profile);
});

final trainerDetailsControllerProvider =
    ChangeNotifierProvider.autoDispose<TrainerDetailsController>((ref) {
  return TrainerDetailsController();
});

final trainerDashboardControllerProvider =
    ChangeNotifierProvider.autoDispose<TrainerDashboardController>((ref) {
  final profile = ref.read(userProfileServiceProvider);
  final ctl = TrainerDashboardController(profileService: profile);
  return ctl;
});

final trainerAvailabilityControllerProvider =
    ChangeNotifierProvider.autoDispose<TrainerAvailabilityController>((ref) {
  final ctl = TrainerAvailabilityController();
  return ctl;
});

final adminDashboardControllerProvider =
    ChangeNotifierProvider.autoDispose<AdminDashboardController>((ref) {
  final ctl = AdminDashboardController();
  return ctl;
});

final bookSessionControllerProvider =
    ChangeNotifierProvider.autoDispose<BookSessionController>((ref) {
  final bookings = ref.read(bookingsServiceProvider);
  return BookSessionController(bookings);
});




final loginControllerProvider =
    ChangeNotifierProvider.autoDispose<LoginController>((ref) {
  final roleSvc = ref.read(userRoleServiceProvider);
  return LoginController(roleSvc);
});

final homeControllerProvider =
    ChangeNotifierProvider.autoDispose<HomeController>((ref) {
  final bookings = ref.read(bookingsServiceProvider);
  return HomeController(bookings);
});

final messagingControllerProvider =
    ChangeNotifierProvider.autoDispose<MessagingController>((ref) {
  return MessagingController();
});

final myBookingsControllerProvider =
    ChangeNotifierProvider.autoDispose<MyBookingsController>((ref) {
  final bookings = ref.read(bookingsServiceProvider);
  final wallet = ref.read(walletControllerProvider);
  return MyBookingsController(bookings, wallet);
});

final messageScreenControllerProvider =
    ChangeNotifierProvider.autoDispose<MessageScreenController>((ref) {
  return MessageScreenController();
});

final signUpControllerProvider =
    ChangeNotifierProvider.autoDispose<SignUpController>((ref) {
  final roleSvc = ref.read(userRoleServiceProvider);
  return SignUpController(roleSvc);
});

final forgotPasswordControllerProvider =
    ChangeNotifierProvider.autoDispose<ForgotPasswordController>((ref) {
  return ForgotPasswordController();
});

final splashControllerProvider =
    ChangeNotifierProvider.autoDispose<SplashController>((ref) {
  return SplashController();
});

final welcomeControllerProvider =
    ChangeNotifierProvider.autoDispose<WelcomeController>((ref) {
  final ctl = WelcomeController();
  return ctl;
});

final favoriteControllerProvider =
    ChangeNotifierProvider.autoDispose<FavoriteController>((ref) {
  final ctl = FavoriteController();
  return ctl;
});

final getStartedControllerProvider =
    ChangeNotifierProvider.autoDispose<GetStartedController>((ref) {
  final ctl = GetStartedController();
  return ctl;
});

final profileControllerProvider =
    ChangeNotifierProvider.autoDispose<ProfileController>((ref) {
  final ctl = ProfileController();
  return ctl;
});

final onboardingControllerProvider =
    ChangeNotifierProvider.autoDispose<OnboardingController>((ref) {
  final roleSvc = ref.read(userRoleServiceProvider);
  final ctl = OnboardingController(roleSvc);
  return ctl;
});

final profileSummaryControllerProvider =
    ChangeNotifierProvider.autoDispose<ProfileSummaryController>((ref) {
  final profile = ref.read(userProfileServiceProvider);
  final ctl = ProfileSummaryController(profile);
  return ctl;
});

final goalsDetailsControllerProvider =
    ChangeNotifierProvider.autoDispose<GoalsDetailsController>((ref) {
  final ctl = GoalsDetailsController();
  return ctl;
});

final streakDetailsControllerProvider =
    ChangeNotifierProvider.autoDispose<StreakDetailsController>((ref) {
  final ctl = StreakDetailsController();
  return ctl;
});

final settingsControllerProvider =
    ChangeNotifierProvider.autoDispose<SettingsController>((ref) {
  final profile = ref.read(userProfileServiceProvider);
  final support = ref.read(userSupportServiceProvider);
  final ctl = SettingsController(profile, support);
  return ctl;
});

/// --- API client & repositories ---
final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(baseUrl: 'https://gym-trainer-backend-9lxr.onrender.com/api/v1');
});

final userRepositoryProvider = Provider<UserRepository>((ref) {
  final client = ref.read(apiClientProvider);
  return UserRepository(client);
});

final trainerRepositoryProvider = Provider<TrainerRepository>((ref) {
  final client = ref.read(apiClientProvider);
  return TrainerRepository(client);
});

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  final client = ref.read(apiClientProvider);
  return BookingRepository(client);
});