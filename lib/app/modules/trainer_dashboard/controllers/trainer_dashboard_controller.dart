import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../routes/app_pages.dart';
import '../../../routes/app_router.dart';
import '../../../services/snackbar_service.dart';
import '../../../services/user_profile_service.dart';

final trainerDashboardControllerProvider = NotifierProvider<TrainerDashboardController, TrainerDashboardState>(TrainerDashboardController.new);

class TrainerDashboardState {
  const TrainerDashboardState({
    required this.displayName,
    required this.profilePhotoUrl,
    required this.currentTabIndex,
    required this.isLoading,
    required this.isSavingProfile,
    required this.isActionLoading,
    required this.profile,
    required this.bookings,
    required this.reviews,
    required this.payouts,
    required this.posts,
    required this.pendingBookingsCount,
    required this.todaySessionsCount,
    required this.monthlyIncome,
    required this.avgRating,
    required this.totalReviews,
    required this.isUploadingPostImage,
    required this.isCreatingPost,
    required this.draftPostImageUrl,
    required this.selectedPostCategory,
    required this.availability,
  });

  final String displayName;
  final String profilePhotoUrl;
  final int currentTabIndex;
  final bool isLoading;
  final bool isSavingProfile;
  final bool isActionLoading;
  final Map<String, dynamic> profile;
  final List<Map<String, dynamic>> bookings;
  final List<Map<String, dynamic>> reviews;
  final List<Map<String, dynamic>> payouts;
  final List<Map<String, dynamic>> posts;
  final int pendingBookingsCount;
  final int todaySessionsCount;
  final double monthlyIncome;
  final double avgRating;
  final int totalReviews;
  final bool isUploadingPostImage;
  final bool isCreatingPost;
  final String draftPostImageUrl;
  final String selectedPostCategory;
  final Map<String, Map<String, dynamic>> availability;

  TrainerDashboardState copyWith({
    String? displayName,
    String? profilePhotoUrl,
    int? currentTabIndex,
    bool? isLoading,
    bool? isSavingProfile,
    bool? isActionLoading,
    Map<String, dynamic>? profile,
    List<Map<String, dynamic>>? bookings,
    List<Map<String, dynamic>>? reviews,
    List<Map<String, dynamic>>? payouts,
    List<Map<String, dynamic>>? posts,
    int? pendingBookingsCount,
    int? todaySessionsCount,
    double? monthlyIncome,
    double? avgRating,
    int? totalReviews,
    bool? isUploadingPostImage,
    bool? isCreatingPost,
    String? draftPostImageUrl,
    String? selectedPostCategory,
    Map<String, Map<String, dynamic>>? availability,
  }) {
    return TrainerDashboardState(
      displayName: displayName ?? this.displayName,
      profilePhotoUrl: profilePhotoUrl ?? this.profilePhotoUrl,
      currentTabIndex: currentTabIndex ?? this.currentTabIndex,
      isLoading: isLoading ?? this.isLoading,
      isSavingProfile: isSavingProfile ?? this.isSavingProfile,
      isActionLoading: isActionLoading ?? this.isActionLoading,
      profile: profile ?? this.profile,
      bookings: bookings ?? this.bookings,
      reviews: reviews ?? this.reviews,
      payouts: payouts ?? this.payouts,
      posts: posts ?? this.posts,
      pendingBookingsCount: pendingBookingsCount ?? this.pendingBookingsCount,
      todaySessionsCount: todaySessionsCount ?? this.todaySessionsCount,
      monthlyIncome: monthlyIncome ?? this.monthlyIncome,
      avgRating: avgRating ?? this.avgRating,
      totalReviews: totalReviews ?? this.totalReviews,
      isUploadingPostImage: isUploadingPostImage ?? this.isUploadingPostImage,
      isCreatingPost: isCreatingPost ?? this.isCreatingPost,
      draftPostImageUrl: draftPostImageUrl ?? this.draftPostImageUrl,
      selectedPostCategory: selectedPostCategory ?? this.selectedPostCategory,
      availability: availability ?? this.availability,
    );
  }
}

