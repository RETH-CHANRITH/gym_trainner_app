import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/glass_ui.dart';
import '../controllers/admin_dashboard_notifier.dart';
import 'tabs/console_tab.dart';
import 'tabs/users_tab.dart';
import 'tabs/trainer_applications_tab.dart';
import 'tabs/bookings_and_finance_tabs.dart';
import 'tabs/security_tab.dart';

class AdminDashboardView extends ConsumerWidget {
  const AdminDashboardView({super.key});

  // Tab metadata
  static const List<IconData> _tabIcons = [
    Icons.dashboard_customize_rounded,
    Icons.manage_accounts_rounded,
    Icons.event_available_rounded,
    Icons.calendar_today_rounded,
    Icons.security_rounded,
  ];

  static const List<String> _tabLabels = [
    'Console',
    'Users',
    'Trainers',
    'Bookings',
    'Security',
  ];

  static const List<Color> _tabAccents = [
    Color(0xFF38C9FF),
    Color(0xFFC8FF33),
    Color(0xFFFF4F4F),
    Color(0xFFAB7EFF),
    Color(0xFF38C9FF),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(adminDashboardNotifierProvider);
    final notifier = ref.read(adminDashboardNotifierProvider.notifier);
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: Text(
          _tabLabels[state.currentTab],
          style: GoogleFonts.dmSans(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => _showLogoutDialog(context, ref),
            icon: const Icon(Icons.logout_rounded, color: Colors.white),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(child: trainerBackground()),
          IndexedStack(
            index: state.currentTab,
            children: const [
              ConsoleTab(),
              UsersTab(),
              TrainerApplicationsTab(),
              BookingsTab(),
              SecurityTab(),
            ],
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          height: 84,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
          decoration: BoxDecoration(
            color: const Color(0xFF111118),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white.withOpacity(0.06)),
          ),
          child: Row(
            children: List.generate(_tabLabels.length, (index) {
              final isActive = state.currentTab == index;
              return Expanded(
                child: InkWell(
                  onTap: () => notifier.setCurrentTab(index),
                  borderRadius: BorderRadius.circular(14),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOut,
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: isActive ? _tabAccents[index] : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            _tabIcons[index],
                            size: 20,
                            color: isActive ? Colors.black : const Color(0xFF8484A0),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _tabLabels[index],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.dmSans(
                            color: isActive ? _tabAccents[index] : const Color(0xFF8484A0),
                            fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1620),
        title: Text('Logout',
            style: GoogleFonts.dmSans(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
        content: Text('Are you sure you want to logout?',
            style: GoogleFonts.dmSans(fontSize: 14, color: const Color(0xFFB8B8C8))),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Cancel',
                style: GoogleFonts.dmSans(fontWeight: FontWeight.w600, color: const Color(0xFF38C9FF))),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await ref.read(adminDashboardNotifierProvider.notifier).logout();
            },
            child: Text('Logout',
                style: GoogleFonts.dmSans(fontWeight: FontWeight.w600, color: const Color(0xFFFF4F4F))),
          ),
        ],
      ),
    );
  }
}
