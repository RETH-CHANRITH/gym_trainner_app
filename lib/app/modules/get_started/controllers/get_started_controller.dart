import 'package:flutter/material.dart';
import 'package:gym_trainer/app/utils/app_scaffold_messenger.dart';

class GetStartedController extends ChangeNotifier {
  void startProfile() {
    // Navigate to Gender Selection screen
    navigateToNamed('/gender-selection');
  }
}
