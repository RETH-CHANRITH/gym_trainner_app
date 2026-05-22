import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/app_bootstrap_service.dart';
import '../services/user_role_service.dart';
import '../services/user_support_service.dart';

final appBootstrapProvider = Provider<AppBootstrapService>((ref) {
  return AppBootstrapService();
});

final userSupportServiceProvider = Provider<UserSupportService>((ref) {
  return UserSupportService();
});

final userRoleServiceProvider = Provider<UserRoleService>((ref) {
  return UserRoleService();
});