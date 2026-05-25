import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class StreakDetailsController extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  int streak = 0;
  List<Map<String, dynamic>> streakHistory = [];

  StreamSubscription? _sub;

  StreakDetailsController() {
    _listenToStreakData();
  }

  void _listenToStreakData() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    _sub = _firestore.collection('users').doc(user.uid).snapshots().listen((doc) {
      if (!doc.exists) return;
      final data = doc.data() ?? const <String, dynamic>{};

      streak = (data['streak'] as num?)?.toInt() ?? 0;

      // Generate sample history for display
      _generateStreakHistory();
      notifyListeners();
    });
  }

  void _generateStreakHistory() {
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
    streakHistory = history;
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
