import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:gym_trainer/app/utils/app_scaffold_messenger.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../routes/app_pages.dart';
import '../../../services/user_profile_service.dart';

class TrainerDashboardController extends ChangeNotifier {
  final UserProfileService _profileService;

  TrainerDashboardController({FirebaseFirestore? firestore, required UserProfileService profileService})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        _profileService = profileService {
    // initialize from current user and start listeners
    final user = FirebaseAuth.instance.currentUser;
    final name = user?.displayName?.trim();
    if (name != null && name.isNotEmpty) {
      displayName = name;
    }
    profilePhotoUrl = FirebaseAuth.instance.currentUser?.photoURL?.trim() ?? '';
    _listenTrainerData();
  }

  final FirebaseFirestore _firestore;

  String displayName = 'Trainer';
  String profilePhotoUrl = '';
  int currentTabIndex = 0;
  bool isLoading = true;
  bool isSavingProfile = false;
  bool isActionLoading = false;

  Map<String, dynamic> profile = <String, dynamic>{};
  List<Map<String, dynamic>> bookings = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> reviews = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> payouts = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> posts = <Map<String, dynamic>>[];

  int pendingBookingsCount = 0;
  int todaySessionsCount = 0;
  double monthlyIncome = 0.0;
  double avgRating = 0.0;
  int totalReviews = 0;

  final sessionPriceController = TextEditingController();
  final bioController = TextEditingController();
  final specializationController = TextEditingController();
  final languagesController = TextEditingController();
  final sessionLocationController = TextEditingController();
  final payoutAmountController = TextEditingController();
  final postTitleController = TextEditingController();
  final postCaptionController = TextEditingController();
  final postTagsController = TextEditingController();

  bool isUploadingPostImage = false;
  bool isCreatingPost = false;
  String draftPostImageUrl = '';
  String selectedPostCategory = 'Workout';

  static const List<String> postCategories = [
    'Workout',
    'Nutrition',
    'Mindset',
    'Progress',
    'Announcement',
  ];

  Map<String, Map<String, dynamic>> availability = <String, Map<String, dynamic>>{};
  final _subs = <StreamSubscription<dynamic>>[];
  final _picker = ImagePicker();
  final _supabase = Supabase.instance.client;

