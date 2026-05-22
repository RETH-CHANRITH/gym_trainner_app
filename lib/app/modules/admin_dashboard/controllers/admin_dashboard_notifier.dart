import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/snackbar_service.dart';
import '../../../routes/app_pages.dart';
import '../../../routes/app_router.dart';

class AdminDashboardState {
  final String displayName;
  final bool isLoading;
  final bool isActionLoading;
  final int currentTab;
  final List<Map<String, dynamic>> trainerApplications;
  final List<Map<String, dynamic>> users;
  final List<Map<String, dynamic>> bookings;
  final List<Map<String, dynamic>> transactions;
  final List<Map<String, dynamic>> supportTickets;
  final List<Map<String, dynamic>> disputes;
  final List<Map<String, dynamic>> refunds;
  final List<Map<String, dynamic>> payouts;
  final List<Map<String, dynamic>> gdprRequests;
  final List<Map<String, dynamic>> auditLogs;
  final int activeTrainersCount;
  final int pendingTrainerApplicationsCount;
  final int activeUsersCount;
  final int openBookingsCount;
  final int supportOpenCount;
  final int disputeOpenCount;
  final int payoutPendingCount;
  final int refundPendingCount;
  final int gdprPendingCount;
  final double monthlyRevenue;
  final List<Map<String, String>> recentActivity;
  final String searchUsersQuery;
  final String filterUsersStatus;

  const AdminDashboardState({
    this.displayName = 'Admin',
    this.isLoading = true,
    this.isActionLoading = false,
    this.currentTab = 0,
    this.trainerApplications = const [],
    this.users = const [],
    this.bookings = const [],
    this.transactions = const [],
    this.supportTickets = const [],
    this.disputes = const [],
    this.refunds = const [],
    this.payouts = const [],
    this.gdprRequests = const [],
    this.auditLogs = const [],
    this.activeTrainersCount = 0,
    this.pendingTrainerApplicationsCount = 0,
    this.activeUsersCount = 0,
    this.openBookingsCount = 0,
    this.supportOpenCount = 0,
    this.disputeOpenCount = 0,
    this.payoutPendingCount = 0,
    this.refundPendingCount = 0,
    this.gdprPendingCount = 0,
    this.monthlyRevenue = 0.0,
    this.recentActivity = const [],
    this.searchUsersQuery = '',
    this.filterUsersStatus = 'active',
  });

  AdminDashboardState copyWith({
    String? displayName,
    bool? isLoading,
    bool? isActionLoading,
    int? currentTab,
    List<Map<String, dynamic>>? trainerApplications,
    List<Map<String, dynamic>>? users,
    List<Map<String, dynamic>>? bookings,
    List<Map<String, dynamic>>? transactions,
    List<Map<String, dynamic>>? supportTickets,
    List<Map<String, dynamic>>? disputes,
    List<Map<String, dynamic>>? refunds,
    List<Map<String, dynamic>>? payouts,
    List<Map<String, dynamic>>? gdprRequests,
    List<Map<String, dynamic>>? auditLogs,
    int? activeTrainersCount,
    int? pendingTrainerApplicationsCount,
    int? activeUsersCount,
    int? openBookingsCount,
    int? supportOpenCount,
    int? disputeOpenCount,
    int? payoutPendingCount,
    int? refundPendingCount,
    int? gdprPendingCount,
    double? monthlyRevenue,
    List<Map<String, String>>? recentActivity,
    String? searchUsersQuery,
    String? filterUsersStatus,
  }) {
    return AdminDashboardState(
      displayName: displayName ?? this.displayName,
      isLoading: isLoading ?? this.isLoading,
      isActionLoading: isActionLoading ?? this.isActionLoading,
      currentTab: currentTab ?? this.currentTab,
      trainerApplications: trainerApplications ?? this.trainerApplications,
      users: users ?? this.users,
      bookings: bookings ?? this.bookings,
      transactions: transactions ?? this.transactions,
      supportTickets: supportTickets ?? this.supportTickets,
      disputes: disputes ?? this.disputes,
      refunds: refunds ?? this.refunds,
      payouts: payouts ?? this.payouts,
      gdprRequests: gdprRequests ?? this.gdprRequests,
      auditLogs: auditLogs ?? this.auditLogs,
      activeTrainersCount: activeTrainersCount ?? this.activeTrainersCount,
      pendingTrainerApplicationsCount:
          pendingTrainerApplicationsCount ?? this.pendingTrainerApplicationsCount,
      activeUsersCount: activeUsersCount ?? this.activeUsersCount,
      openBookingsCount: openBookingsCount ?? this.openBookingsCount,
      supportOpenCount: supportOpenCount ?? this.supportOpenCount,
      disputeOpenCount: disputeOpenCount ?? this.disputeOpenCount,
      payoutPendingCount: payoutPendingCount ?? this.payoutPendingCount,
      refundPendingCount: refundPendingCount ?? this.refundPendingCount,
      gdprPendingCount: gdprPendingCount ?? this.gdprPendingCount,
      monthlyRevenue: monthlyRevenue ?? this.monthlyRevenue,
      recentActivity: recentActivity ?? this.recentActivity,
      searchUsersQuery: searchUsersQuery ?? this.searchUsersQuery,
      filterUsersStatus: filterUsersStatus ?? this.filterUsersStatus,
    );
  }
}
class AdminDashboardNotifier extends Notifier<AdminDashboardState> {
  final FirebaseFirestore _firestore;
  final List<StreamSubscription> _subscriptions = [];
  Timer? _kpiRecomputeDebounce;
  Timer? _activityRecomputeDebounce;

