import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_trainer/app/modules/home/controllers/home_controller.dart';
import 'package:gym_trainer/app/services/bookings_service.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeControllerProvider);
    final ctrl = ref.read(homeControllerProvider.notifier);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTopRow(ref),
            const SizedBox(height: 18),
            _buildGreeting(state),
            const SizedBox(height: 18),
            _buildSearchBar(ref),
            const SizedBox(height: 20),
            _buildSectionHeader('Upcoming Sessions', () => ctrl.navigateToHistory()),
            const SizedBox(height: 12),
            _buildUpcomingSessions(ref),
            const SizedBox(height: 20),
            _buildSectionHeader('Top Trainers', () => ctrl.navigateToSearch()),
            const SizedBox(height: 12),
            _buildTrainersList(ref),
          ],
        ),
      ),
    );
  }

  Widget _buildTopRow(WidgetRef ref) {
    final state = ref.watch(homeControllerProvider);
    final ctrl = ref.read(homeControllerProvider.notifier);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        CircleAvatar(
          radius: 22,
          child: Text(state.userInitial.isNotEmpty ? state.userInitial : 'U'),
        ),
        Row(
          children: [
            GestureDetector(
              onTap: () => ctrl.navigateToMessages(),
              child: const Padding(
                padding: EdgeInsets.all(8.0),
                child: Icon(CupertinoIcons.chat_bubble, color: Colors.white),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => ctrl.navigateToNotifications(),
              child: const Padding(
                padding: EdgeInsets.all(8.0),
                child: Icon(CupertinoIcons.bell, color: Colors.white),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGreeting(HomeState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Welcome back,', style: TextStyle(color: Colors.white.withOpacity(0.7))),
        const SizedBox(height: 4),
        Text(state.userName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildSearchBar(WidgetRef ref) {
    final ctrl = ref.read(homeControllerProvider.notifier);
    return GestureDetector(
      onTap: () => ctrl.navigateToSearch(),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1C26),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: const [
            Icon(CupertinoIcons.search, color: Colors.white54),
            SizedBox(width: 12),
            Expanded(child: Text('Search trainers...', style: TextStyle(color: Colors.white54))),
            Icon(CupertinoIcons.slider_horizontal_3, color: Colors.white54),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, VoidCallback onTap) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
        GestureDetector(
          onTap: onTap,
          child: const Text('View All', style: TextStyle(color: Colors.white54)),
        ),
      ],
    );
  }

  Widget _buildUpcomingSessions(WidgetRef ref) {
    final bookings = ref.watch(bookingsControllerProvider);
    if (bookings.upcomingBookings.isEmpty) return const SizedBox.shrink();
    return Column(
      children: bookings.upcomingBookings.take(2).map((b) {
        return ListTile(
          title: Text(b['trainer'] ?? '', style: const TextStyle(color: Colors.white)),
          subtitle: Text(b['date'] ?? '', style: const TextStyle(color: Colors.white54)),
          trailing: Text(b['time'] ?? '', style: const TextStyle(color: Colors.white54)),
        );
      }).toList(),
    );
  }

  Widget _buildTrainersList(WidgetRef ref) {
    final state = ref.watch(homeControllerProvider);
    if (state.featuredTrainers.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 180,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: state.featuredTrainers.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, i) {
          final t = state.featuredTrainers[i];
          return Container(
            width: 140,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFF1E1C26), borderRadius: BorderRadius.circular(12)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: t['image'] != null && t['image'] != '' ? Image.network(t['image'], fit: BoxFit.cover) : const Icon(CupertinoIcons.person)),
                const SizedBox(height: 8),
                Text(t['name'] ?? '', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text('\$${t['pricePerHour'] ?? ''}/h', style: const TextStyle(color: Colors.white54)),
              ],
            ),
          );
        },
      ),
    );
  }
}
