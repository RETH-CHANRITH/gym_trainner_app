import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:gym_trainer/app/utils/app_scaffold_messenger.dart';
import 'package:flutter/material.dart';

class TrainerDetailsController extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String trainerName = 'Trainer';
  String specialty = '';
  double rating = 0.0;
  int reviewCount = 0;
  int pricePerHour = 0;
  int sessions = 0;
  int portrait = 10;
  String imageUrl = '';
  bool isAvailable = false;
  String trainerId = '';
  String bio = '';
  List<String> specializations = <String>[];
  List<String> languages = <String>[];
  List<String> sessionLocations = <String>[];
  Map<String, Map<String, dynamic>> availability = <String, Map<String, dynamic>>{};
  List<Map<String, dynamic>> recentPosts = <Map<String, dynamic>>[];

  final _subs = <StreamSubscription<dynamic>>[];

  TrainerDetailsController() {
    final ctx = appNavigatorKey.currentContext;
    final args = ctx != null ? ModalRoute.of(ctx)?.settings.arguments as Map<String, dynamic>? : null;
    if (args != null) {
      trainerName = args['name'] as String? ?? 'Trainer';
      specialty = args['specialty'] as String? ?? '';
      rating = (args['rating'] as num?)?.toDouble() ?? 0.0;
      // search screen uses 'sessions', home screen uses 'reviews'
      reviewCount = (args['sessions'] as int?) ?? (args['reviews'] as int?) ?? 0;
      pricePerHour = (args['pricePerHour'] as int?) ?? (args['price'] as int?) ?? 0;
      sessions = (args['sessions'] as int?) ?? 0;
      portrait = (args['portrait'] as int?) ?? 32;
      imageUrl = args['image'] as String? ?? '';
      isAvailable = args['isAvailable'] as bool? ?? false;
      trainerId = (args['trainerId'] ?? args['id'] ?? '').toString();
      bio = (args['bio'] ?? '').toString();

      final rawSpecs = args['specializations'];
      if (rawSpecs is List) {
        specializations = rawSpecs.map((e) => e.toString()).toList();
      }
      final rawLanguages = args['languages'];
      if (rawLanguages is List) {
        languages = rawLanguages.map((e) => e.toString()).toList();
      }
      final rawLocations = args['sessionLocations'];
      if (rawLocations is List) {
        sessionLocations = rawLocations.map((e) => e.toString()).toList();
      }

      final rawAvailability = args['availability'];
      if (rawAvailability is Map) {
        availability = rawAvailability.map((k, v) {
          final value = v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};
          return MapEntry(k.toString(), value);
        });
      }
    }

    _listenRealtimeDetails();
  }

  @override
  void dispose() {
    for (final sub in _subs) {
      sub.cancel();
    }
    super.dispose();
  }

  void _listenRealtimeDetails() {
    final uid = trainerId.trim();
    if (uid.isNotEmpty) {
      _subs.add(
        _firestore.collection('trainerProfiles').doc(uid).snapshots().listen(
          (doc) {
            if (!doc.exists) return;
            final data = doc.data() ?? const <String, dynamic>{};
            _applyProfileData(data);
            notifyListeners();
          },
          onError: (_) {},
        ),
      );

      _subs.add(
        _firestore.collection('users').doc(uid).snapshots().listen((doc) {
          if (!doc.exists) return;
          final data = doc.data() ?? const <String, dynamic>{};
          final name =
              (data['name'] ?? data['fullName'] ?? data['displayName'] ?? '').toString().trim();
          if (name.isNotEmpty) trainerName = name;
          final photo = (data['photoUrl'] ?? '').toString().trim();
          if (photo.isNotEmpty) imageUrl = photo;
          final ratingValue = data['rating'];
          if (ratingValue is num) rating = ratingValue.toDouble();
          final reviewsValue = data['reviewsCount'];
          if (reviewsValue is num) reviewCount = reviewsValue.toInt();
          notifyListeners();
        }, onError: (_) {}),
      );

      _subs.add(
        _firestore
            .collection('trainerPosts')
            .where('trainerId', isEqualTo: uid)
            .where('isActive', isEqualTo: true)
            .limit(30)
            .snapshots()
            .listen((snap) {
              final mapped = snap.docs
                .map((d) => {'id': d.id, ...d.data()})
                .toList(growable: false)
                ..sort((a, b) => _toEpochMs(b['createdAt'] ?? b['createdAtClient']).compareTo(_toEpochMs(a['createdAt'] ?? a['createdAtClient'])));
              recentPosts = mapped.take(6).toList();
              notifyListeners();
            }, onError: (_) {}),
      );
      return;
    }

    final name = trainerName.trim();
    if (name.isEmpty) return;
    _subs.add(
      _firestore
          .collection('trainerPosts')
          .where('trainerName', isEqualTo: name)
          .where('isActive', isEqualTo: true)
          .limit(30)
          .snapshots()
          .listen((snap) {
            final mapped = snap.docs
              .map((d) => {'id': d.id, ...d.data()})
              .toList(growable: false)
              ..sort((a, b) => _toEpochMs(b['createdAt'] ?? b['createdAtClient']).compareTo(_toEpochMs(a['createdAt'] ?? a['createdAtClient'])));
            recentPosts = mapped.take(6).toList();
            notifyListeners();
          }, onError: (_) {}),
    );
  }

  void _applyProfileData(Map<String, dynamic> data) {
    final rawBio = (data['bio'] ?? '').toString().trim();
    if (rawBio.isNotEmpty) bio = rawBio;

    final rawPrice = data['sessionPrice'];
    if (rawPrice is num && rawPrice > 0) {
      pricePerHour = rawPrice.toInt();
    }

    final photo = (data['photoUrl'] ?? '').toString().trim();
    if (photo.isNotEmpty) imageUrl = photo;

    final rawSpecs = data['specializations'];
    if (rawSpecs is List) {
      specializations = rawSpecs.map((e) => e.toString()).toList();
      if (specializations.isNotEmpty) {
        specialty = specializations.first;
      }
    }

    final rawLanguages = data['languages'];
    if (rawLanguages is List) {
      languages = rawLanguages.map((e) => e.toString()).toList();
    }

    final rawLocations = data['sessionLocations'];
    if (rawLocations is List) {
      sessionLocations = rawLocations.map((e) => e.toString()).toList();
    }

    final rawAvailability = data['availability'];
    if (rawAvailability is Map) {
      final mapped = rawAvailability.map((key, value) {
        final dayValue = value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};
        return MapEntry(key.toString(), dayValue);
      });
      availability = mapped;
      isAvailable = mapped.values.any((day) => day['enabled'] == true);
    }
  }

  int _toEpochMs(dynamic raw) {
    if (raw is Timestamp) return raw.millisecondsSinceEpoch;
    if (raw is DateTime) return raw.millisecondsSinceEpoch;
    if (raw is int) return raw;
    if (raw is String) {
      final parsed = DateTime.tryParse(raw);
      if (parsed != null) return parsed.millisecondsSinceEpoch;
    }
    return 0;
  }
}
