import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../routes/app_router.dart';

class TrainerDetailsState {
  const TrainerDetailsState({
    this.trainerName = 'Trainer',
    this.specialty = '',
    this.rating = 0.0,
    this.reviewCount = 0,
    this.pricePerHour = 0,
    this.sessions = 0,
    this.portrait = 10,
    this.imageUrl = '',
    this.isAvailable = false,
    this.trainerId = '',
    this.bio = '',
    this.specializations = const <String>[],
    this.languages = const <String>[],
    this.sessionLocations = const <String>[],
    this.availability = const <String, Map<String, dynamic>>{},
    this.recentPosts = const <Map<String, dynamic>>[],
  });

  final String trainerName;
  final String specialty;
  final double rating;
  final int reviewCount;
  final int pricePerHour;
  final int sessions;
  final int portrait;
  final String imageUrl;
  final bool isAvailable;
  final String trainerId;
  final String bio;
  final List<String> specializations;
  final List<String> languages;
  final List<String> sessionLocations;
  final Map<String, Map<String, dynamic>> availability;
  final List<Map<String, dynamic>> recentPosts;

  TrainerDetailsState copyWith({
    String? trainerName,
    String? specialty,
    double? rating,
    int? reviewCount,
    int? pricePerHour,
    int? sessions,
    int? portrait,
    String? imageUrl,
    bool? isAvailable,
    String? trainerId,
    String? bio,
    List<String>? specializations,
    List<String>? languages,
    List<String>? sessionLocations,
    Map<String, Map<String, dynamic>>? availability,
    List<Map<String, dynamic>>? recentPosts,
  }) {
    return TrainerDetailsState(
      trainerName: trainerName ?? this.trainerName,
      specialty: specialty ?? this.specialty,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      pricePerHour: pricePerHour ?? this.pricePerHour,
      sessions: sessions ?? this.sessions,
      portrait: portrait ?? this.portrait,
      imageUrl: imageUrl ?? this.imageUrl,
      isAvailable: isAvailable ?? this.isAvailable,
      trainerId: trainerId ?? this.trainerId,
      bio: bio ?? this.bio,
      specializations: specializations ?? this.specializations,
      languages: languages ?? this.languages,
      sessionLocations: sessionLocations ?? this.sessionLocations,
      availability: availability ?? this.availability,
      recentPosts: recentPosts ?? this.recentPosts,
    );
  }
}

final trainerDetailsControllerProvider = NotifierProvider<TrainerDetailsController, TrainerDetailsState>(
  TrainerDetailsController.new,
);

