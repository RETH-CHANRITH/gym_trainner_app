import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'admin_api_service.dart';
import 'admin_permission_service.dart';

final adminPermissionServiceProvider =
    FutureProvider<AdminPermissionService>((ref) async {
  final service = AdminPermissionService();
  await service.init();
  return service;
});

final adminApiServiceProvider = FutureProvider<AdminApiService>((ref) async {
  await ref.watch(adminPermissionServiceProvider.future);
  final api = AdminApiService();
  await api.init();
  return api;
});