  @override
  void dispose() {
    for (final sub in _subs) {
      sub.cancel();
    }
    sessionPriceController.dispose();
    bioController.dispose();
    specializationController.dispose();
    languagesController.dispose();
    sessionLocationController.dispose();
    payoutAmountController.dispose();
    postTitleController.dispose();
    postCaptionController.dispose();
    postTagsController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get pendingBookings {
    return bookings.where((b) {
      final status = (b['status'] ?? '').toString().toLowerCase();
      return status == 'pending' || status == 'requested';
    }).toList();
  }

  List<Map<String, dynamic>> get upcomingBookings {
    final now = DateTime.now();
    return bookings.where((b) {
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
    final sorted = posts.toList(growable: false);
    sorted.sort(
      (a, b) => _toEpochMs(
        b['createdAt'] ?? b['createdAtClient'],
      ).compareTo(_toEpochMs(a['createdAt'] ?? a['createdAtClient'])),
    );
    return sorted;
  }

  List<Map<String, dynamic>> get bookingRequests {
    return bookings.where((b) {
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
    return bookings.where((b) {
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
    return availability.values.where((day) => day['enabled'] == true).length;
  }

  int get activePostsCount {
    return posts.where((post) => post['isActive'] != false).length;
  }

  Future<void> saveProfile() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    if (isSavingProfile) return;

    isSavingProfile = true;
    notifyListeners();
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

      showAppSnackBar('Profile saved', 'Trainer profile updated successfully.');
    } catch (_) {
      showAppSnackBar('Save failed', 'Could not update trainer profile.');
    } finally {
      isSavingProfile = false;
      notifyListeners();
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

    final current = Map<String, dynamic>.from(availability[day] ?? {});
    current['enabled'] = enabled;
    current['date'] = date ?? (current['date'] ?? '');
    current['start'] = start ?? (current['start'] ?? '09:00');
    current['end'] = end ?? (current['end'] ?? '18:00');
    availability[day] = current;

    await _firestore.collection('trainerProfiles').doc(uid).set({
      'availability': availability,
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
      showAppSnackBar('Invalid amount', 'Enter a valid payout amount.');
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
      showAppSnackBar('Payout requested', 'Your withdrawal request was submitted.');
    } catch (_) {
      showAppSnackBar('Request failed', 'Could not submit payout request.');
    }
  }

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
    navigateToNamedAndRemoveAll(Routes.LOGIN);
  }

  Future<void> pickAndUploadPostImage() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null || isUploadingPostImage) return;

    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1600,
      maxHeight: 1600,
    );

    if (picked == null) return;

    isUploadingPostImage = true;
    notifyListeners();
    try {
      final bytes = await picked.readAsBytes();
      final ext = picked.path.split('.').last.toLowerCase();
      final safeExt = ext.isEmpty ? 'jpg' : ext;
      final path =
          'trainer-posts/${uid}_${DateTime.now().millisecondsSinceEpoch}.$safeExt';

      await _supabase.storage
          .from('images')
          .uploadBinary(
            path,
            bytes,
            fileOptions: FileOptions(
              upsert: true,
              contentType: _contentTypeFor(safeExt),
            ),
          );

        draftPostImageUrl = _supabase.storage
          .from('images')
          .getPublicUrl(path);
        showAppSnackBar('Image uploaded', 'Post image is ready.');
        notifyListeners();
    } catch (_) {
      showAppSnackBar('Upload failed', 'Could not upload the post image.');
    } finally {
      isUploadingPostImage = false;
      notifyListeners();
    }
  }

  void clearPostDraft() {
    postTitleController.clear();
    postCaptionController.clear();
    postTagsController.clear();
    selectedPostCategory = postCategories.first;
    draftPostImageUrl = '';
    notifyListeners();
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
    selectedPostCategory = category;
    return createPost(selectedDate: selectedDate);
  }

  Future<bool> createPost({DateTime? selectedDate}) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null || isCreatingPost) return false;

    final title = postTitleController.text.trim();
    final caption = postCaptionController.text.trim();
    if (title.isEmpty && caption.isEmpty) {
      showAppSnackBar('Missing content', 'Add a title or caption for your post.');
      return false;
    }

    isCreatingPost = true;
    notifyListeners();
    try {
      final date = selectedDate ?? DateTime.now();
      await _firestore.collection('trainerPosts').add({
        'trainerId': uid,
        'trainerName': displayName,
        'trainerPhotoUrl': profilePhotoUrl,
        'title': title,
        'caption': caption,
        'category': selectedPostCategory,
        'tags': _splitCsv(postTagsController.text),
        'imageUrl': draftPostImageUrl,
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
      showAppSnackBar('Post published', 'Your trainer post is now live.');
      return true;
    } catch (_) {
      showAppSnackBar('Post failed', 'Could not publish this post.');
      return false;
    } finally {
      isCreatingPost = false;
      notifyListeners();
    }
  }

  Future<void> togglePostVisibility(Map<String, dynamic> post) async {
    if (isActionLoading) return;
    final postId = post['id']?.toString();
    if (postId == null || postId.isEmpty) return;

    isActionLoading = true;
    notifyListeners();
    try {
      final isActive = post['isActive'] != false;
      await _firestore.collection('trainerPosts').doc(postId).set({
        'isActive': !isActive,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      showAppSnackBar(
        isActive ? 'Post archived' : 'Post activated',
        isActive ? 'This post is now hidden from your public feed.' : 'This post is visible again.',
      );
    } catch (_) {
      showAppSnackBar('Update failed', 'Could not update post visibility.');
    } finally {
      isActionLoading = false;
      notifyListeners();
    }
  }

  Future<void> deletePost(Map<String, dynamic> post) async {
    if (isActionLoading) return;
    final postId = post['id']?.toString();
    if (postId == null || postId.isEmpty) return;

    isActionLoading = true;
    notifyListeners();
    try {
      await _firestore.collection('trainerPosts').doc(postId).delete();
      showAppSnackBar('Post deleted', 'Trainer post removed successfully.');
    } catch (_) {
      showAppSnackBar('Delete failed', 'Could not delete this post.');
    } finally {
      isActionLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateProfilePhoto() async {
    try {
      final ok = await _profileService.pickAndUploadProfilePhoto();
      if (ok) {
        profilePhotoUrl = _profileService.photoUrl.value;
        notifyListeners();
        final uid = FirebaseAuth.instance.currentUser?.uid;
        if (uid != null && uid.isNotEmpty) {
          await _firestore.collection('trainerProfiles').doc(uid).set({
            'photoUrl': profilePhotoUrl,
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        }
      }
    } catch (_) {
      showAppSnackBar('Photo update failed', 'Could not update trainer photo.');
    }
  }

  void changeTab(int index) {
    currentTabIndex = index;
    notifyListeners();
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
      isLoading = false;
      notifyListeners();
      return;
    }

    _subs.add(
      _firestore.collection('users').doc(uid).snapshots().listen((doc) {
        if (!doc.exists) return;
        final data = doc.data() ?? {};
        final name = (data['name'] ?? data['fullName'] ?? '').toString().trim();
        if (name.isNotEmpty) {
          displayName = name;
        }
        final docPhoto = (data['photoUrl'] ?? '').toString().trim();
        if (docPhoto.isNotEmpty) {
          profilePhotoUrl = docPhoto;
        }
        notifyListeners();
      }),
    );

    _subs.add(
      _firestore.collection('trainerProfiles').doc(uid).snapshots().listen((
        doc,
      ) {
        final data = doc.data() ?? {};
        profile = Map<String, dynamic>.from(data);
        final profilePhoto = (data['photoUrl'] ?? '').toString().trim();
        if (profilePhoto.isNotEmpty) {
          profilePhotoUrl = profilePhoto;
        }
        bioController.text = (data['bio'] ?? '').toString();
        sessionPriceController.text = (data['sessionPrice'] ?? '').toString();
        specializationController.text = _joinCsv(data['specializations']);
        languagesController.text = _joinCsv(data['languages']);
        sessionLocationController.text = _joinCsv(data['sessionLocations']);

        final rawAvailability = data['availability'];
        if (rawAvailability is Map) {
          availability = Map<String, Map<String, dynamic>>.from(
            rawAvailability.map((key, value) {
              final dayKey = key.toString();
              final dayValue =
                  value is Map
                      ? Map<String, dynamic>.from(value)
                      : <String, dynamic>{};
              return MapEntry(dayKey, dayValue);
            }),
          );
        }
        notifyListeners();
      }),
    );

    _subs.add(
      _firestore
          .collection('bookings')
          .where('trainerId', isEqualTo: uid)
          .limit(200)
          .snapshots()
          .listen((snap) {
            bookings = snap.docs.map((d) => {'id': d.id, ...d.data()}).toList();
            _recomputeBookingKpis();
            notifyListeners();
          }, onError: (_) {}),
    );

    _subs.add(
      _firestore
          .collection('reviews')
          .where('trainerId', isEqualTo: uid)
          .limit(100)
          .snapshots()
          .listen((snap) {
            reviews = snap.docs.map((d) => {'id': d.id, ...d.data()}).toList();
            _recomputeRatings();
            notifyListeners();
          }, onError: (_) {}),
    );

    _subs.add(
      _firestore
          .collection('payouts')
          .where('trainerId', isEqualTo: uid)
          .limit(100)
          .snapshots()
          .listen((snap) {
            payouts = snap.docs.map((d) => {'id': d.id, ...d.data()}).toList();
            notifyListeners();
          }, onError: (_) {}),
    );

    _subs.add(
      _firestore
          .collection('trainerPosts')
          .where('trainerId', isEqualTo: uid)
          .limit(100)
          .snapshots()
          .listen((snap) {
            final mapped = snap.docs
                .map((d) => {'id': d.id, ...d.data()})
                .toList(growable: false);
            mapped.sort(
              (a, b) => _toEpochMs(
                b['createdAt'] ?? b['createdAtClient'],
              ).compareTo(_toEpochMs(a['createdAt'] ?? a['createdAtClient'])),
            );
            posts = mapped;
            notifyListeners();
          }, onError: (_) {}),
    );

    Future<void>.delayed(const Duration(milliseconds: 500), () {
      isLoading = false;
      notifyListeners();
    });
  }

  void _recomputeBookingKpis() {
    pendingBookingsCount =
        bookings.where((b) {
          final status = (b['status'] ?? '').toString().toLowerCase();
          return status == 'pending' || status == 'requested';
        }).length;

    final now = DateTime.now();
    todaySessionsCount =
      bookings.where((b) {
          final dt = _toDateTime(b['scheduledAt'] ?? b['sessionAt']);
          if (dt == null) return false;
          return dt.year == now.year &&
              dt.month == now.month &&
              dt.day == now.day;
        }).length;

    final startOfMonth = DateTime(now.year, now.month, 1);
    monthlyIncome = bookings.fold(0.0, (runningTotal, booking) {
      final status = (booking['status'] ?? '').toString().toLowerCase();
      if (status != 'completed' && booking['paid'] != true) {
        return runningTotal;
      }

      final dt = _toDateTime(booking['scheduledAt'] ?? booking['sessionAt']);
      if (dt != null && dt.isBefore(startOfMonth)) return runningTotal;

      final amount = _toDouble(booking['amount'] ?? booking['price']);
      return runningTotal + amount;
    });
    notifyListeners();
  }

  void _recomputeRatings() {
    totalReviews = reviews.length;
    if (reviews.isEmpty) {
      avgRating = 0;
      notifyListeners();
      return;
    }

    final values =
        reviews.map((r) => _toDouble(r['rating'])).where((v) => v > 0).toList();
    if (values.isEmpty) {
      avgRating = 0;
      notifyListeners();
      return;
    }

    avgRating = values.reduce((a, b) => a + b) / values.length;
    notifyListeners();
  }

  Future<void> _setBookingStatus(
    Map<String, dynamic> booking,
    String status, {
    String? reason,
  }) async {
    if (isActionLoading) return;
    final bookingId = booking['id']?.toString();
    if (bookingId == null || bookingId.isEmpty) return;

    isActionLoading = true;
    notifyListeners();
    try {
      await _firestore.collection('bookings').doc(bookingId).set({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
        'updatedBy': FirebaseAuth.instance.currentUser?.uid,
        if (reason != null) 'statusReason': reason,
      }, SetOptions(merge: true));
      showAppSnackBar('Booking updated', 'Status set to $status.');
    } catch (_) {
      showAppSnackBar('Action failed', 'Could not update this booking.');
    } finally {
      isActionLoading = false;
      notifyListeners();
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
