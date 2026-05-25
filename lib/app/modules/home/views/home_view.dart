import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/app_providers.dart';

import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';
import 'package:gym_trainer/app/modules/favorite/views/favorite_view.dart' show FavouriteView;
import 'package:gym_trainer/app/modules/profile/views/profile_screen.dart' show ProfileScreen;
import 'package:gym_trainer/app/modules/messaging/views/messaging_screen.dart' show MessagingScreen;
import '../controllers/home_controller.dart';
import '../../../../config/glass_ui.dart';

class HomeView extends ConsumerWidget {
  const HomeView({super.key});

  // ─── Design Tokens ────────────────────────────────────────────────────────
  static const Color ink = Color(0xFF0A0A0F);
  static const Color surface = Color(0xFF111118);
  static const Color card = Color(0xFF17171F);
  static const Color raised = Color(0xFF1E1E28);
  static const Color stroke = Color(0xFF2A2A36);
  static const Color neon = Color(0xFFCBFF47); // electric lime
  static const Color coral = Color(0xFFFF5C5C);
  static const Color sky = Color(0xFF5CE8FF);
  static const Color lilac = Color(0xFFA78BFA);
  static const Color muted = Color(0xFF6B6B7E);
  static const Color transparent = Color(0x00000000);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(homeControllerProvider);
    final iconList = [
      CupertinoIcons.bolt,
      CupertinoIcons.heart_fill,
      CupertinoIcons.chat_bubble_fill,
      CupertinoIcons.person_fill,
    ];
    final labelList = ['Home', 'Favorite', 'Messages', 'Profile'];

