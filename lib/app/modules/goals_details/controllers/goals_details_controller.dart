import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class GoalsDetailsState {
  const GoalsDetailsState({this.goalsCount = 0, this.goals = const []});

  final int goalsCount;
  final List<Map<String, dynamic>> goals;

  GoalsDetailsState copyWith({int? goalsCount, List<Map<String, dynamic>>? goals}) {
    return GoalsDetailsState(
      goalsCount: goalsCount ?? this.goalsCount,
      goals: goals ?? this.goals,
    );
  }
}

final goalsDetailsControllerProvider =
    NotifierProvider<GoalsDetailsController, GoalsDetailsState>(
      GoalsDetailsController.new,
    );

class GoalsDetailsController extends Notifier<GoalsDetailsState> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _subscription;

  @override
  GoalsDetailsState build() {
    _listenToGoalsData();
    ref.onDispose(() {
      _subscription?.cancel();
    });
    return const GoalsDetailsState();
  }

  void _listenToGoalsData() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    _subscription = _firestore
        .collection('users')
        .doc(user.uid)
        .snapshots()
        .listen((doc) {
          if (!doc.exists) return;
          final data = doc.data() ?? const <String, dynamic>{};

          final count = (data['goalsCount'] as num?)?.toInt() ?? 0;
          final goals = _buildSampleGoals(count);
          state = state.copyWith(goalsCount: count, goals: goals);
        });
  }

  List<Map<String, dynamic>> _buildSampleGoals(int count) {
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

    if (count <= 0) return const [];
    return sampleGoals.take(count).toList();
  }
}