class TrainerDetailsController extends Notifier<TrainerDetailsState> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final _subs = <StreamSubscription<dynamic>>[];

  @override
  TrainerDetailsState build() {
    // Initialize from AppRouter extras if provided
    final args = AppRouter.currentExtra;
    var stateInit = const TrainerDetailsState();
    if (args is Map<String, dynamic>) {
      stateInit = stateInit.copyWith(
        trainerName: args['name'] as String? ?? stateInit.trainerName,
        specialty: args['specialty'] as String? ?? stateInit.specialty,
        rating: (args['rating'] as num?)?.toDouble() ?? stateInit.rating,
        reviewCount: (args['sessions'] as int?) ?? (args['reviews'] as int?) ?? stateInit.reviewCount,
        pricePerHour: (args['pricePerHour'] as int?) ?? (args['price'] as int?) ?? stateInit.pricePerHour,
        sessions: (args['sessions'] as int?) ?? stateInit.sessions,
        portrait: (args['portrait'] as int?) ?? stateInit.portrait,
        imageUrl: args['image'] as String? ?? stateInit.imageUrl,
        isAvailable: args['isAvailable'] as bool? ?? stateInit.isAvailable,
        trainerId: (args['trainerId'] ?? args['id'] ?? '').toString(),
        bio: (args['bio'] ?? '').toString(),
        specializations: (args['specializations'] is List) ? List<String>.from((args['specializations'] as List).map((e) => e.toString())) : stateInit.specializations,
        languages: (args['languages'] is List) ? List<String>.from((args['languages'] as List).map((e) => e.toString())) : stateInit.languages,
        sessionLocations: (args['sessionLocations'] is List) ? List<String>.from((args['sessionLocations'] as List).map((e) => e.toString())) : stateInit.sessionLocations,
        availability: (args['availability'] is Map) ? Map<String, Map<String, dynamic>>.from((args['availability'] as Map).map((k, v) => MapEntry(k.toString(), v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{}))) : stateInit.availability,
      );
    }

    // schedule listening after build
    Future.microtask(_listenRealtimeDetails);
    ref.onDispose(() {
      for (final s in _subs) {
        s.cancel();
      }
    });
    return stateInit;
  }

  // Clean up listeners when the provider is disposed via ref.onDispose.

  void _listenRealtimeDetails() {
    final uid = state.trainerId.trim();
    if (uid.isNotEmpty) {
      _subs.add(
        _firestore.collection('trainerProfiles').doc(uid).snapshots().listen((doc) {
          if (!doc.exists) return;
          final data = doc.data() ?? <String, dynamic>{};
          _applyProfileData(data);
        }, onError: (_) {}),
      );

      _subs.add(
        _firestore.collection('users').doc(uid).snapshots().listen((doc) {
          if (!doc.exists) return;
          final data = doc.data() ?? <String, dynamic>{};
          final name = (data['name'] ?? data['fullName'] ?? data['displayName'] ?? '').toString().trim();
          if (name.isNotEmpty) state = state.copyWith(trainerName: name);
          final photo = (data['photoUrl'] ?? '').toString().trim();
          if (photo.isNotEmpty) state = state.copyWith(imageUrl: photo);
          final ratingValue = data['rating'];
          if (ratingValue is num) state = state.copyWith(rating: ratingValue.toDouble());
          final reviewsValue = data['reviewsCount'];
          if (reviewsValue is num) state = state.copyWith(reviewCount: reviewsValue.toInt());
        }, onError: (_) {}),
      );

      _subs.add(
        _firestore.collection('trainerPosts').where('trainerId', isEqualTo: uid).where('isActive', isEqualTo: true).limit(30).snapshots().listen((snap) {
          final mapped = snap.docs.map((d) => {'id': d.id, ...d.data()}).toList(growable: false)
            ..sort((a, b) => _toEpochMs(b['createdAt'] ?? b['createdAtClient']).compareTo(_toEpochMs(a['createdAt'] ?? a['createdAtClient'])));
          state = state.copyWith(recentPosts: mapped.take(6).toList());
        }, onError: (_) {}),
      );
      return;
    }

    final name = state.trainerName.trim();
    if (name.isEmpty) return;
    _subs.add(
      _firestore.collection('trainerPosts').where('trainerName', isEqualTo: name).where('isActive', isEqualTo: true).limit(30).snapshots().listen((snap) {
        final mapped = snap.docs.map((d) => {'id': d.id, ...d.data()}).toList(growable: false)
          ..sort((a, b) => _toEpochMs(b['createdAt'] ?? b['createdAtClient']).compareTo(_toEpochMs(a['createdAt'] ?? a['createdAtClient'])));
        state = state.copyWith(recentPosts: mapped.take(6).toList());
      }, onError: (_) {}),
    );
  }

  void _applyProfileData(Map<String, dynamic> data) {
    final rawBio = (data['bio'] ?? '').toString().trim();
    if (rawBio.isNotEmpty) state = state.copyWith(bio: rawBio);

    final rawPrice = data['sessionPrice'];
    if (rawPrice is num && rawPrice > 0) state = state.copyWith(pricePerHour: rawPrice.toInt());

    final photo = (data['photoUrl'] ?? '').toString().trim();
    if (photo.isNotEmpty) state = state.copyWith(imageUrl: photo);

    final rawSpecs = data['specializations'];
    if (rawSpecs is List) {
      final specs = rawSpecs.map((e) => e.toString()).toList();
      state = state.copyWith(specializations: specs, specialty: specs.isNotEmpty ? specs.first : state.specialty);
    }

    final rawLanguages = data['languages'];
    if (rawLanguages is List) state = state.copyWith(languages: rawLanguages.map((e) => e.toString()).toList());

    final rawLocations = data['sessionLocations'];
    if (rawLocations is List) state = state.copyWith(sessionLocations: rawLocations.map((e) => e.toString()).toList());

    final rawAvailability = data['availability'];
    if (rawAvailability is Map) {
      final mapped = rawAvailability.map((key, value) {
        final dayValue = value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};
        return MapEntry(key.toString(), dayValue);
      });
      state = state.copyWith(availability: mapped, isAvailable: mapped.values.any((day) => day['enabled'] == true));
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
