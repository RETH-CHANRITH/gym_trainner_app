import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'admin_dashboard_notifier.dart';

final adminDashboardControllerProvider = Provider<AdminDashboardNotifier>((ref) {
  // Compatibility provider: expose the Notifier instance where code still
  // expects a controller-like object.
  return ref.read(adminDashboardNotifierProvider.notifier);
});
