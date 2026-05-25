import 'package:flutter/material.dart';
import 'package:gym_trainer/app/utils/app_scaffold_messenger.dart';

class WelcomeController extends ChangeNotifier {
  void goToGetStarted() {
    // Navigate to Get Started screen
    navigateToNamed('/get-started');
  }
}
