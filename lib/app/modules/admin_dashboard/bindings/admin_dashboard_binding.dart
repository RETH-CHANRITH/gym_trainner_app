import 'dart:async';

import '../../../routes/bindings_shim.dart';
import '../../../services/admin_api_service.dart';
import '../../../services/admin_permission_service.dart';

class AdminDashboardBinding extends Bindings {
  @override
  void dependencies() {
    final permission = AdminPermissionService();
    final api = AdminApiService();
    unawaited(permission.init());
    unawaited(api.init());
  }
}
