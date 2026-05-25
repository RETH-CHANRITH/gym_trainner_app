import 'package:flutter/material.dart';
import 'package:gym_trainer/app/utils/app_scaffold_messenger.dart';
import '../../../routes/app_pages.dart';

class SplashController extends ChangeNotifier {
  Future<void> start() async {
    await Future.delayed(const Duration(milliseconds: 3000));
    navigateToNamedAndRemoveAll(Routes.ONBOARDING);
  }
}
