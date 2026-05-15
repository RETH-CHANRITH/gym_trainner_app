import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/app_bootstrap_service.dart';
import '../services/user_role_service.dart';

final appBootstrapProvider = Provider<AppBootstrapService>((ref) {
  return AppBootstrapService();
});

final userRoleServiceProvider = Provider<UserRoleService>((ref) {
  return UserRoleService();
});