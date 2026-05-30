import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../routes/app_router.dart';

class GetStartedState {
  const GetStartedState();
}

final getStartedControllerProvider =
    NotifierProvider<GetStartedController, GetStartedState>(
      GetStartedController.new,
    );

class GetStartedController extends Notifier<GetStartedState> {
  @override
  GetStartedState build() {
    return const GetStartedState();
  }

  void startProfile() {
    // Navigate to Gender Selection screen
    AppRouter.push('/gender-selection');
  }
}
