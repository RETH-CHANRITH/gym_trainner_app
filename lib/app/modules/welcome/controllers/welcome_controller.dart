import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../routes/app_router.dart';

class WelcomeState {
  const WelcomeState();
}

final welcomeControllerProvider =
    AutoDisposeNotifierProvider<WelcomeController, WelcomeState>(
      WelcomeController.new,
    );

class WelcomeController extends AutoDisposeNotifier<WelcomeState> {
  @override
  WelcomeState build() {
    return const WelcomeState();
  }

  void goToGetStarted() {
    // Navigate to Get Started screen
    AppRouter.push('/get-started');
  }
}
