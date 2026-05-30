import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';

import 'package:gym_trainer/app/modules/favorite/views/favorite_view.dart';
import 'package:gym_trainer/app/modules/profile/views/profile_screen.dart';
import 'package:gym_trainer/app/modules/messaging/views/messaging_screen.dart';
import '../controllers/home_controller.dart';

class HomeView extends ConsumerWidget {
  const HomeView({super.key, this.shellChild});

  /// Child from [ShellRoute]; tab bodies are managed internally.
  final Widget? shellChild;

  static const Color ink = Color(0xFF0A0A0F);
  static const Color surface = Color(0xFF111118);
  static const Color neon = Color(0xFFCBFF47);
  static const Color muted = Color(0xFF6B6B7E);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(homeControllerProvider);
    final ctrl = ref.read(homeControllerProvider.notifier);

    final pages = [
      _buildHomeBody(ref),
      const FavouriteView(),
      const MessagingScreen(),
      const ProfileScreen(embedded: true),
    ];

    return Scaffold(
      backgroundColor: ink,
      body: pages[controller.currentIndex],
      floatingActionButton: FloatingActionButton(
        onPressed: ctrl.navigateToSearch,
        backgroundColor: neon,
        child: const Icon(CupertinoIcons.search, color: Colors.black),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: AnimatedBottomNavigationBar(
        icons: const [
          CupertinoIcons.bolt,
          CupertinoIcons.heart_fill,
          CupertinoIcons.chat_bubble_fill,
          CupertinoIcons.person_fill,
        ],
        activeIndex: controller.currentIndex,
        gapLocation: GapLocation.center,
        notchSmoothness: NotchSmoothness.softEdge,
        onTap: ctrl.changeTab,
        backgroundColor: surface,
        activeColor: neon,
        inactiveColor: muted,
      ),
    );
  }

  Widget _buildHomeBody(WidgetRef ref) {
    final controller = ref.watch(homeControllerProvider);
    final userName = controller.userName;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Hey, $userName', style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            const Text('Welcome back!', style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 24),
            Expanded(
              child: Center(
                child: Text('Home content', style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
