import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class GoalsDetailsController extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  int goalsCount = 0;
  List<Map<String, dynamic>> goals = [];

  StreamSubscription? _sub;

  GoalsDetailsController() {
    _listenToGoalsData();
  }

  void _listenToGoalsData() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    _sub = _firestore.collection('users').doc(user.uid).snapshots().listen((doc) {
      if (!doc.exists) return;
      final data = doc.data() ?? const <String, dynamic>{};

      goalsCount = (data['goalsCount'] as num?)?.toInt() ?? 0;

      // Generate sample goals for display
      _generateSampleGoals();
      notifyListeners();
    });
  }

  void _generateSampleGoals() {
    final sampleGoals = <Map<String, dynamic>>[
      {
        'title': 'Build Upper Body Strength',
        'description': 'Focus on chest, shoulders, and arms',
        'progress': 65,
        'completed': false,
        'icon': '💪',
      },
      {
        'title': 'Improve Flexibility',
        'description': 'Daily yoga and stretching sessions',
        'progress': 40,
        'completed': false,
        'icon': '🧘',
      },
      {
        'title': 'Run 5K in 25 mins',
        'description': 'Cardio endurance goal',
        'progress': 75,
        'completed': false,
        'icon': '🏃',
      },
      {
        'title': 'Lose 5 lbs',
        'description': 'Achieve fitness milestone',
        'progress': 50,
        'completed': false,
        'icon': '⚖️',
      },
      {
        'title': 'Perfect Your Form',
        'description': 'Master proper lifting technique',
        'progress': 85,
        'completed': false,
        'icon': '✨',
      },
    ];

    // Only show first goalsCount items or all if count is greater
    if (goalsCount > 0) {
      goals = sampleGoals.take(goalsCount).toList();
    } else {
      goals = [];
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
