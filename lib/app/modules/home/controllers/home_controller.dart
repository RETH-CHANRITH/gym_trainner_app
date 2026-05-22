import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../routes/app_router.dart';
import '../../../services/snackbar_service.dart';
import '../../../services/bookings_service.dart';

final homeControllerProvider =
    NotifierProvider<HomeController, HomeState>(HomeController.new);

class HomeState {
  const HomeState({
    required this.currentIndex,
    required this.selectedCategoryIndex,
    required this.searchQuery,
    required this.unreadMessagesCount,
    required this.unreadNotificationsCount,
    required this.userPhotoUrl,
    required this.userName,
    required this.userInitial,
    required this.promoLabel,
    required this.promoTitle,
    required this.promoDiscount,
    required this.promoActive,
    required this.featuredTrainers,
    required this.latestTrainerPosts,
    required this.trainerCatalog,
    required this.streak,
    required this.sessionsCount,
    required this.goalsCount,
  });

  final int currentIndex;
  final int selectedCategoryIndex;
  final String searchQuery;
  final int unreadMessagesCount;
  final int unreadNotificationsCount;
  final String userPhotoUrl;
  final String userName;
  final String userInitial;
  final String promoLabel;
  final String promoTitle;
  final String promoDiscount;
  final bool promoActive;
  final List<Map<String, dynamic>> featuredTrainers;
  final List<Map<String, dynamic>> latestTrainerPosts;
  final List<Map<String, dynamic>> trainerCatalog;
  final int streak;
  final int sessionsCount;
  final int goalsCount;

  HomeState copyWith({
    int? currentIndex,
    int? selectedCategoryIndex,
    String? searchQuery,
    int? unreadMessagesCount,
    int? unreadNotificationsCount,
    String? userPhotoUrl,
    String? userName,
    String? userInitial,
    String? promoLabel,
    String? promoTitle,
    String? promoDiscount,
    bool? promoActive,
    List<Map<String, dynamic>>? featuredTrainers,
    List<Map<String, dynamic>>? latestTrainerPosts,
    List<Map<String, dynamic>>? trainerCatalog,
    int? streak,
    int? sessionsCount,
    int? goalsCount,
  }) {
    return HomeState(
      currentIndex: currentIndex ?? this.currentIndex,
      selectedCategoryIndex:
          selectedCategoryIndex ?? this.selectedCategoryIndex,
      searchQuery: searchQuery ?? this.searchQuery,
      unreadMessagesCount: unreadMessagesCount ?? this.unreadMessagesCount,
      unreadNotificationsCount:
          unreadNotificationsCount ?? this.unreadNotificationsCount,
      userPhotoUrl: userPhotoUrl ?? this.userPhotoUrl,
      userName: userName ?? this.userName,
      userInitial: userInitial ?? this.userInitial,
      promoLabel: promoLabel ?? this.promoLabel,
      promoTitle: promoTitle ?? this.promoTitle,
      promoDiscount: promoDiscount ?? this.promoDiscount,
      promoActive: promoActive ?? this.promoActive,
      featuredTrainers: featuredTrainers ?? this.featuredTrainers,
      latestTrainerPosts: latestTrainerPosts ?? this.latestTrainerPosts,
      trainerCatalog: trainerCatalog ?? this.trainerCatalog,
      streak: streak ?? this.streak,
      sessionsCount: sessionsCount ?? this.sessionsCount,
      goalsCount: goalsCount ?? this.goalsCount,
    );
  }
}