  AdminDashboardNotifier({FirebaseFirestore? firestore}) : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  AdminDashboardState build() {
    // Initialize with defaults, then start listeners
    state = const AdminDashboardState();
    _init();
    ref.onDispose(() {
      _kpiRecomputeDebounce?.cancel();
      _activityRecomputeDebounce?.cancel();
      for (final s in _subscriptions) {
        s.cancel();
      }
    });
    return state;
  }

  void setCurrentTab(int index) {
    state = state.copyWith(currentTab: index);
  }

  void _init() {
    final user = FirebaseAuth.instance.currentUser;
    final name = user?.displayName?.trim();
    if (name != null && name.isNotEmpty) {
      state = state.copyWith(displayName: name);
    }
    _listenCollections();
  }

  // cleanup handled via ref.onDispose in build()

  void _listenCollections() {
    const int limit = 120;

    _subscriptions.add(
      _firestore.collection('trainerApplications').limit(limit).snapshots().listen((snap) {
        final list = snap.docs.map((d) => {'id': d.id, ...d.data()}).toList().cast<Map<String, dynamic>>();
        state = state.copyWith(trainerApplications: list);
        _scheduleRecentActivityRecompute();
      }, onError: (_) {}),
    );

    _subscriptions.add(
      _firestore.collection('users').limit(limit).snapshots().listen((snap) {
        final list = snap.docs.map((d) => {'id': d.id, ...d.data()}).toList().cast<Map<String, dynamic>>();
        state = state.copyWith(users: list);
        _scheduleKpiRecompute();
      }, onError: (_) {}),
    );

    _subscriptions.add(
      _firestore.collection('bookings').limit(limit).snapshots().listen((snap) {
        final list = snap.docs.map((d) => {'id': d.id, ...d.data()}).toList().cast<Map<String, dynamic>>();
        state = state.copyWith(bookings: list);
        _scheduleKpiRecompute();
        _scheduleRecentActivityRecompute();
      }, onError: (_) {}),
    );

    _subscriptions.add(
      _firestore.collection('transactions').limit(limit).snapshots().listen((snap) {
        final list = snap.docs.map((d) => {'id': d.id, ...d.data()}).toList().cast<Map<String, dynamic>>();
        state = state.copyWith(transactions: list);
        _scheduleKpiRecompute();
      }, onError: (_) {}),
    );

    _subscriptions.add(
      _firestore.collection('supportTickets').limit(limit).snapshots().listen((snap) {
        final list = snap.docs.map((d) => {'id': d.id, ...d.data()}).toList().cast<Map<String, dynamic>>();
        state = state.copyWith(supportTickets: list);
        _scheduleKpiRecompute();
        _scheduleRecentActivityRecompute();
      }, onError: (_) {}),
    );

    _subscriptions.add(
      _firestore.collection('disputes').limit(limit).snapshots().listen((snap) {
        final list = snap.docs.map((d) => {'id': d.id, ...d.data()}).toList().cast<Map<String, dynamic>>();
        state = state.copyWith(disputes: list);
        _scheduleKpiRecompute();
        _scheduleRecentActivityRecompute();
      }, onError: (_) {}),
    );

    _subscriptions.add(
      _firestore.collection('refunds').limit(limit).snapshots().listen((snap) {
        final list = snap.docs.map((d) => {'id': d.id, ...d.data()}).toList().cast<Map<String, dynamic>>();
        state = state.copyWith(refunds: list);
        _scheduleKpiRecompute();
      }, onError: (_) {}),
    );

    _subscriptions.add(
      _firestore.collection('payouts').limit(limit).snapshots().listen((snap) {
        final list = snap.docs.map((d) => {'id': d.id, ...d.data()}).toList().cast<Map<String, dynamic>>();
        state = state.copyWith(payouts: list);
        _scheduleKpiRecompute();
      }, onError: (_) {}),
    );

    _subscriptions.add(
      _firestore.collection('gdprRequests').limit(limit).snapshots().listen((snap) {
        final list = snap.docs.map((d) => {'id': d.id, ...d.data()}).toList().cast<Map<String, dynamic>>();
        state = state.copyWith(gdprRequests: list);
        _scheduleKpiRecompute();
      }, onError: (_) {}),
    );

    _subscriptions.add(
      _firestore.collection('auditLogs').orderBy('createdAt', descending: true).limit(120).snapshots().listen((snap) {
        final list = snap.docs.map((d) => {'id': d.id, ...d.data()}).toList().cast<Map<String, dynamic>>();
        state = state.copyWith(auditLogs: list);
        _scheduleRecentActivityRecompute();
      }, onError: (_) {}),
    );

    Future<void>.delayed(const Duration(milliseconds: 700), () {
      state = state.copyWith(isLoading: false);
    });
  }

