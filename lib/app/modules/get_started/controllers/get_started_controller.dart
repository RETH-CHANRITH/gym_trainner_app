import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../routes/app_router.dart';

class GetStartedState {
  const GetStartedState();
}

final getStartedControllerProvider =
    AutoDisposeNotifierProvider<GetStartedController, GetStartedState>(
      GetStartedController.new,
    );

class GetStartedController extends AutoDisposeNotifier<GetStartedState> {
  @override
  GetStartedState build() {
    return const GetStartedState();
  }

  void startProfile() {
    // Navigate to Gender Selection screen
    AppRouter.push('/gender-selection');
  }
}
