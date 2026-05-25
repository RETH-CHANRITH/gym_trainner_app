import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:gym_trainer/app/utils/app_scaffold_messenger.dart';

import '../../../routes/app_pages.dart';

class AdminDashboardController extends ChangeNotifier {
  AdminDashboardController({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance {
    final user = FirebaseAuth.instance.currentUser;
    final name = user?.displayName?.trim();
    if (name != null && name.isNotEmpty) {
      displayName = name;
    }
    _listenCollections();
  }

  final FirebaseFirestore _firestore;
  String displayName = 'Admin';
  bool isLoading = true;
  bool isActionLoading = false;
  int selectedPanel = 0;
  int currentTab = 0;

  void changeTab(int index) { currentTab = index; notifyListeners(); }

  /// Update search query and notify listeners (UI-friendly setter)
  void setSearchUsersQuery(String q) {
    searchUsersQuery = q;
    notifyListeners();
  }

  /// Update users status filter and notify listeners
  void setFilterUsersStatus(String status) {
    filterUsersStatus = status;
    notifyListeners();
  }

  List<Map<String, dynamic>> trainerApplications = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> users = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> bookings = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> transactions = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> supportTickets = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> disputes = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> refunds = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> payouts = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> gdprRequests = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> auditLogs = <Map<String, dynamic>>[];

  int activeTrainersCount = 0;
  int pendingTrainerApplicationsCount = 0;
  int activeUsersCount = 0;
  int openBookingsCount = 0;
  int supportOpenCount = 0;
  int disputeOpenCount = 0;
  int payoutPendingCount = 0;
  int refundPendingCount = 0;
  int gdprPendingCount = 0;
  double monthlyRevenue = 0.0;

  List<Map<String, String>> recentActivity = <Map<String, String>>[];

  // ─── FILTER/SEARCH STATE ──────────────────────────────────────────────────
  String searchUsersQuery = '';
  String filterUsersStatus = 'active'; // 'active', 'suspended', 'pending'
  String sortUsersBy = 'createdAt'; // 'createdAt', 'name', 'email'
  String filterBookingsStatus = 'pending';
  String filterBookingsTrainerId = '';
  DateTime? filterBookingsDateFrom;
  DateTime? filterBookingsDateTo;

  final _subscriptions = <StreamSubscription<dynamic>>[];
  static const int _dashboardCollectionLimit = 120;
  Timer? _kpiRecomputeDebounce;
  Timer? _activityRecomputeDebounce;

  // lifecycle handled via constructor and dispose()

  void _listenCollections() {
    _subscriptions.add(
      _firestore
          .collection('trainerApplications')
          .limit(_dashboardCollectionLimit)
          .snapshots()
          .listen((snap) {
            trainerApplications = snap.docs.map((doc) {
                final data = doc.data();
                return {'id': doc.id, ...data};
              }).toList();
            _scheduleRecentActivityRecompute();
            notifyListeners();
          }, onError: (_) {}),
    );

    _subscriptions.add(
      _firestore
          .collection('users')
          .limit(_dashboardCollectionLimit)
          .snapshots()
          .listen((snap) {
            users = snap.docs.map((doc) {
                final data = doc.data();
                return {'id': doc.id, ...data};
              }).toList();
            _scheduleKpiRecompute();
            notifyListeners();
          }, onError: (_) {}),
    );

    _subscriptions.add(
      _firestore
          .collection('bookings')
          .limit(_dashboardCollectionLimit)
          .snapshots()
          .listen((snap) {
            bookings = snap.docs.map((doc) {
                final data = doc.data();
                return {'id': doc.id, ...data};
              }).toList();
            _scheduleKpiRecompute();
            _scheduleRecentActivityRecompute();
            notifyListeners();
          }, onError: (_) {}),
    );

    _subscriptions.add(
      _firestore
          .collection('transactions')
          .limit(_dashboardCollectionLimit)
          .snapshots()
          .listen((snap) {
            transactions = snap.docs.map((doc) {
                final data = doc.data();
                return {'id': doc.id, ...data};
              }).toList();
            _scheduleKpiRecompute();
            notifyListeners();
          }, onError: (_) {}),
    );

    _subscriptions.add(
      _firestore
          .collection('supportTickets')
          .limit(_dashboardCollectionLimit)
          .snapshots()
          .listen((snap) {
            supportTickets = snap.docs.map((doc) {
                final data = doc.data();
                return {'id': doc.id, ...data};
              }).toList();
            _scheduleKpiRecompute();
            _scheduleRecentActivityRecompute();
            notifyListeners();
          }, onError: (_) {}),
    );

    _subscriptions.add(
      _firestore
          .collection('disputes')
          .limit(_dashboardCollectionLimit)
          .snapshots()
          .listen((snap) {
            disputes = snap.docs.map((doc) {
                final data = doc.data();
                return {'id': doc.id, ...data};
              }).toList();
            _scheduleKpiRecompute();
            _scheduleRecentActivityRecompute();
            notifyListeners();
          }, onError: (_) {}),
    );

    _subscriptions.add(
      _firestore
          .collection('refunds')
          .limit(_dashboardCollectionLimit)
          .snapshots()
          .listen((snap) {
            refunds = snap.docs.map((doc) {
                final data = doc.data();
                return {'id': doc.id, ...data};
              }).toList();
            _scheduleKpiRecompute();
            notifyListeners();
          }, onError: (_) {}),
    );

    _subscriptions.add(
      _firestore
          .collection('payouts')
          .limit(_dashboardCollectionLimit)
          .snapshots()
          .listen((snap) {
            payouts = snap.docs.map((doc) {
                final data = doc.data();
                return {'id': doc.id, ...data};
              }).toList();
            _scheduleKpiRecompute();
            notifyListeners();
          }, onError: (_) {}),
    );

    _subscriptions.add(
      _firestore
          .collection('gdprRequests')
          .limit(_dashboardCollectionLimit)
          .snapshots()
          .listen((snap) {
            gdprRequests = snap.docs.map((doc) {
                final data = doc.data();
                return {'id': doc.id, ...data};
              }).toList();
            _scheduleKpiRecompute();
            notifyListeners();
          }, onError: (_) {}),
    );

    _subscriptions.add(
      _firestore
          .collection('auditLogs')
          .orderBy('createdAt', descending: true)
          .limit(120)
          .snapshots()
          .listen((snap) {
            auditLogs = snap.docs.map((doc) {
                final data = doc.data();
                return {'id': doc.id, ...data};
              }).toList();
            _scheduleRecentActivityRecompute();
            notifyListeners();
          }, onError: (_) {}),
    );

    Future<void>.delayed(const Duration(milliseconds: 700), () {
      isLoading = false;
      notifyListeners();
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
    pendingTrainerApplicationsCount =
        trainerApplications.where((a) {
          final status = (a['status'] ?? 'pending').toString().toLowerCase();
          return status == 'pending';
        }).length;

    activeUsersCount =
        users.where((u) {
          final role = (u['role'] ?? 'user').toString().toLowerCase();
          final status =
              (u['accountStatus'] ?? 'active').toString().toLowerCase();
          return role == 'user' && status != 'suspended';
        }).length;

    activeTrainersCount =
        users.where((u) {
          final role = (u['role'] ?? '').toString().toLowerCase();
          final status =
              (u['accountStatus'] ?? 'active').toString().toLowerCase();
          return role == 'trainer' && status != 'suspended';
        }).length;

    openBookingsCount =
        bookings.where((b) {
          final status = (b['status'] ?? '').toString().toLowerCase();
          return status == 'pending' || status == 'confirmed';
        }).length;

    supportOpenCount =
        supportTickets.where((t) {
          final status = (t['status'] ?? '').toString().toLowerCase();
          return status == 'open' ||
              status == 'pending' ||
              status == 'received' ||
              status == 'in_progress';
        }).length;

    disputeOpenCount =
        disputes.where((d) {
          final status = (d['status'] ?? '').toString().toLowerCase();
          return status == 'open' ||
              status == 'pending' ||
              status == 'assigned';
        }).length;

    payoutPendingCount =
        payouts.where((p) {
          final status = (p['status'] ?? '').toString().toLowerCase();
          return status == 'requested' ||
              status == 'pending' ||
              status == 'approved';
        }).length;

    refundPendingCount =
        refunds.where((r) {
          final status = (r['status'] ?? '').toString().toLowerCase();
          return status == 'requested' ||
              status == 'pending' ||
              status == 'approved';
        }).length;

    gdprPendingCount =
        gdprRequests.where((g) {
          final status = (g['status'] ?? '').toString().toLowerCase();
          return status == 'received' ||
              status == 'pending' ||
              status == 'identity-verified';
        }).length;

    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    var revenue = 0.0;

    if (transactions.isNotEmpty) {
      for (final tx in transactions) {
        final status = (tx['status'] ?? '').toString().toLowerCase();
        final type = (tx['type'] ?? '').toString().toLowerCase();
        if (status != 'success' && status != 'completed' && status != 'paid') {
          continue;
        }
        if (type != 'payment' && type != 'credit') continue;

        final createdAt = _toDateTime(tx['createdAt']);
        if (createdAt != null && createdAt.isBefore(startOfMonth)) continue;

        revenue += _toDouble(tx['amount']);
      }
    } else {
      for (final booking in bookings) {
        final status = (booking['status'] ?? '').toString().toLowerCase();
        if (status != 'completed' && booking['paid'] != true) continue;

        final createdAt = _toDateTime(booking['createdAt']);
        if (createdAt != null && createdAt.isBefore(startOfMonth)) continue;

        revenue += _toDouble(booking['price'] ?? booking['amount']);
      }
    }
    monthlyRevenue = revenue;
    notifyListeners();
  }

  void _recomputeRecentActivity() {
    final activity = <Map<String, String>>[];

    final pendingApplications =
        trainerApplications.where((a) {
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

    if (supportOpenCount > 0) {
      activity.add({
        'title': 'Support backlog requires review',
        'subtitle': '${supportOpenCount} open support tickets',
        'time': 'Live',
      });
    }

    if (disputeOpenCount > 0) {
      activity.add({
        'title': 'Disputes awaiting action',
        'subtitle': '${disputeOpenCount} unresolved dispute cases',
        'time': 'Live',
      });
    }

    if (payoutPendingCount > 0 || refundPendingCount > 0) {
      activity.add({
        'title': 'Finance approvals pending',
        'subtitle':
            '${payoutPendingCount} payouts and ${refundPendingCount} refunds pending',
        'time': 'Live',
      });
    }

    if (gdprPendingCount > 0) {
      activity.add({
        'title': 'GDPR queue requires verification',
        'subtitle': '${gdprPendingCount} GDPR requests in progress',
        'time': 'Live',
      });
    }

    if (auditLogs.isNotEmpty) {
      final log = auditLogs.first;
      activity.add({
        'title':
            'Latest admin action: ${(log['action'] ?? 'update').toString()}',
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

    recentActivity = activity.take(5).toList();
    notifyListeners();
  }

  Future<void> resolveSupportTicket(Map<String, dynamic> ticket) async {
    final ticketId = ticket['id']?.toString();
    if (ticketId == null || ticketId.isEmpty) return;

    await _guardedAction(
      action: 'support.resolve',
      targetId: ticketId,
      before: ticket,
      run: () async {
        await _firestore.collection('supportTickets').doc(ticketId).set({
          'status': 'resolved',
          'resolvedAt': FieldValue.serverTimestamp(),
          'resolvedBy': FirebaseAuth.instance.currentUser?.uid,
        }, SetOptions(merge: true));
      },
      onSuccess: () {
        showAppSnackBar('Ticket resolved', 'Support ticket marked as resolved.');
      },
    );
  }

  Future<void> markSupportInProgress(Map<String, dynamic> ticket) async {
    final ticketId = ticket['id']?.toString();
    if (ticketId == null || ticketId.isEmpty) return;

    await _guardedAction(
      action: 'support.in_progress',
      targetId: ticketId,
      before: ticket,
      run: () async {
        await _firestore.collection('supportTickets').doc(ticketId).set({
          'status': 'in_progress',
          'updatedAt': FieldValue.serverTimestamp(),
          'updatedBy': FirebaseAuth.instance.currentUser?.uid,
        }, SetOptions(merge: true));
      },
      onSuccess: () {
        showAppSnackBar('Ticket updated', 'Support ticket moved to in-progress.');
      },
    );
  }

  Future<void> assignDisputeToSelf(Map<String, dynamic> dispute) async {
    final disputeId = dispute['id']?.toString();
    if (disputeId == null || disputeId.isEmpty) return;

    await _guardedAction(
      action: 'dispute.assign_self',
      targetId: disputeId,
      before: dispute,
      run: () async {
        await _firestore.collection('disputes').doc(disputeId).set({
          'status': 'assigned',
          'assignedTo': FirebaseAuth.instance.currentUser?.uid,
          'assignedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      },
      onSuccess: () {
        showAppSnackBar('Dispute assigned', 'Dispute assigned to your queue.');
      },
    );
  }

  Future<void> resolveDispute(Map<String, dynamic> dispute) async {
    final disputeId = dispute['id']?.toString();
    if (disputeId == null || disputeId.isEmpty) return;

    await _guardedAction(
      action: 'dispute.resolve',
      targetId: disputeId,
      before: dispute,
      run: () async {
        await _firestore.collection('disputes').doc(disputeId).set({
          'status': 'resolved',
          'resolvedBy': FirebaseAuth.instance.currentUser?.uid,
          'resolvedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      },
      onSuccess: () {
        showAppSnackBar('Dispute resolved', 'Dispute marked as resolved.');
      },
    );
  }

  Future<void> approveRefund(Map<String, dynamic> refund) async {
    await _setRefundStatus(refund, 'approved', 'Refund approved');
  }

  Future<void> rejectRefund(Map<String, dynamic> refund) async {
    await _setRefundStatus(refund, 'rejected', 'Refund rejected');
  }

  Future<void> processRefund(Map<String, dynamic> refund) async {
    await _setRefundStatus(refund, 'processed', 'Refund processed');
  }

  Future<void> _setRefundStatus(
    Map<String, dynamic> refund,
    String status,
    String message,
  ) async {
    final refundId = refund['id']?.toString();
    if (refundId == null || refundId.isEmpty) return;

    await _guardedAction(
      action: 'refund.$status',
      targetId: refundId,
      before: refund,
      run: () async {
        await _firestore.collection('refunds').doc(refundId).set({
          'status': status,
          'updatedBy': FirebaseAuth.instance.currentUser?.uid,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      },
      onSuccess: () {
        showAppSnackBar('Refund updated', message);
      },
    );
  }

  Future<void> rejectPayout(Map<String, dynamic> payout) async {
    await _setPayoutStatus(payout, 'rejected', 'Payout rejected');
  }

  /// Set user suspension status - used by the inline suspend button
  Future<void> setUserSuspended(Map<String, dynamic> user, bool suspend) async {
    final userId = user['id']?.toString();
    if (userId == null || userId.isEmpty) return;

    await _guardedAction(
      action: suspend ? 'user.suspend' : 'user.reactivate',
      targetId: userId,
      before: user,
      run: () async {
        await _firestore.collection('users').doc(userId).set({
          'accountStatus': suspend ? 'suspended' : 'active',
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      },
      onSuccess: () {
        showAppSnackBar(
          suspend ? 'User suspended' : 'User reactivated',
          suspend ? 'Account has been suspended.' : 'Account access restored successfully.',
        );
      },
    );
  }

  Future<void> markPayoutPaid(Map<String, dynamic> payout) async {
    await _setPayoutStatus(payout, 'paid', 'Payout marked as paid');
  }

  Future<void> _setPayoutStatus(
    Map<String, dynamic> payout,
    String status,
    String message,
  ) async {
    final payoutId = payout['id']?.toString();
    if (payoutId == null || payoutId.isEmpty) return;

    await _guardedAction(
      action: 'payout.$status',
      targetId: payoutId,
      before: payout,
      run: () async {
        await _firestore.collection('payouts').doc(payoutId).set({
          'status': status,
          'updatedBy': FirebaseAuth.instance.currentUser?.uid,
          'updatedAt': FieldValue.serverTimestamp(),
          if (status == 'paid') 'paidAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      },
      onSuccess: () {
        showAppSnackBar('Payout updated', message);
      },
    );
  }

  Future<void> verifyGdprIdentity(Map<String, dynamic> request) async {
    await _setGdprStatus(
      request,
      'identity-verified',
      'GDPR identity verification completed.',
    );
  }

  Future<void> completeGdprRequest(Map<String, dynamic> request) async {
    await _setGdprStatus(request, 'completed', 'GDPR request marked complete.');
  }

  Future<void> _setGdprStatus(
    Map<String, dynamic> request,
    String status,
    String message,
  ) async {
    final requestId = request['id']?.toString();
    if (requestId == null || requestId.isEmpty) return;

    await _guardedAction(
      action: 'gdpr.$status',
      targetId: requestId,
      before: request,
      run: () async {
        await _firestore.collection('gdprRequests').doc(requestId).set({
          'status': status,
          'updatedBy': FirebaseAuth.instance.currentUser?.uid,
          'updatedAt': FieldValue.serverTimestamp(),
          if (status == 'completed')
            'completedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      },
      onSuccess: () {
        showAppSnackBar('GDPR request updated', message);
      },
    );
  }

  Future<void> _guardedAction({
    required Future<void> Function() run,
    required String action,
    required String targetId,
    Map<String, dynamic>? before,
    void Function()? onSuccess,
  }) async {
    if (isActionLoading) return;
    isActionLoading = true;
    notifyListeners();
    try {
      await run();
      await _writeAuditLog(
        action: action,
        targetId: targetId,
        before: before,
        after: {'result': 'success'},
        status: 'success',
      );
      onSuccess?.call();
    } catch (_) {
      await _writeAuditLog(
        action: action,
        targetId: targetId,
        before: before,
        after: {'result': 'failed'},
        status: 'failed',
      );
      showAppSnackBar(
        'Action failed',
        'Unable to complete this action. Please check connectivity and retry.',
      );
    } finally {
      isActionLoading = false;
      notifyListeners();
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
    final requestId =
        '${DateTime.now().millisecondsSinceEpoch}-${targetId.hashCode.abs()}';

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
    } catch (_) {
      // Keep user flow responsive if audit write fails.
    }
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

  // ─── WRAPPER METHODS FOR TAB COMPATIBILITY ────────────────────────────────

  /// Suspend a user by their ID
  Future<void> suspendUser(String userId, String reason) async {
    if (userId.isEmpty) return;

    isActionLoading = true;
    notifyListeners();
    try {
      final userList = users.where((u) => u['id'] == userId).toList();
      if (userList.isEmpty) return;

      final user = userList.first;
      await _guardedAction(
        action: 'user.suspend',
        targetId: userId,
        before: user,
        run: () async {
          await _firestore.collection('users').doc(userId).set({
            'accountStatus': 'suspended',
            'suspensionReason': reason,
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        },
        onSuccess: () {
            showAppSnackBar('User suspended', 'Account has been suspended.');
          },
      );
    } finally {
      isActionLoading = false;
      notifyListeners();
    }
  }

  /// Reactivate a user by their ID
  Future<void> reactivateUser(String userId) async {
    if (userId.isEmpty) return;

    isActionLoading = true;
    notifyListeners();
    try {
      final userList = users.where((u) => u['id'] == userId).toList();
      if (userList.isEmpty) return;

      final user = userList.first;
      await _guardedAction(
        action: 'user.reactivate',
        targetId: userId,
        before: user,
        run: () async {
          await _firestore.collection('users').doc(userId).set({
            'accountStatus': 'active',
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        },
        onSuccess: () {
          showAppSnackBar('User reactivated', 'Account access restored.');
        },
      );
    } finally {
      isActionLoading = false;
      notifyListeners();
    }
  }

  /// Load bookings (real-time listeners handle this)
  Future<void> loadBookings() async {
    // Real-time listeners in _listenCollections() handle loading
  }

  /// Cancel a booking by its ID
  Future<void> cancelBooking(String bookingId, String reason) async {
    if (bookingId.isEmpty) return;

    isActionLoading = true;
    notifyListeners();
    try {
      final bookingList = bookings.where((b) => b['id'] == bookingId).toList();
      if (bookingList.isEmpty) return;

      final booking = bookingList.first;
      await _guardedAction(
        action: 'booking.cancel',
        targetId: bookingId,
        before: booking,
        run: () async {
          await _firestore.collection('bookings').doc(bookingId).set({
            'status': 'cancelled',
            'cancellationReason': reason,
            'cancelledAt': FieldValue.serverTimestamp(),
            'cancelledBy': FirebaseAuth.instance.currentUser?.uid,
          }, SetOptions(merge: true));
        },
        onSuccess: () {
          showAppSnackBar('Booking cancelled', 'Booking has been cancelled.');
        },
      );
    } finally {
      isActionLoading = false;
      notifyListeners();
    }
  }

  /// Reassign a booking to a different trainer
  Future<void> reassignBooking(String bookingId, String trainerId) async {
    if (bookingId.isEmpty || trainerId.isEmpty) return;

    isActionLoading = true;
    notifyListeners();
    try {
      await _firestore.collection('bookings').doc(bookingId).set({
        'trainerId': trainerId,
        'reassignedAt': FieldValue.serverTimestamp(),
        'reassignedBy': FirebaseAuth.instance.currentUser?.uid,
      }, SetOptions(merge: true));
      showAppSnackBar('Reassigned', 'Booking reassigned to trainer.');
    } catch (_) {
      showAppSnackBar('Error', 'Unable to reassign booking.');
    } finally {
      isActionLoading = false;
      notifyListeners();
    }
  }

  /// Load trainer applications (real-time listeners handle this)
  Future<void> loadTrainerApplications() async {
    // Real-time listeners in _listenCollections() handle loading
  }

  /// Approve a trainer application by its ID
  Future<void> approveTrainerApplication(String appId, String userId) async {
    if (appId.isEmpty || userId.isEmpty) return;

    isActionLoading = true;
    notifyListeners();
    try {
      final appList =
          trainerApplications.where((a) => a['id'] == appId).toList();
      if (appList.isEmpty) return;

      final app = appList.first;
      await _guardedAction(
        action: 'trainer_application.approve',
        targetId: appId,
        before: app,
        run: () async {
          // Update application status
          await _firestore.collection('trainerApplications').doc(appId).set({
            'status': 'approved',
            'reviewedAt': FieldValue.serverTimestamp(),
            'reviewedBy': FirebaseAuth.instance.currentUser?.uid,
          }, SetOptions(merge: true));

          // Promote user to trainer role
          await _firestore.collection('users').doc(userId).set({
            'role': 'trainer',
            'trainerApproved': true,
            'accountStatus': 'active',
          }, SetOptions(merge: true));
        },
        onSuccess: () {
          showAppSnackBar('Approved', 'Trainer application approved.');
        },
      );
    } finally {
      isActionLoading = false;
      notifyListeners();
    }
  }

  /// Reject a trainer application by its ID
  Future<void> rejectTrainerApplication(String appId, String notes) async {
    if (appId.isEmpty) return;

    isActionLoading = true;
    notifyListeners();
    try {
      final appList =
          trainerApplications.where((a) => a['id'] == appId).toList();
      if (appList.isEmpty) return;

      final app = appList.first;
      await _guardedAction(
        action: 'trainer_application.reject',
        targetId: appId,
        before: app,
        run: () async {
          await _firestore.collection('trainerApplications').doc(appId).set({
            'status': 'rejected',
            'rejectionNotes': notes,
            'reviewedAt': FieldValue.serverTimestamp(),
            'reviewedBy': FirebaseAuth.instance.currentUser?.uid,
          }, SetOptions(merge: true));
        },
        onSuccess: () {
          showAppSnackBar('Rejected', 'Trainer application rejected.');
        },
      );
    } finally {
      isActionLoading = false;
      notifyListeners();
    }
  }

  /// Mark a payout as paid by its ID
  Future<void> markPayoutAsPaid(String payoutId) async {
    if (payoutId.isEmpty) return;

    isActionLoading = true;
    notifyListeners();
    try {
      await _firestore.collection('payouts').doc(payoutId).set({
        'status': 'paid',
        'paidAt': FieldValue.serverTimestamp(),
        'markedPaidBy': FirebaseAuth.instance.currentUser?.uid,
      }, SetOptions(merge: true));
      showAppSnackBar('Marked paid', 'Payout marked as paid.');
    } catch (_) {
      showAppSnackBar('Error', 'Unable to mark payout as paid.');
    } finally {
      isActionLoading = false;
      notifyListeners();
    }
  }

  /// Load audit logs (real-time listeners handle this)
  Future<void> loadAuditLogs() async {
    // Real-time listeners in _listenCollections() handle loading
  }

  /// Search users by query (search filtering done in memories instead)
  Future<void> searchUsers() async {
    // The actual search filtering is done in the users_tab UI
    // This method exists for tab compatibility
  }

  /// Approve a payout
  Future<void> approvePayout(String payoutId) async {
    if (payoutId.isEmpty) return;

    isActionLoading = true;
    notifyListeners();
    try {
      final payoutList = payouts.where((p) => p['id'] == payoutId).toList();
      if (payoutList.isEmpty) return;

      await _firestore.collection('payouts').doc(payoutId).set({
        'status': 'approved',
        'approvedAt': FieldValue.serverTimestamp(),
        'approvedBy': FirebaseAuth.instance.currentUser?.uid,
      }, SetOptions(merge: true));
      showAppSnackBar('Approved', 'Payout approved successfully.');
    } catch (_) {
      showAppSnackBar('Error', 'Unable to approve payout.');
    } finally {
      isActionLoading = false;
      notifyListeners();
    }
  }

  // ─── ALIASES FOR COMPATIBILITY ────────────────────────────────────────────
  bool get loadingUsers => isActionLoading;
  bool get loadingApplications => isActionLoading;
  bool get actionLoading => isActionLoading;
  bool get loadingBookings => isActionLoading;
  bool get loadingFinance => isActionLoading;

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
    navigateToNamedAndRemoveAll(Routes.LOGIN);
  }
}