  void _scheduleKpiRecompute() {
    _kpiRecomputeDebounce?.cancel();
    _kpiRecomputeDebounce = Timer(const Duration(milliseconds: 220), () {
      _recomputeKpis();
    });
  }

  void _scheduleRecentActivityRecompute() {
    _activityRecomputeDebounce?.cancel();
    _activityRecomputeDebounce = Timer(const Duration(milliseconds: 280), () {
      _recomputeRecentActivity();
    });
  }

  void _recomputeKpis() {
    final trainerApplications = state.trainerApplications;
    final users = state.users;
    final bookings = state.bookings;
    final transactions = state.transactions;
    final supportTickets = state.supportTickets;
    final disputes = state.disputes;
    final payouts = state.payouts;
    final refunds = state.refunds;
    final gdprRequests = state.gdprRequests;

    final pendingTrainerApplicationsCount = trainerApplications.where((a) {
      final status = (a['status'] ?? 'pending').toString().toLowerCase();
      return status == 'pending';
    }).length;

    final activeUsersCount = users.where((u) {
      final role = (u['role'] ?? 'user').toString().toLowerCase();
      final status = (u['accountStatus'] ?? 'active').toString().toLowerCase();
      return role == 'user' && status != 'suspended';
    }).length;

    final activeTrainersCount = users.where((u) {
      final role = (u['role'] ?? '').toString().toLowerCase();
      final status = (u['accountStatus'] ?? 'active').toString().toLowerCase();
      return role == 'trainer' && status != 'suspended';
    }).length;

    final openBookingsCount = bookings.where((b) {
      final status = (b['status'] ?? '').toString().toLowerCase();
      return status == 'pending' || status == 'confirmed';
    }).length;

    final supportOpenCount = supportTickets.where((t) {
      final status = (t['status'] ?? '').toString().toLowerCase();
      return status == 'open' || status == 'pending' || status == 'received' || status == 'in_progress';
    }).length;

    final disputeOpenCount = disputes.where((d) {
      final status = (d['status'] ?? '').toString().toLowerCase();
      return status == 'open' || status == 'pending' || status == 'assigned';
    }).length;

    final payoutPendingCount = payouts.where((p) {
      final status = (p['status'] ?? '').toString().toLowerCase();
      return status == 'requested' || status == 'pending' || status == 'approved';
    }).length;

    final refundPendingCount = refunds.where((r) {
      final status = (r['status'] ?? '').toString().toLowerCase();
      return status == 'requested' || status == 'pending' || status == 'approved';
    }).length;

    final gdprPendingCount = gdprRequests.where((g) {
      final status = (g['status'] ?? '').toString().toLowerCase();
      return status == 'received' || status == 'pending' || status == 'identity-verified';
    }).length;

    double monthlyRevenue = 0.0;
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);