class HomeController extends Notifier<HomeState> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Internal ephemeral collections (not part of immutable state until set)
  final List<Map<String, dynamic>> _trainerCatalogInternal = [];
  final Map<String, Map<String, dynamic>> _trainerUsersByUid = {};
  final Map<String, Map<String, dynamic>> _trainerProfilesByUid = {};
  final List<StreamSubscription<dynamic>> _subs = [];

  StreamSubscription<User?>? _userSub;
  StreamSubscription<DocumentSnapshot>? _statsSubscription;

  // Category labels
  static const _categoryLabels = [
    'Strength',
    'Yoga',
    'Cardio',
    'Boxing',
    'Swim',
  ];

  // Static sample trainers included as fallback/catalog seed
  static final _allTrainers = <Map<String, dynamic>>[
    {
      'id': '1',
      'name': 'John Smith',
      'specialty': 'Strength Training',
      'category': 'Strength',
      'rating': 4.9,
      'reviews': 127,
      'pricePerHour': 45,
      'isAvailable': true,
      'image':
          'https://images.unsplash.com/photo-1567013127542-490d757e51fc?w=400',
    },
    // ... (other static entries omitted for brevity, kept in original file)
  ];

  @override
  HomeState build() {
    // kick off background listeners
    _listenToUser();
    _listenToUserStats();
    _listenTrainersRealtime();
    _listenTrainerPostsRealtime();
    _rebuildTrainerCatalog();
    _loadFeaturedTrainers();

    // Register cleanup for subscriptions when this notifier is disposed.
    ref.onDispose(() {
      _userSub?.cancel();
      _statsSubscription?.cancel();
      for (final s in _subs) {
        s.cancel();
      }
    });

    return const HomeState(
      currentIndex: 0,
      selectedCategoryIndex: 0,
      searchQuery: '',
      unreadMessagesCount: 3,
      unreadNotificationsCount: 5,
      userPhotoUrl: '',
      userName: 'User',
      userInitial: 'U',
      promoLabel: '🔥 LIMITED TIME',
      promoTitle: '20% Off\nFirst Session',
      promoDiscount: '20\n% ',
      promoActive: true,
      featuredTrainers: [],
      latestTrainerPosts: [],
      trainerCatalog: [],
      streak: 0,
      sessionsCount: 0,
      goalsCount: 0,
    );
  }

  // Derived: number of upcoming bookings using the bookings provider
  int get upcomingSessionsCount =>
      ref.read(bookingsControllerProvider).upcomingBookings.length;

  List<Map<String, dynamic>> get filteredTrainers {
    final query = state.searchQuery.trim().toLowerCase();
    final category = _categoryLabels[state.selectedCategoryIndex];
    return state.trainerCatalog.where((t) {
      final matchCat = (t['category'] as String) == category;
      final matchQuery =
          query.isEmpty ||
          (t['name'] as String).toLowerCase().contains(query) ||
          (t['specialty'] as String).toLowerCase().contains(query);
      return matchCat && matchQuery;
    }).toList();
  }

  void _listenToUser() {
    _userSub = FirebaseAuth.instance.userChanges().listen((user) {
      if (user != null) {
        state = state.copyWith(
          userPhotoUrl: user.photoURL ?? '',
          userName: user.displayName ?? user.email ?? 'User',
          userInitial:
              (user.displayName ?? user.email ?? 'User').isNotEmpty
                  ? (user.displayName ?? user.email ?? 'User')[0].toUpperCase()
                  : 'U',
        );
      }
    });
  }

  void _listenToUserStats() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    _statsSubscription = _firestore
        .collection('users')
        .doc(user.uid)
        .snapshots()
        .listen((doc) {
      if (!doc.exists) return;
      final data = doc.data() ?? const <String, dynamic>{};
      state = state.copyWith(
        streak: (data['streak'] as num?)?.toInt() ?? 0,
        sessionsCount: (data['totalSessions'] as num?)?.toInt() ?? 0,
        goalsCount: (data['goalsCount'] as num?)?.toInt() ?? 0,
      );
    });
  }

  void _loadFeaturedTrainers() {
    final candidates = _trainerCatalogInternal.toList(growable: false)
      ..sort((a, b) {
        final aScore = ((a['rating'] as num?) ?? 0).toDouble();
        final bScore = ((b['rating'] as num?) ?? 0).toDouble();
        return bScore.compareTo(aScore);
      });

    state = state.copyWith(
      featuredTrainers: candidates.take(3).toList(growable: false),
    );
  }

  void _listenTrainersRealtime() {
    _subs.add(
      _firestore
          .collection('users')
          .where('role', isEqualTo: 'trainer')
          .limit(250)
          .snapshots()
          .listen((snap) {
        _trainerUsersByUid
          ..clear()
          ..addEntries(snap.docs.map((d) => MapEntry(d.id, d.data())));
        _rebuildTrainerCatalog();
      }, onError: (_) {}),
    );

    _subs.add(
      _firestore.collection('trainerProfiles').limit(250).snapshots().listen(
            (snap) {
          _trainerProfilesByUid
            ..clear()
            ..addEntries(snap.docs.map((d) => MapEntry(d.id, d.data())));
          _rebuildTrainerCatalog();
        },
        onError: (_) {},
      ),
    );
  }

  void _listenTrainerPostsRealtime() {
    _subs.add(
      _firestore
          .collection('trainerPosts')
          .where('isActive', isEqualTo: true)
          .limit(60)
          .snapshots()
          .listen((snap) {
        final mapped = snap.docs
            .map((d) => {'id': d.id, ...d.data()})
            .toList(growable: false)
          ..sort((a, b) => _toEpochMs(
                b['createdAt'] ?? b['createdAtClient'],
              ).compareTo(_toEpochMs(a['createdAt'] ?? a['createdAtClient'])));
        state = state.copyWith(latestTrainerPosts: mapped.take(12).toList());
      }, onError: (_) {}),
    );
  }

  void _rebuildTrainerCatalog() {
    final mergedByName = <String, Map<String, dynamic>>{
      for (final trainer in _allTrainers)
        _normalizeName(trainer['name']?.toString() ?? ''): {
          ...trainer,
          'trainerId': trainer['id'],
        },
    };

    for (final entry in _trainerUsersByUid.entries) {
      final uid = entry.key;
      final user = entry.value;
      final profile = _trainerProfilesByUid[uid] ?? const <String, dynamic>{};

      final rawName =
          (user['name'] ?? user['fullName'] ?? user['displayName'] ?? '')
              .toString()
              .trim();
      if (rawName.isEmpty) continue;

      final key = _normalizeName(rawName);
      final existing = mergedByName[key] ?? <String, dynamic>{};

      final specializations =
          (profile['specializations'] is List)
              ? (profile['specializations'] as List)
                  .map((e) => e.toString())
                  .where((e) => e.isNotEmpty)
                  .toList()
              : <String>[];
      final sessionLocations =
          (profile['sessionLocations'] is List)
              ? (profile['sessionLocations'] as List)
                  .map((e) => e.toString())
                  .where((e) => e.isNotEmpty)
                  .toList()
              : <String>[];

      final fallbackCategory = _inferCategory(specializations);
      final category = (existing['category'] ?? fallbackCategory).toString();
      final priceFromProfile = _toInt(profile['sessionPrice']);
      final reviewCount = _toInt(user['reviewsCount']);
      final rating = _toDouble(user['rating']);

      mergedByName[key] = {
        ...existing,
        'id': existing['id'] ?? uid,
        'trainerId': uid,
        'name': rawName,
        'specialty':
            specializations.isNotEmpty
                ? specializations.first
                : (existing['specialty'] ?? 'Personal Training'),
        'specializations': specializations,
        'languages': profile['languages'] ?? const <String>[],
        'sessionLocations': sessionLocations,
        'bio': (profile['bio'] ?? '').toString(),
        'category':
            _categoryLabels.contains(category) ? category : fallbackCategory,
        'rating': rating > 0 ? rating : (existing['rating'] ?? 4.7),
        'reviews': reviewCount > 0 ? reviewCount : (existing['reviews'] ?? 0),
        'pricePerHour':
            priceFromProfile > 0
                ? priceFromProfile
                : (existing['pricePerHour'] ?? 40),
        'isAvailable': _isProfileAvailable(profile, existing['isAvailable']),
        'availability': profile['availability'] ?? const <String, dynamic>{},
        'image':
            (profile['photoUrl'] ?? user['photoUrl'] ?? existing['image'] ?? '')
                .toString(),
      };
    }

    _trainerCatalogInternal
      ..clear()
      ..addAll(mergedByName.values);

    state = state.copyWith(trainerCatalog: List.unmodifiable(_trainerCatalogInternal));
    _loadFeaturedTrainers();
  }

  String _normalizeName(String raw) {
    return raw.trim().toLowerCase();
  }

  String _inferCategory(List<String> specializations) {
    final joined = specializations.join(' ').toLowerCase();
    if (joined.contains('yoga') || joined.contains('pilates')) return 'Yoga';
    if (joined.contains('box') ||
        joined.contains('mma') ||
        joined.contains('muay')) {
      return 'Boxing';
    }
    if (joined.contains('swim') || joined.contains('aqua')) return 'Swim';
    if (joined.contains('cardio') ||
        joined.contains('hiit') ||
        joined.contains('run')) {
      return 'Cardio';
    }
    return 'Strength';
  }

  bool _isProfileAvailable(Map<String, dynamic> profile, dynamic fallback) {
    final raw = profile['availability'];
    if (raw is Map) {
      for (final day in raw.values) {
        if (day is Map && day['enabled'] == true) {
          return true;
        }
      }
    }
    return fallback == true;
  }

  int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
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

  void navigateToTrainerDetails(Map<String, dynamic> trainer) {
    AppRouter.push('/trainer-details', extra: trainer);
  }

  void navigateToTrainerFromPost(Map<String, dynamic> post) {
    final trainerId = (post['trainerId'] ?? '').toString().trim();
    final trainerName =
        (post['trainerName'] ?? post['authorName'] ?? '').toString().trim();

    Map<String, dynamic>? trainer;
    if (trainerId.isNotEmpty) {
      trainer = _trainerCatalogInternal.firstWhere(
        (item) => (item['trainerId'] ?? item['id']).toString() == trainerId,
        orElse: () => {},
      );
      if (trainer.isEmpty) trainer = null;
    }

    trainer ??= _trainerCatalogInternal.firstWhere(
      (item) => _normalizeName(item['name']?.toString() ?? '') ==
          _normalizeName(trainerName),
      orElse: () => {},
    );
    if (trainer.isEmpty) trainer = null;

    if (trainer != null) {
      navigateToTrainerDetails(trainer);
      return;
    }

    if (trainerName.isEmpty) {
      SnackbarService.show(
        'Trainer unavailable',
        'Could not open this trainer profile.',
      );
      return;
    }

    navigateToTrainerDetails({
      'id': trainerId,
      'trainerId': trainerId,
      'name': trainerName,
      'specialty': (post['category'] ?? 'Personal Training').toString(),
      'image': (post['trainerPhotoUrl'] ?? post['imageUrl'] ?? '').toString(),
      'isAvailable': true,
    });
  }

  void navigateToBookingDetails(String bookingId) {
    AppRouter.push('/booking/$bookingId');
  }

  void navigateToMessages() {
    state = state.copyWith(currentIndex: 2);
  }

  void navigateToNotifications() {
    AppRouter.push('/notifications');
  }

  void navigateToSearch() {
    AppRouter.push('/search');
  }

  void navigateToBook() => AppRouter.push('/search');

  void navigateToHistory() =>
      AppRouter.push('/my-bookings', extra: {'tab': 1});

  void navigateToPayment() => AppRouter.push('/wallet');

  void claimPromo() => AppRouter.push('/search');

  void changeTab(int index) {
    state = state.copyWith(currentIndex: index);
  }

  void selectCategory(int index) {
    state = state.copyWith(selectedCategoryIndex: index);
  }

  void updateSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  // Cleanup is handled via `ref.onDispose` registered in `build()`.
}
