import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class StreakDetailsState {
  final int streak;
  final List<Map<String, dynamic>> streakHistory;

  StreakDetailsState({
    this.streak = 0,
    this.streakHistory = const [],
  });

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

class StreakDetailsController extends Notifier<StreakDetailsState> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  StreamSubscription? _streakSub;

  @override
  StreakDetailsState build() {
    _listenToStreakData();
    ref.onDispose(() => _streakSub?.cancel());
    return StreakDetailsState();
  }

  void _listenToStreakData() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    _streakSub = _firestore.collection('users').doc(user.uid).snapshots().listen((doc) {
      if (!doc.exists) return;
      final data = doc.data() ?? const <String, dynamic>{};

      final streakValue = (data['streak'] as num?)?.toInt() ?? 0;
      
      state = state.copyWith(
        streak: streakValue,
        streakHistory: _generateStreakHistory(streakValue),
      );
    });
  }

  List<Map<String, dynamic>> _generateStreakHistory(int streak) {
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

final streakDetailsControllerProvider = NotifierProvider<StreakDetailsController, StreakDetailsState>(
  StreakDetailsController.new,
);