    if (transactions.isNotEmpty) {
      for (final tx in transactions) {
        final status = (tx['status'] ?? '').toString().toLowerCase();
        final type = (tx['type'] ?? '').toString().toLowerCase();
        if (status != 'success' && status != 'completed' && status != 'paid') continue;
        if (type != 'payment' && type != 'credit') continue;
        final createdAt = _toDateTime(tx['createdAt']);
        if (createdAt != null && createdAt.isBefore(startOfMonth)) continue;
        monthlyRevenue += _toDouble(tx['amount']);
      }
    } else {
      for (final booking in bookings) {
        final status = (booking['status'] ?? '').toString().toLowerCase();
        if (status != 'completed' && booking['paid'] != true) continue;
        final createdAt = _toDateTime(booking['createdAt']);
        if (createdAt != null && createdAt.isBefore(startOfMonth)) continue;
        monthlyRevenue += _toDouble(booking['price'] ?? booking['amount']);
      }
    }

    state = state.copyWith(
      pendingTrainerApplicationsCount: pendingTrainerApplicationsCount,
      activeUsersCount: activeUsersCount,
      activeTrainersCount: activeTrainersCount,
      openBookingsCount: openBookingsCount,
      supportOpenCount: supportOpenCount,
      disputeOpenCount: disputeOpenCount,
      payoutPendingCount: payoutPendingCount,
      refundPendingCount: refundPendingCount,
      gdprPendingCount: gdprPendingCount,
      monthlyRevenue: monthlyRevenue,
    );
  }

  void _recomputeRecentActivity() {
    final activity = <Map<String, String>>[];

    final pendingApplications = state.trainerApplications.where((a) {
      final status = (a['status'] ?? 'pending').toString().toLowerCase();
      return status == 'pending';
    }).length;
    if (pendingApplications > 0) {
      activity.add({
        'title': 'Trainer verification queue updated',
        'subtitle': '$pendingApplications pending applications',
        'time': 'Live',
      });
    }

    if (state.supportOpenCount > 0) {
      activity.add({
        'title': 'Support backlog requires review',
        'subtitle': '${state.supportOpenCount} open support tickets',
        'time': 'Live',
      });
    }

    if (state.disputeOpenCount > 0) {
      activity.add({
        'title': 'Disputes awaiting action',
        'subtitle': '${state.disputeOpenCount} unresolved dispute cases',
        'time': 'Live',
      });
    }

    if (state.payoutPendingCount > 0 || state.refundPendingCount > 0) {
      activity.add({
        'title': 'Finance approvals pending',
        'subtitle': '${state.payoutPendingCount} payouts and ${state.refundPendingCount} refunds pending',
        'time': 'Live',
      });
    }

    if (state.gdprPendingCount > 0) {
      activity.add({
        'title': 'GDPR queue requires verification',
        'subtitle': '${state.gdprPendingCount} GDPR requests in progress',
        'time': 'Live',
      });
    }

    if (state.auditLogs.isNotEmpty) {
      final log = state.auditLogs.first;
      activity.add({
        'title': 'Latest admin action: ${(log['action'] ?? 'update').toString()}',
        'subtitle': 'Actor ${(log['actorId'] ?? 'unknown').toString()}',
        'time': 'Now',
      });
    }

    if (activity.isEmpty) {
      activity.add({
        'title': 'Operations look healthy',
        'subtitle': 'No pending escalations right now',
        'time': 'Now',
      });
    }

    state = state.copyWith(recentActivity: activity.take(5).toList());
  }

  Future<void> _guardedAction({
    required Future<void> Function() run,
    required String action,
    required String targetId,
    Map<String, dynamic>? before,
    void Function()? onSuccess,
  }) async {
    if (state.isActionLoading) return;
    state = state.copyWith(isActionLoading: true);
    try {
      await run();
      await _writeAuditLog(action: action, targetId: targetId, before: before, after: {'result': 'success'}, status: 'success');
      onSuccess?.call();
    } catch (_) {
      await _writeAuditLog(action: action, targetId: targetId, before: before, after: {'result': 'failed'}, status: 'failed');
      SnackbarService.show('Action failed', 'Unable to complete this action. Please check connectivity and retry.');
    } finally {
      state = state.copyWith(isActionLoading: false);
    }
  }

  Future<void> _writeAuditLog({
    required String action,
    required String targetId,
    required String status,
    Map<String, dynamic>? before,
    Map<String, dynamic>? after,
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null || uid.isEmpty) return;
    final requestId = '${DateTime.now().millisecondsSinceEpoch}-${targetId.hashCode.abs()}';
    try {
      await _firestore.collection('auditLogs').add({
        'actorId': uid,
        'action': action,
        'targetId': targetId,
        'before': before,
        'after': after,
        'status': status,
        'requestId': requestId,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {}
  }

  DateTime? _toDateTime(dynamic raw) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    if (raw is String) return DateTime.tryParse(raw);
    return null;
  }

  double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }

  // Actions
  Future<void> suspendUser(String userId, String reason) async {
    if (userId.isEmpty) return;
    await _guardedAction(
      action: 'user.suspend',
      targetId: userId,
      before: state.users.firstWhere((u) => u['id'] == userId, orElse: () => {}),
      run: () async {
        await _firestore.collection('users').doc(userId).set({
          'accountStatus': 'suspended',
          'suspensionReason': reason,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      },
      onSuccess: () => SnackbarService.show('User suspended', 'Account has been suspended.'),
    );
  }

  Future<void> reactivateUser(String userId) async {
    if (userId.isEmpty) return;
    await _guardedAction(
      action: 'user.reactivate',
      targetId: userId,
      before: state.users.firstWhere((u) => u['id'] == userId, orElse: () => {}),
      run: () async {
        await _firestore.collection('users').doc(userId).set({
          'accountStatus': 'active',
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      },
      onSuccess: () => SnackbarService.show('User reactivated', 'Account access restored.'),
    );
  }

  Future<void> cancelBooking(String bookingId, String reason) async {
    if (bookingId.isEmpty) return;
    await _guardedAction(
      action: 'booking.cancel',
      targetId: bookingId,
      before: state.bookings.firstWhere((b) => b['id'] == bookingId, orElse: () => {}),
      run: () async {
        await _firestore.collection('bookings').doc(bookingId).set({
          'status': 'cancelled',
          'cancellationReason': reason,
          'cancelledAt': FieldValue.serverTimestamp(),
          'cancelledBy': FirebaseAuth.instance.currentUser?.uid,
        }, SetOptions(merge: true));
      },
      onSuccess: () => SnackbarService.show('Booking cancelled', 'Booking has been cancelled.'),
    );
  }

  Future<void> reassignBooking(String bookingId, String trainerId) async {
    if (bookingId.isEmpty || trainerId.isEmpty) return;
    state = state.copyWith(isActionLoading: true);
    try {
      await _firestore.collection('bookings').doc(bookingId).set({
        'trainerId': trainerId,
        'reassignedAt': FieldValue.serverTimestamp(),
        'reassignedBy': FirebaseAuth.instance.currentUser?.uid,
      }, SetOptions(merge: true));
      SnackbarService.show('Reassigned', 'Booking reassigned to trainer.');
    } catch (_) {
      SnackbarService.show('Error', 'Unable to reassign booking.');
    } finally {
      state = state.copyWith(isActionLoading: false);
    }
  }

  Future<void> approveTrainerApplication(String appId, String userId) async {
    if (appId.isEmpty || userId.isEmpty) return;
    await _guardedAction(
      action: 'trainer_application.approve',
      targetId: appId,
      before: state.trainerApplications.firstWhere((a) => a['id'] == appId, orElse: () => {}),
      run: () async {
        await _firestore.collection('trainerApplications').doc(appId).set({
          'status': 'approved',
          'reviewedAt': FieldValue.serverTimestamp(),
          'reviewedBy': FirebaseAuth.instance.currentUser?.uid,
        }, SetOptions(merge: true));
        await _firestore.collection('users').doc(userId).set({
          'role': 'trainer',
          'trainerApproved': true,
          'accountStatus': 'active',
        }, SetOptions(merge: true));
      },
      onSuccess: () => SnackbarService.show('Approved', 'Trainer application approved.'),
    );
  }

  Future<void> rejectTrainerApplication(String appId, String notes) async {
    if (appId.isEmpty) return;
    await _guardedAction(
      action: 'trainer_application.reject',
      targetId: appId,
      before: state.trainerApplications.firstWhere((a) => a['id'] == appId, orElse: () => {}),
      run: () async {
        await _firestore.collection('trainerApplications').doc(appId).set({
          'status': 'rejected',
          'rejectionNotes': notes,
          'reviewedAt': FieldValue.serverTimestamp(),
          'reviewedBy': FirebaseAuth.instance.currentUser?.uid,
        }, SetOptions(merge: true));
      },
      onSuccess: () => SnackbarService.show('Rejected', 'Trainer application rejected.'),
    );
  }

  Future<void> markPayoutAsPaid(String payoutId) async {
    if (payoutId.isEmpty) return;
    await _guardedAction(
      action: 'payout.paid',
      targetId: payoutId,
      before: state.payouts.firstWhere((p) => p['id'] == payoutId, orElse: () => {}),
      run: () async {
        await _firestore.collection('payouts').doc(payoutId).set({
          'status': 'paid',
          'paidAt': FieldValue.serverTimestamp(),
          'markedPaidBy': FirebaseAuth.instance.currentUser?.uid,
        }, SetOptions(merge: true));
      },
      onSuccess: () => SnackbarService.show('Marked paid', 'Payout marked as paid.'),
    );
  }

  Future<void> approvePayout(String payoutId) async {
    if (payoutId.isEmpty) return;
    await _guardedAction(
      action: 'payout.approve',
      targetId: payoutId,
      before: state.payouts.firstWhere((p) => p['id'] == payoutId, orElse: () => {}),
      run: () async {
        await _firestore.collection('payouts').doc(payoutId).set({
          'status': 'approved',
          'approvedAt': FieldValue.serverTimestamp(),
          'approvedBy': FirebaseAuth.instance.currentUser?.uid,
        }, SetOptions(merge: true));
      },
      onSuccess: () => SnackbarService.show('Approved', 'Payout approved successfully.'),
    );
  }

  Future<void> approveRefund(Map<String, dynamic> refund) async {
    final refundId = refund['id']?.toString() ?? '';
    if (refundId.isEmpty) return;
    await _guardedAction(
      action: 'refund.approve',
      targetId: refundId,
      before: refund,
      run: () async {
        await _firestore.collection('refunds').doc(refundId).set({
          'status': 'approved',
          'updatedBy': FirebaseAuth.instance.currentUser?.uid,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      },
      onSuccess: () => SnackbarService.show('Refund updated', 'Refund approved'),
    );
  }

  Future<void> rejectRefund(Map<String, dynamic> refund) async {
    final refundId = refund['id']?.toString() ?? '';
    if (refundId.isEmpty) return;
    await _guardedAction(
      action: 'refund.reject',
      targetId: refundId,
      before: refund,
      run: () async {
        await _firestore.collection('refunds').doc(refundId).set({
          'status': 'rejected',
          'updatedBy': FirebaseAuth.instance.currentUser?.uid,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      },
      onSuccess: () => SnackbarService.show('Refund updated', 'Refund rejected'),
    );
  }

  // Simple compatibility methods
  Future<void> loadBookings() async {}
  Future<void> loadTrainerApplications() async {}
  Future<void> loadAuditLogs() async {}
  Future<void> searchUsers() async {}

  void setSearchUsersQuery(String q) {
    state = state.copyWith(searchUsersQuery: q);
  }

  void setFilterUsersStatus(String status) {
    state = state.copyWith(filterUsersStatus: status);
  }

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
    AppRouter.go(Routes.LOGIN);
  }
}

final adminDashboardNotifierProvider = NotifierProvider<AdminDashboardNotifier, AdminDashboardState>(
  () => AdminDashboardNotifier(),
);