    final pages = [
      _buildHomeTab(context, ref, controller),
      const FavouriteView(),
      const MessagingScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: true,
        body: Stack(
          children: [
            Positioned.fill(child: trainerBackground()),
            IndexedStack(index: controller.currentIndex, children: pages),
          ],
        ),
        bottomNavigationBar: AnimatedBottomNavigationBar.builder(
          backgroundColor: surface,
          itemCount: iconList.length,
          tabBuilder: (int index, bool isActive) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: isActive ? HomeView.neon : Colors.transparent,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      iconList[index],
                      size: 22,
                      color: isActive ? HomeView.ink : HomeView.muted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    labelList[index],
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                      color: isActive ? HomeView.neon : HomeView.muted,
                    ),
                  ),
                ],
              ),
            );
          },
          activeIndex: controller.currentIndex,
          gapLocation: GapLocation.none,
          notchSmoothness: NotchSmoothness.softEdge,
          leftCornerRadius: 28,
          rightCornerRadius: 28,
          height: 82,
          splashColor: HomeView.neon.withValues(alpha: 0.12),
          onTap: controller.changeTab,
        ),
    );
  }

  Widget _buildHomeTab(BuildContext context, WidgetRef ref, HomeController controller) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        _buildSliverHeader(ref, controller),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              const SizedBox(height: 28),
              _buildGreeting(ref, controller),
              const SizedBox(height: 24),
              _buildSearchBar(ref, controller),
              const SizedBox(height: 32),
              _buildQuickActions(context, ref, controller),
              const SizedBox(height: 32),
              _buildCategoryTabs(ref, controller),
              const SizedBox(height: 32),
              _buildUpcomingSessionsSection(context, ref, controller),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildLabel(
                    ref,
                    controller,
                    '${['Strength','Yoga','Cardio','Boxing','Swim'][controller.selectedCategoryIndex]} Trainers',
                    onSeeAll: controller.navigateToSearch,
                  ),
                  const SizedBox(height: 16),
                  _buildTrainersList(ref, controller),
                  const SizedBox(height: 24),
                  _buildTrainerFeedSection(context, ref, controller),
                  const SizedBox(height: 24),
                  _buildStatsRow(ref, controller),
                  const SizedBox(height: 24),
                  _buildSpecialOfferCard(ref, controller),
                  const SizedBox(height: 100),
                ],
              ),
            ]),
          ),
        ),
      ],
    );
  }

  // ─── Sliver App Bar ───────────────────────────────────────────────────────
  Widget _buildSliverHeader(WidgetRef ref, HomeController controller) {
    return SliverAppBar(
      backgroundColor: HomeView.ink,
      expandedHeight: 0,
      floating: false,
      pinned: true,
      toolbarHeight: 82,
      flexibleSpace: FlexibleSpaceBar(
        background: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              children: [
                // Avatar
                _buildAvatar(ref, controller),
                const Spacer(),
                _buildIconBtn(
                  CupertinoIcons.bell,
                  controller.unreadNotificationsCount,
                  controller.navigateToNotifications,
                ),
                const SizedBox(width: 10),
                _buildIconBtn(
                  CupertinoIcons.chat_bubble,
                  controller.unreadMessagesCount,
                  controller.navigateToMessages,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(WidgetRef ref, HomeController controller) {
    final photoUrl = controller.userPhotoUrl;
    final initial = controller.userInitial;
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: HomeView.neon, width: 2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: photoUrl.isNotEmpty
            ? CachedNetworkImage(
                imageUrl: photoUrl,
                fit: BoxFit.cover,
                memCacheWidth: 156,
                memCacheHeight: 156,
                fadeInDuration: const Duration(milliseconds: 120),
                errorWidget: (_, __, ___) => _buildAvatarFallback(initial),
              )
            : _buildAvatarFallback(initial),
      ),
    );
  }

  Widget _buildAvatarFallback(String initial) {
    return Container(
      color: HomeView.raised,
      child: Center(
        child: Text(
          initial,
          style: const TextStyle(
            color: HomeView.neon,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  Widget _buildIconBtn(IconData icon, int badge, VoidCallback onTap) {
    final count = badge;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: HomeView.raised,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(icon, color: Colors.white70, size: 22),
            if (count > 0)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: const BoxDecoration(
                    color: HomeView.coral,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      count > 9 ? '9+' : '$count',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ─── Greeting ─────────────────────────────────────────────────────────────
  Widget _buildGreeting(WidgetRef ref, HomeController controller) {
    final name = controller.userName;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: 'Hey, $name ',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const TextSpan(text: '👋', style: TextStyle(fontSize: 26)),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Ready to crush it today?',
          style: TextStyle(color: HomeView.muted, fontSize: 15, letterSpacing: 0.2),
        ),
      ],
    );
  }

  // ─── Search Bar (simplified for analysis) ─────────────────────────────────
  Widget _buildSearchBar(WidgetRef ref, HomeController controller) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              onChanged: controller.updateSearchQuery,
              decoration: const InputDecoration(border: InputBorder.none),
            ),
          ),
        ],
      ),
    );
  }
  // ─── Stats Row ────────────────────────────────────────────────────────────
  Widget _buildStatsRow(WidgetRef ref, HomeController controller) {
    return Row(
        children: [
          _buildStatChip(
            CupertinoIcons.flame,
            '${controller.streak}',
            'Streak',
            HomeView.coral,
            onTap: controller.navigateToStreakDetails,
          ),
          const SizedBox(width: 12),
          _buildStatChip(
            CupertinoIcons.sportscourt,
            '${controller.sessionsCount}',
            'Sessions',
            HomeView.sky,
            onTap: controller.navigateToSessionsDetails,
          ),
          const SizedBox(width: 12),
          _buildStatChip(
            CupertinoIcons.rosette,
            '${controller.goalsCount}',
            'Goals',
            HomeView.neon,
            onTap: controller.navigateToGoalsDetails,
          ),
        ],
      );
  }

  Widget _buildStatChip(
    IconData icon,
    String value,
    String label,
    Color accent, {
    VoidCallback? onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                      decoration: BoxDecoration(
                        color: HomeView.card,
            borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: HomeView.stroke),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: accent, size: 20),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(label, style: TextStyle(color: HomeView.muted, fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Category Tabs ────────────────────────────────────────────────────────
  Widget _buildCategoryTabs(WidgetRef ref, HomeController controller) {
    final categories = [
      {'icon': CupertinoIcons.sportscourt, 'label': 'Strength'},
      {'icon': CupertinoIcons.person_2, 'label': 'Yoga'},
      {'icon': CupertinoIcons.bolt, 'label': 'Cardio'},
      {'icon': CupertinoIcons.hand_raised, 'label': 'Boxing'},
      {'icon': CupertinoIcons.drop, 'label': 'Swim'},
    ];

    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final isSelected = controller.selectedCategoryIndex == index;
          return GestureDetector(
            onTap: () => controller.selectCategory(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 0,
              ),
              decoration: BoxDecoration(
                color: isSelected ? HomeView.neon : HomeView.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: isSelected ? HomeView.neon : HomeView.stroke),
              ),
              child: Row(
                children: [
                  Icon(
                    categories[index]['icon'] as IconData,
                    color: isSelected ? HomeView.ink : HomeView.muted,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    categories[index]['label'] as String,
                    style: TextStyle(
                      color: isSelected ? HomeView.ink : Colors.white70,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ─── Upcoming Sessions ────────────────────────────────────────────────────
  Widget _buildUpcomingSessionsSection(BuildContext context, WidgetRef ref, HomeController controller) {
    if (controller.upcomingBookings.isEmpty) return const SizedBox.shrink();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLabel(ref, controller,
            'Upcoming Sessions',
            onSeeAll: () => Navigator.of(context).pushNamed('/all-sessions'),
          ),
          const SizedBox(height: 16),
          ...controller.upcomingBookings
              .take(2)
              .map(
                (booking) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: RepaintBoundary(child: _buildSessionCard(context, ref, controller, booking)),
                ),
              ),
          const SizedBox(height: 28),
        ],
      );
  }

  Widget _buildSessionCard(BuildContext context, WidgetRef ref, HomeController controller, Map<String, dynamic> booking) {
    final isConfirmed = booking['status'] == 'confirmed';
    // Support both BookingsService key names and legacy keys.
    final title =
        (booking['specialty'] ?? booking['sessionType'] ?? '') as String;
    final trainerName =
        (booking['trainer'] ?? booking['trainerName'] ?? '') as String;
    final portrait = booking['portrait'] as int?;

    return GestureDetector(
      onTap: () => Navigator.of(context).pushNamed('/all-sessions'),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isConfirmed ? HomeView.neon.withValues(alpha: 0.08) : HomeView.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isConfirmed ? HomeView.neon.withValues(alpha: 0.4) : HomeView.stroke,
          ),
        ),
        child: Row(
          children: [
            // Trainer avatar or sport icon
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child:
                  portrait != null
                      ? CachedNetworkImage(
                        imageUrl:
                            'https://randomuser.me/api/portraits/men/$portrait.jpg',
                        width: 52,
                        height: 52,
                        fit: BoxFit.cover,
                        memCacheWidth: 104,
                        memCacheHeight: 104,
                        fadeInDuration: const Duration(milliseconds: 120),
                        errorWidget: (_, __, ___) => _sessionIcon(isConfirmed),
                      )
                      : _sessionIcon(isConfirmed),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'with $trainerName',
                    style: TextStyle(color: HomeView.muted, fontSize: 12),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isConfirmed ? HomeView.neon : HomeView.raised,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    booking['date'] ?? '',
                    style: TextStyle(
                      color: isConfirmed ? HomeView.ink : Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  booking['time'] ?? '',
                  style: const TextStyle(color: Colors.white60, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _sessionIcon(bool isConfirmed) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: isConfirmed ? HomeView.neon.withValues(alpha: 0.15) : HomeView.raised,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(
        CupertinoIcons.sportscourt,
        color: isConfirmed ? HomeView.neon : HomeView.muted,
        size: 24,
      ),
    );
  }

  // ─── Section Label ────────────────────────────────────────────────────────
  Widget _buildLabel(WidgetRef ref, HomeController controller, String title, {VoidCallback? onSeeAll}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
        GestureDetector(
          onTap: onSeeAll,
            child: Text(
            'See all',
            style: TextStyle(
              color: HomeView.neon,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // ─── Trainers List ────────────────────────────────────────────────────────
  Widget _buildTrainersList(WidgetRef ref, HomeController controller) {
    return SizedBox(
      height: 224,
      child: Builder(builder: (_) {
        final trainers = controller.filteredTrainers;
        if (trainers.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(CupertinoIcons.person_2, color: HomeView.muted, size: 32),
                const SizedBox(height: 8),
                Text(
                  'No trainers found',
                  style: TextStyle(color: HomeView.muted, fontSize: 13),
                ),
              ],
            ),
          );
        }
          return ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: trainers.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder:
                (_, i) => RepaintBoundary(child: _buildTrainerCard(ref, controller, trainers[i])),
          );
      }),
    );
  }

  Widget _buildTrainerCard(WidgetRef ref, HomeController controller, Map<String, dynamic> trainer) {
    final isAvailable = trainer['isAvailable'] == true;
    final favSvc = ref.watch(favouritesServiceProvider);
    final trainerName = trainer['name'] as String? ?? '';

    return GestureDetector(
      onTap: () => controller.navigateToTrainerDetails(trainer),
      child: Container(
        width: 148,
        decoration: BoxDecoration(
          color: HomeView.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: HomeView.stroke),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Image area
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                    child: Container(
                    height: 96,
                    width: double.infinity,
                    color: HomeView.raised,
                    child: CachedNetworkImage(
                      imageUrl: trainer['image'] ?? '',
                      fit: BoxFit.cover,
                      memCacheWidth: 320,
                      memCacheHeight: 208,
                      fadeInDuration: const Duration(milliseconds: 120),
                      errorWidget:
                          (_, __, ___) => Center(
                                    child: Icon(
                                      CupertinoIcons.person_fill,
                                      color: HomeView.muted,
                                      size: 36,
                                    ),
                          ),
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: isAvailable ? HomeView.neon : HomeView.raised,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(
                            color: isAvailable ? HomeView.ink : HomeView.muted,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                          Text(
                            isAvailable ? 'Open' : 'Busy',
                            style: TextStyle(
                              color: isAvailable ? HomeView.ink : HomeView.muted,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                // Heart / favourite button
                Positioned(
                  top: 6,
                  right: 6,
                  child: Builder(builder: (_) {
                    final isFav = favSvc.isFavourite(trainerName);
                    return GestureDetector(
                      onTap: () => favSvc.toggle(trainer),
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                            color: isFav
                              ? HomeView.coral.withValues(alpha: 0.9)
                              : Colors.black.withValues(alpha: 0.45),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isFav ? CupertinoIcons.heart_fill : CupertinoIcons.heart,
                          color: Colors.white,
                          size: 14,
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
            // Info
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    trainer['name'] ?? '',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    trainer['specialty'] ?? '',
                    style: TextStyle(color: HomeView.muted, fontSize: 11),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(CupertinoIcons.star_fill, color: HomeView.neon, size: 13),
                          const SizedBox(width: 3),
                          Text(
                            '${trainer['rating']}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '\$${trainer['pricePerHour']}/h',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    decoration: BoxDecoration(
                      color: HomeView.neon.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(color: HomeView.neon.withValues(alpha: 0.25)),
                    ),
                    child: const Text(
                      'View Profile →',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: HomeView.neon,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrainerFeedSection(BuildContext context, WidgetRef ref, HomeController controller) {
    final posts = controller.latestTrainerPosts;
    if (posts.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(ref, controller, 'Trainer Feed'),
        const SizedBox(height: 14),
        SizedBox(
          height: 240,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: posts.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, i) => RepaintBoundary(child: _buildPostCard(context, ref, controller, posts[i])),
          ),
        ),
      ],
    );
  }

  Widget _buildPostCard(BuildContext context, WidgetRef ref, HomeController controller, Map<String, dynamic> post) {
    final trainerName =
        (post['trainerName'] ?? post['authorName'] ?? 'Trainer').toString();
    final trainerId = (post['trainerId'] ?? post['authorId'] ?? '').toString();

    // Try to find the full trainer profile from the catalog
    Map<String, dynamic>? trainerProfile;
    if (trainerId.isNotEmpty) {
      final matches = controller.trainerCatalog.where(
        (t) => (t['trainerId'] ?? t['id']).toString() == trainerId,
      );
      trainerProfile = matches.isNotEmpty ? matches.first : null;
    }

    if (trainerProfile == null) {
      final matches = controller.trainerCatalog.where(
        (t) => _normalizeName(t['name']?.toString() ?? '') == _normalizeName(trainerName),
      );
      trainerProfile = matches.isNotEmpty ? matches.first : null;
    }

    // Use post data as fallback if trainer profile not found
    final trainer = trainerProfile ?? post;
    final name = (trainer['name'] ?? trainerName).toString();
    final specialty = (trainer['specialty'] ?? 'Fitness').toString();
    final price = (trainer['pricePerHour'] ?? 45).toString();
    final imageUrl = (trainer['image'] ?? trainer['imageUrl'] ?? '').toString();

    // Get date from post if available, otherwise use today
    final DateTime sessionDate = _parseDate(post['date']) ?? DateTime.now();
    final String dateStr = _formatDate(sessionDate);
    final String timeStr = _formatTime(post['time'] ?? '07:00 AM');
    final String sessionType = (post['sessionType'] ?? '1-on-1').toString();

    return GestureDetector(
      onTap: () => controller.navigateToTrainerFromPost(post),
      child: Container(
        width: 340,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
        decoration: BoxDecoration(
          color: HomeView.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: HomeView.stroke),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // ─── Header: Avatar + Info + Open Button ──────────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: HomeView.raised,
                    border: Border.all(color: HomeView.stroke),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child:
                        imageUrl.isNotEmpty
                            ? CachedNetworkImage(
                              imageUrl: imageUrl,
                              fit: BoxFit.cover,
                              errorWidget:
                                  (_, __, ___) => const Center(
                                    child: Icon(
                                      CupertinoIcons.person_fill,
                                      color: Colors.white54,
                                      size: 28,
                                    ),
                                  ),
                            )
                            : const Center(
                              child: Icon(
                                CupertinoIcons.person_fill,
                                color: Colors.white54,
                                size: 28,
                              ),
                            ),
                  ),
                ),
                const SizedBox(width: 12),
                // Name & Specialty
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        specialty,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: HomeView.muted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Open Button
                GestureDetector(
                  onTap: () => controller.navigateToTrainerFromPost(post),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: HomeView.transparent,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: HomeView.neon),
                    ),
                    child: const Text(
                      'Open',
                      style: TextStyle(
                        color: HomeView.neon,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // ─── Date, Time & Session Type ───────────────────────────
            Row(
              children: [
                // Date
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(CupertinoIcons.calendar, color: HomeView.muted, size: 14),
                    const SizedBox(width: 4),
                    Text(dateStr, style: TextStyle(color: HomeView.muted, fontSize: 11)),
                  ],
                ),
                const SizedBox(width: 16),
                // Time
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(CupertinoIcons.clock, color: HomeView.muted, size: 14),
                    const SizedBox(width: 4),
                    Text(timeStr, style: TextStyle(color: HomeView.muted, fontSize: 11)),
                  ],
                ),
                const SizedBox(width: 16),
                // Session Type
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(CupertinoIcons.person_2, color: HomeView.muted, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      sessionType,
                      style: TextStyle(color: HomeView.muted, fontSize: 11),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),

            // ─── Price & Spots ───────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '\$$price/session',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '1 spot left',
                      style: TextStyle(
                        color: HomeView.neon,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                // Book Session Button
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).pushNamed('/book-session', arguments: trainer);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: HomeView.neon,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'Book Session',
                      style: TextStyle(
                        color: HomeView.ink,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  DateTime? _parseDate(dynamic dateVal) {
    if (dateVal == null) return null;
    if (dateVal is DateTime) return dateVal;
    if (dateVal is String) {
      try {
        return DateTime.parse(dateVal);
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  String _formatTime(dynamic timeVal) {
    if (timeVal is String) return timeVal;
    return '7:00 AM';
  }

  String _normalizeName(String name) {
    return name.toLowerCase().replaceAll(RegExp(r'\s+'), '');
  }

  // ─── Quick Actions ────────────────────────────────────────────────────────
  Widget _buildQuickActions(BuildContext context, WidgetRef ref, HomeController controller) {
    final actions = [
      {
        'icon': CupertinoIcons.calendar,
        'label': 'Book',
        'color': HomeView.neon,
        'onTap': controller.navigateToBook,
      },
      {
        'icon': CupertinoIcons.time,
        'label': 'History',
        'color': HomeView.sky,
        'onTap': controller.navigateToHistory,
      },
      {
        'icon': CupertinoIcons.creditcard,
        'label': 'Payment',
        'color': HomeView.lilac,
        'onTap': controller.navigateToPayment,
      },
      {
        'icon': CupertinoIcons.headphones,
        'label': 'Support',
        'color': HomeView.coral,
        'onTap': () => _showSupportSheet(context),
      },
    ];

    return Row(
      children:
          actions.map((action) {
            final accent = action['color'] as Color;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: action == actions.last ? 0 : 10,
                ),
                child: GestureDetector(
                  onTap: action['onTap'] as VoidCallback,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: HomeView.card,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: HomeView.stroke),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            action['icon'] as IconData,
                            color: accent,
                            size: 20,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          action['label'] as String,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
    );
  }

  // ─── Special Offer Card ───────────────────────────────────────────────────
  Widget _buildSpecialOfferCard(WidgetRef ref, HomeController controller) {
    if (!controller.promoActive) return const SizedBox.shrink();
    return GestureDetector(
      onTap: controller.claimPromo,
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: HomeView.neon,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: HomeView.ink.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        controller.promoLabel,
                        style: const TextStyle(
                          color: HomeView.ink,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      controller.promoTitle,
                      style: const TextStyle(
                        color: HomeView.ink,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        height: 1.15,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: HomeView.ink,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Claim Now →',
                        style: TextStyle(
                          color: HomeView.neon,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Opacity(
                opacity: 0.2,
                child: Text(
                  controller.promoDiscount,
                  style: const TextStyle(
                    color: HomeView.ink,
                    fontSize: 56,
                    fontWeight: FontWeight.w900,
                    height: 0.9,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }

  // ─── Support Bottom Sheet ─────────────────────────────────────────────────
  void _showSupportSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: HomeView.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
        decoration: const BoxDecoration(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // drag handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: HomeView.stroke,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Contact Support',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Our team is available 24 / 7 to help you.',
              style: TextStyle(color: HomeView.muted, fontSize: 14),
            ),
            const SizedBox(height: 24),
            _supportTile(
              icon: CupertinoIcons.chat_bubble_text,
              label: 'Live Chat',
              sub: 'Avg. response < 2 min',
              accent: HomeView.sky,
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed('/message-screen');
              },
            ),
            const SizedBox(height: 12),
            _supportTile(
              icon: CupertinoIcons.envelope,
              label: 'Email Us',
              sub: 'support@gymtrainer.app',
              accent: HomeView.lilac,
              onTap: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('support@gymtrainer.app'),
                    backgroundColor: HomeView.card,
                    behavior: SnackBarBehavior.floating,
                    margin: const EdgeInsets.all(16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    action: SnackBarAction(label: 'Copy', onPressed: () {}),
                  ),
                );
              },
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _supportTile({
    required IconData icon,
    required String label,
    required String sub,
    required Color accent,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
          color: HomeView.raised,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: HomeView.stroke),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: accent, size: 20),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(sub, style: TextStyle(color: HomeView.muted, fontSize: 12)),
              ],
            ),
            const Spacer(),
            Icon(CupertinoIcons.chevron_right, color: HomeView.muted, size: 16),
          ],
        ),
      ),
    );
  }
}