class TrainerDashboardController extends Notifier<TrainerDashboardState> {
  TrainerDashboardController({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  // keep controllers and helpers as instance fields
  final sessionPriceController = TextEditingController();
  final bioController = TextEditingController();
  final specializationController = TextEditingController();
  final languagesController = TextEditingController();
  final sessionLocationController = TextEditingController();
  final payoutAmountController = TextEditingController();
  final postTitleController = TextEditingController();
  final postCaptionController = TextEditingController();
  final postTagsController = TextEditingController();

  final _subs = <StreamSubscription<dynamic>>[];
  final _picker = ImagePicker();
  SupabaseClient? _supabase;

  static const List<String> postCategories = [
    'Workout',
    'Nutrition',
    'Mindset',
    'Progress',
    'Announcement',
  ];

  @override
  TrainerDashboardState build() {
    // initial state
    _initFromAuth();
    _listenTrainerData();

    ref.onDispose(() {
      for (final sub in _subs) sub.cancel();
      sessionPriceController.dispose();
      bioController.dispose();
      specializationController.dispose();
      languagesController.dispose();
      sessionLocationController.dispose();
      payoutAmountController.dispose();
      postTitleController.dispose();
      postCaptionController.dispose();
      postTagsController.dispose();
    });

    return const TrainerDashboardState(
      displayName: 'Trainer',
      profilePhotoUrl: '',
      currentTabIndex: 0,
      isLoading: true,
      isSavingProfile: false,
      isActionLoading: false,
      profile: <String, dynamic>{},
      bookings: <Map<String, dynamic>>[],
      reviews: <Map<String, dynamic>>[],
      payouts: <Map<String, dynamic>>[],
      posts: <Map<String, dynamic>>[],
      pendingBookingsCount: 0,
      todaySessionsCount: 0,
      monthlyIncome: 0.0,
      avgRating: 0.0,
      totalReviews: 0,
      isUploadingPostImage: false,
      isCreatingPost: false,
      draftPostImageUrl: '',
      selectedPostCategory: 'Workout',
      availability: <String, Map<String, dynamic>>{},
    );
  }

  void _initFromAuth() {
    final user = FirebaseAuth.instance.currentUser;
    final name = user?.displayName?.trim();
    if (name != null && name.isNotEmpty) {
      // set initial display name
      state = state.copyWith(displayName: name);
    }
    state = state.copyWith(profilePhotoUrl: user?.photoURL?.trim() ?? '');
  }

  List<Map<String, dynamic>> get pendingBookings {
    return state.bookings.where((b) {
      final status = (b['status'] ?? '').toString().toLowerCase();
      return status == 'pending' || status == 'requested';
    }).toList();
  }

  List<Map<String, dynamic>> get upcomingBookings {
    final now = DateTime.now();
    return state.bookings.where((b) {
        final status = (b['status'] ?? '').toString().toLowerCase();
        if (status == 'cancelled' || status == 'rejected') return false;
        final scheduledAt = _toDateTime(
          b['scheduledAt'] ?? b['sessionAt'] ?? b['dateTime'],
        );
        return scheduledAt != null && scheduledAt.isAfter(now);
      }).toList()
      ..sort((a, b) {
        final aDate =
            _toDateTime(a['scheduledAt'] ?? a['sessionAt'] ?? a['dateTime']) ??
            DateTime.now();
        final bDate =
            _toDateTime(b['scheduledAt'] ?? b['sessionAt'] ?? b['dateTime']) ??
            DateTime.now();
        return aDate.compareTo(bDate);
      });
  }

  List<Map<String, dynamic>> get recentPosts {
    final sorted = state.posts.toList(growable: false);
    sorted.sort(
      (a, b) => _toEpochMs(
        b['createdAt'] ?? b['createdAtClient'],
      ).compareTo(_toEpochMs(a['createdAt'] ?? a['createdAtClient'])),
    );
    return sorted;
  }

  List<Map<String, dynamic>> get bookingRequests {
    return state.bookings.where((b) {
        final status = (b['status'] ?? '').toString().toLowerCase();
        return status == 'pending' || status == 'requested';
      }).toList()
      ..sort((a, b) {
        final aDate =
            _toDateTime(a['scheduledAt'] ?? a['sessionAt'] ?? a['dateTime']) ??
            DateTime.now();
        final bDate =
            _toDateTime(b['scheduledAt'] ?? b['sessionAt'] ?? b['dateTime']) ??
            DateTime.now();
        return aDate.compareTo(bDate);
      });
  }

  List<Map<String, dynamic>> get confirmedUpcomingBookings {
    final now = DateTime.now();
    return state.bookings.where((b) {
        final status = (b['status'] ?? '').toString().toLowerCase();
        if (status != 'confirmed' && status != 'accepted') return false;
        final scheduledAt = _toDateTime(
          b['scheduledAt'] ?? b['sessionAt'] ?? b['dateTime'],
        );
        return scheduledAt != null && scheduledAt.isAfter(now);
      }).toList()
      ..sort((a, b) {
        final aDate =
            _toDateTime(a['scheduledAt'] ?? a['sessionAt'] ?? a['dateTime']) ??
            DateTime.now();
        final bDate =
            _toDateTime(b['scheduledAt'] ?? b['sessionAt'] ?? b['dateTime']) ??
            DateTime.now();
        return aDate.compareTo(bDate);
      });
  }

  int get activeAvailabilityDays {
    return state.availability.values
        .where((day) => day['enabled'] == true)
        .length;
  }

  int get activePostsCount {
    return state.posts.where((post) => post['isActive'] != false).length;
  }

  Future<void> saveProfile() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    if (state.isSavingProfile) return;

    state = state.copyWith(isSavingProfile: true);
    try {
      await _firestore.collection('trainerProfiles').doc(uid).set({
        'bio': bioController.text.trim(),
        'sessionPrice':
            double.tryParse(sessionPriceController.text.trim()) ?? 0,
        'specializations': _splitCsv(specializationController.text),
        'languages': _splitCsv(languagesController.text),
        'sessionLocations': _splitCsv(sessionLocationController.text),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      await _firestore.collection('users').doc(uid).set({
        'trainerProfileComplete': true,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      SnackbarService.show('Profile saved', 'Trainer profile updated successfully.');
    } catch (_) {
      SnackbarService.show('Save failed', 'Could not update trainer profile.');
    } finally {
      state = state.copyWith(isSavingProfile: false);
    }
  }

  Future<void> saveProfileDraft({
    required String sessionPrice,
    required String bio,
    required String specializations,
    required String languages,
    required String locations,
  }) async {
    sessionPriceController.text = sessionPrice;
    bioController.text = bio;
    specializationController.text = specializations;
    languagesController.text = languages;
    sessionLocationController.text = locations;
    await saveProfile();
  }

  Future<void> updateDayAvailability({
    required String day,
    required bool enabled,
    String? date,
    String? start,
    String? end,
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final updated = Map<String, Map<String, dynamic>>.from(state.availability);
    final current = Map<String, dynamic>.from(updated[day] ?? {});
    current['enabled'] = enabled;
    current['date'] = date ?? (current['date'] ?? '');
    current['start'] = start ?? (current['start'] ?? '09:00');
    current['end'] = end ?? (current['end'] ?? '18:00');
    updated[day] = current;
    state = state.copyWith(availability: updated);

    await _firestore.collection('trainerProfiles').doc(uid).set({
      'availability': updated,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> acceptBooking(Map<String, dynamic> booking) async {
    await _setBookingStatus(booking, 'confirmed');
  }

  Future<void> rejectBooking(Map<String, dynamic> booking) async {
    await _setBookingStatus(booking, 'rejected');
  }

  Future<void> cancelBooking(Map<String, dynamic> booking) async {
    await _setBookingStatus(
      booking,
      'cancelled',
      reason: 'Cancelled by trainer',
    );
  }

  Future<void> requestPayout() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final amount = double.tryParse(payoutAmountController.text.trim()) ?? 0;
    if (amount <= 0) {
      SnackbarService.show('Invalid amount', 'Enter a valid payout amount.');
      return;
    }

    try {
      await _firestore.collection('payouts').add({
        'trainerId': uid,
        'amount': amount,
        'status': 'requested',
        'requestedAt': FieldValue.serverTimestamp(),
      });
      payoutAmountController.clear();
      SnackbarService.show('Payout requested', 'Your withdrawal request was submitted.');
    } catch (_) {
      SnackbarService.show('Request failed', 'Could not submit payout request.');
    }
  }

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
    AppRouter.go(Routes.LOGIN);
  }

  Future<void> pickAndUploadPostImage() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null || state.isUploadingPostImage) return;

    final client = _getSupabaseClient();
    if (client == null) {
      SnackbarService.show('Storage unavailable', 'Supabase is not initialized for image uploads.');
      return;
    }

    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1600,
      maxHeight: 1600,
    );

    if (picked == null) return;

    state = state.copyWith(isUploadingPostImage: true);
    try {
      final bytes = await picked.readAsBytes();
      final ext = picked.path.split('.').last.toLowerCase();
      final safeExt = ext.isEmpty ? 'jpg' : ext;
      final path = 'trainer-posts/${uid}_${DateTime.now().millisecondsSinceEpoch}.$safeExt';

      await client.storage.from('images').uploadBinary(
            path,
            bytes,
            fileOptions: FileOptions(
              upsert: true,
              contentType: _contentTypeFor(safeExt),
            ),
          );

      final url = client.storage.from('images').getPublicUrl(path);
      state = state.copyWith(draftPostImageUrl: url);
      SnackbarService.show('Image uploaded', 'Post image is ready.');
    } catch (_) {
      SnackbarService.show('Upload failed', 'Could not upload the post image.');
    } finally {
      state = state.copyWith(isUploadingPostImage: false);
    }
  }

  void clearPostDraft() {
    postTitleController.clear();
    postCaptionController.clear();
    postTagsController.clear();
    state = state.copyWith(selectedPostCategory: postCategories.first, draftPostImageUrl: '');
  }

  SupabaseClient? _getSupabaseClient() {
    if (_supabase != null) return _supabase;
    try {
      _supabase = Supabase.instance.client;
      return _supabase;
    } catch (_) {
      return null;
    }
  }

  Future<bool> createPostDraft({
    required String title,
    required String caption,
    required String tags,
    required String category,
    DateTime? selectedDate,
  }) async {
    postTitleController.text = title;
    postCaptionController.text = caption;
    postTagsController.text = tags;
    state = state.copyWith(selectedPostCategory: category);
    return createPost(selectedDate: selectedDate);
  }

  Future<bool> createPost({DateTime? selectedDate}) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null || state.isCreatingPost) return false;

    final title = postTitleController.text.trim();
    final caption = postCaptionController.text.trim();
    if (title.isEmpty && caption.isEmpty) {
      SnackbarService.show('Missing content', 'Add a title or caption for your post.');
      return false;
    }

    state = state.copyWith(isCreatingPost: true);
    try {
      final date = selectedDate ?? DateTime.now();
      await _firestore.collection('trainerPosts').add({
        'trainerId': uid,
        'trainerName': state.displayName,
        'trainerPhotoUrl': state.profilePhotoUrl,
        'title': title,
        'caption': caption,
        'category': state.selectedPostCategory,
        'tags': _splitCsv(postTagsController.text),
        'imageUrl': state.draftPostImageUrl,
        'likesCount': 0,
        'commentsCount': 0,
        'isActive': true,
        'postDate': _formatDateIso(date),
        'postDay': date.day,
        'postMonth': date.month,
        'postYear': date.year,
        'createdAt': FieldValue.serverTimestamp(),
        'createdAtClient': Timestamp.now(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      clearPostDraft();
      SnackbarService.show('Post published', 'Your trainer post is now live.');
      return true;
    } catch (_) {
      SnackbarService.show('Post failed', 'Could not publish this post.');
      return false;
    } finally {
      state = state.copyWith(isCreatingPost: false);
    }
  }

  Future<void> togglePostVisibility(Map<String, dynamic> post) async {
    if (state.isActionLoading) return;
    final postId = post['id']?.toString();
    if (postId == null || postId.isEmpty) return;

    state = state.copyWith(isActionLoading: true);
    try {
      final isActive = post['isActive'] != false;
      await _firestore.collection('trainerPosts').doc(postId).set({
        'isActive': !isActive,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      SnackbarService.show(
        isActive ? 'Post archived' : 'Post activated',
        isActive ? 'This post is now hidden from your public feed.' : 'This post is visible again.',
      );
    } catch (_) {
      SnackbarService.show('Update failed', 'Could not update post visibility.');
    } finally {
      state = state.copyWith(isActionLoading: false);
    }
  }

  Future<void> deletePost(Map<String, dynamic> post) async {
    if (state.isActionLoading) return;
    final postId = post['id']?.toString();
    if (postId == null || postId.isEmpty) return;

    state = state.copyWith(isActionLoading: true);
    try {
      await _firestore.collection('trainerPosts').doc(postId).delete();
      SnackbarService.show('Post deleted', 'Trainer post removed successfully.');
    } catch (_) {
      SnackbarService.show('Delete failed', 'Could not delete this post.');
    } finally {
      state = state.copyWith(isActionLoading: false);
    }
  }

  Future<void> updateProfilePhoto() async {
    try {
      final profileService = ref.read(userProfileControllerProvider.notifier);
      final ok = await profileService.pickAndUploadProfilePhoto();
      if (ok) {
        final photo = ref.read(userProfileControllerProvider).photoUrl ?? '';
        state = state.copyWith(profilePhotoUrl: photo);
        final uid = FirebaseAuth.instance.currentUser?.uid;
        if (uid != null && uid.isNotEmpty) {
          await _firestore.collection('trainerProfiles').doc(uid).set({
            'photoUrl': photo,
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        }
      }
    } catch (_) {
      SnackbarService.show('Photo update failed', 'Could not update trainer photo.');
    }
  }

  void changeTab(int index) {
    state = state.copyWith(currentTabIndex: index);
  }

  Future<Map<String, dynamic>> loadReviewerProfile(
    Map<String, dynamic> review,
  ) async {
    final merged = Map<String, dynamic>.from(review);
    final reviewerId = _extractReviewerId(review);
    if (reviewerId.isEmpty) {
      return {
        ...merged,
        'reviewerId': '',
        'reviewerName': _extractReviewerName(review),
        'reviewerPhotoUrl': _extractReviewerPhoto(review),
      };
    }

    try {
      final doc = await _firestore.collection('users').doc(reviewerId).get();
      final data = doc.data() ?? const <String, dynamic>{};
      return {
        ...merged,
        ...data,
        'reviewerId': reviewerId,
        'reviewerName':
            (data['name'] ??
                    data['fullName'] ??
                    data['displayName'] ??
                    _extractReviewerName(review))
                .toString(),
        'reviewerPhotoUrl':
            (data['photoUrl'] ??
                    data['avatarUrl'] ??
                    data['profileImage'] ??
                    _extractReviewerPhoto(review))
                .toString(),
      };
    } catch (_) {
      return {
        ...merged,
        'reviewerId': reviewerId,
        'reviewerName': _extractReviewerName(review),
        'reviewerPhotoUrl': _extractReviewerPhoto(review),
      };
    }
  }

  String _extractReviewerId(Map<String, dynamic> review) {
    const keys = [
      'userId',
      'reviewerId',
      'clientId',
      'memberId',
      'fromUserId',
      'authorId',
    ];
    for (final key in keys) {
      final value = (review[key] ?? '').toString().trim();
      if (value.isNotEmpty) return value;
    }
    return '';
  }

  String _extractReviewerName(Map<String, dynamic> review) {
    const keys = [
      'userName',
      'reviewerName',
      'clientName',
      'authorName',
      'name',
    ];
    for (final key in keys) {
      final value = (review[key] ?? '').toString().trim();
      if (value.isNotEmpty) return value;
    }
    return 'User';
  }

  String _extractReviewerPhoto(Map<String, dynamic> review) {
    const keys = [
      'userPhotoUrl',
      'reviewerPhotoUrl',
      'clientPhotoUrl',
      'authorPhotoUrl',
      'photoUrl',
      'avatarUrl',
    ];
    for (final key in keys) {
      final value = (review[key] ?? '').toString().trim();
      if (value.isNotEmpty) return value;
    }
    return '';
  }

  void _listenTrainerData() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      state = state.copyWith(isLoading: false);
      return;
    }
    _subs.add(_firestore.collection('users').doc(uid).snapshots().listen((doc) {
      if (!doc.exists) return;
      final data = doc.data() ?? {};
      final name = (data['name'] ?? data['fullName'] ?? '').toString().trim();
      if (name.isNotEmpty) {
        state = state.copyWith(displayName: name);
      }
      final docPhoto = (data['photoUrl'] ?? '').toString().trim();
      if (docPhoto.isNotEmpty) {
        state = state.copyWith(profilePhotoUrl: docPhoto);
      }
    }));

    _subs.add(_firestore.collection('trainerProfiles').doc(uid).snapshots().listen((doc) {
      final data = doc.data() ?? {};
      final profileMap = Map<String, dynamic>.from(data);
      final profilePhoto = (data['photoUrl'] ?? '').toString().trim();
      state = state.copyWith(
        profile: profileMap,
        profilePhotoUrl: (profilePhoto.isNotEmpty) ? profilePhoto : state.profilePhotoUrl,
      );
      bioController.text = (data['bio'] ?? '').toString();
      sessionPriceController.text = (data['sessionPrice'] ?? '').toString();
      specializationController.text = _joinCsv(data['specializations']);
      languagesController.text = _joinCsv(data['languages']);
      sessionLocationController.text = _joinCsv(data['sessionLocations']);

      final rawAvailability = data['availability'];
      if (rawAvailability is Map) {
        final avail = rawAvailability.map((key, value) {
          final dayKey = key.toString();
          final dayValue = value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};
          return MapEntry(dayKey, dayValue);
        });
        state = state.copyWith(availability: Map<String, Map<String, dynamic>>.from(avail));
      }
    }));

    _subs.add(_firestore.collection('bookings').where('trainerId', isEqualTo: uid).limit(200).snapshots().listen((snap) {
      final mapped = snap.docs.map((d) => {'id': d.id, ...d.data()}).toList(growable: false);
      state = state.copyWith(bookings: mapped);
      _recomputeBookingKpis();
    }, onError: (_) {}));

    _subs.add(_firestore.collection('reviews').where('trainerId', isEqualTo: uid).limit(100).snapshots().listen((snap) {
      final mapped = snap.docs.map((d) => {'id': d.id, ...d.data()}).toList(growable: false);
      state = state.copyWith(reviews: mapped);
      _recomputeRatings();
    }, onError: (_) {}));

    _subs.add(_firestore.collection('payouts').where('trainerId', isEqualTo: uid).limit(100).snapshots().listen((snap) {
      final mapped = snap.docs.map((d) => {'id': d.id, ...d.data()}).toList(growable: false);
      state = state.copyWith(payouts: mapped);
    }, onError: (_) {}));

    _subs.add(_firestore.collection('trainerPosts').where('trainerId', isEqualTo: uid).limit(100).snapshots().listen((snap) {
      final mapped = snap.docs.map((d) => {'id': d.id, ...d.data()}).toList(growable: false);
      mapped.sort((a, b) => _toEpochMs(b['createdAt'] ?? b['createdAtClient']).compareTo(_toEpochMs(a['createdAt'] ?? a['createdAtClient'])));
      state = state.copyWith(posts: mapped);
    }, onError: (_) {}));

    Future<void>.delayed(const Duration(milliseconds: 500), () {
      state = state.copyWith(isLoading: false);
    });
  }

  void _recomputeBookingKpis() {
    final bookings = state.bookings;
    final pending = bookings.where((b) {
      final status = (b['status'] ?? '').toString().toLowerCase();
      return status == 'pending' || status == 'requested';
    }).length;

    final now = DateTime.now();
    final today = bookings.where((b) {
      final dt = _toDateTime(b['scheduledAt'] ?? b['sessionAt']);
      if (dt == null) return false;
      return dt.year == now.year && dt.month == now.month && dt.day == now.day;
    }).length;

    final startOfMonth = DateTime(now.year, now.month, 1);
    final income = bookings.fold<double>(0.0, (runningTotal, booking) {
      final status = (booking['status'] ?? '').toString().toLowerCase();
      if (status != 'completed' && booking['paid'] != true) return runningTotal;
      final dt = _toDateTime(booking['scheduledAt'] ?? booking['sessionAt']);
      if (dt != null && dt.isBefore(startOfMonth)) return runningTotal;
      final amount = _toDouble(booking['amount'] ?? booking['price']);
      return runningTotal + amount;
    });

    state = state.copyWith(pendingBookingsCount: pending, todaySessionsCount: today, monthlyIncome: income);
  }

  void _recomputeRatings() {
    final reviews = state.reviews;
    final total = reviews.length;
    if (reviews.isEmpty) {
      state = state.copyWith(totalReviews: 0, avgRating: 0);
      return;
    }

    final values = reviews.map((r) => _toDouble(r['rating'])).where((v) => v > 0).toList();
    if (values.isEmpty) {
      state = state.copyWith(totalReviews: total, avgRating: 0);
      return;
    }

    final avg = values.reduce((a, b) => a + b) / values.length;
    state = state.copyWith(totalReviews: total, avgRating: avg);
  }

  Future<void> _setBookingStatus(
    Map<String, dynamic> booking,
    String status, {
    String? reason,
  }) async {
    if (state.isActionLoading) return;
    final bookingId = booking['id']?.toString();
    if (bookingId == null || bookingId.isEmpty) return;

    state = state.copyWith(isActionLoading: true);
    try {
      await _firestore.collection('bookings').doc(bookingId).set({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
        'updatedBy': FirebaseAuth.instance.currentUser?.uid,
        if (reason != null) 'statusReason': reason,
      }, SetOptions(merge: true));
      SnackbarService.show('Booking updated', 'Status set to $status.');
    } catch (_) {
      SnackbarService.show('Action failed', 'Could not update this booking.');
    } finally {
      state = state.copyWith(isActionLoading: false);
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

  String _joinCsv(dynamic raw) {
    if (raw is List) {
      return raw.map((e) => e.toString()).where((e) => e.isNotEmpty).join(', ');
    }
    return '';
  }

  List<String> _splitCsv(String text) {
    return text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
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

  String _formatDateIso(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String _contentTypeFor(String ext) {
    switch (ext) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'heic':
        return 'image/heic';
      case 'jpeg':
      case 'jpg':
      default:
        return 'image/jpeg';
    }
  }
}
