import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class StreakDetailsState {
  const StreakDetailsState({this.streak = 0, this.streakHistory = const []});

  final int streak;
  final List<Map<String, dynamic>> streakHistory;

  StreakDetailsState copyWith({
    int? streak,
    List<Map<String, dynamic>>? streakHistory,
  }) {
    return StreakDetailsState(
      streak: streak ?? this.streak,
      streakHistory: streakHistory ?? this.streakHistory,
    );
  }
}

final streakDetailsControllerProvider =
    NotifierProvider<StreakDetailsController, StreakDetailsState>(
      StreakDetailsController.new,
    );

class StreakDetailsController extends Notifier<StreakDetailsState> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _subscription;

  @override
  StreakDetailsState build() {
    _listenToStreakData();
    ref.onDispose(() {
      _subscription?.cancel();
    });
    return const StreakDetailsState();
  }

  void _listenToStreakData() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    _subscription = _firestore
        .collection('users')
        .doc(user.uid)
        .snapshots()
        .listen((doc) {
          if (!doc.exists) return;
          final data = doc.data() ?? const <String, dynamic>{};

          final count = (data['streak'] as num?)?.toInt() ?? 0;
          final history = _buildStreakHistory(count);
          state = state.copyWith(streak: count, streakHistory: history);
        });
  }

  List<Map<String, dynamic>> _buildStreakHistory(int streak) {
    final history = <Map<String, dynamic>>[];
    for (int i = 0; i < streak; i++) {
      final daysAgo = streak - 1 - i;
      final date = DateTime.now().subtract(Duration(days: daysAgo));
      history.add({
        'date': date,
        'day': date.toString().split(' ')[0],
        'dayOfWeek':
            ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][date.weekday - 1],
        'completed': true,
      });
    }
    return history;
  }
}
