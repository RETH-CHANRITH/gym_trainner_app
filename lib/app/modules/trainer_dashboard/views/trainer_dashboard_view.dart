import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/glass_ui.dart';
import '../controllers/trainer_dashboard_controller.dart';

class TrainerDashboardView extends ConsumerWidget {
  const TrainerDashboardView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(trainerDashboardControllerProvider);
    final controller = ref.read(trainerDashboardControllerProvider.notifier);

    final labels = ['Studio', 'Bookings', 'Availability', 'Payouts', 'Reviews', 'Posts'];

    final pages = [
      _OverviewTab(state: state, controller: controller),
      _BookingsTab(state: state, controller: controller),
      _AvailabilityTab(state: state, controller: controller),
      _EarningsTab(state: state, controller: controller),
      _ReviewsTab(state: state, controller: controller),
      _PostsTab(state: state, controller: controller),
    ];

    return Scaffold(
      backgroundColor: kInk,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Trainer ${labels[state.currentTabIndex]}',
            style: GoogleFonts.dmSans(color: Colors.white, fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            onPressed: () => controller.logout(),
            icon: const Icon(Icons.logout_rounded, color: Colors.white),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(child: trainerBackground()),
          if (state.isLoading)
            const Center(child: CircularProgressIndicator(color: kNeon))
          else
            IndexedStack(index: state.currentTabIndex, children: pages),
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
              border: Border.all(color: Colors.white.withOpacity(0.06))),
          child: Row(
            children: List.generate(labels.length, (index) {
              final isActive = state.currentTabIndex == index;
              final iconList = [
                CupertinoIcons.square_grid_2x2_fill,
                CupertinoIcons.checkmark_seal_fill,
                CupertinoIcons.calendar_today,
                CupertinoIcons.money_dollar_circle_fill,
                CupertinoIcons.star_fill,
                CupertinoIcons.photo_on_rectangle,
              ];
              return Expanded(
                child: InkWell(
                  onTap: () => controller.changeTab(index),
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
                                color: isActive ? kNeon : Colors.transparent,
                                borderRadius: BorderRadius.circular(12)),
                            child: Icon(iconList[index], size: 20, color: isActive ? kInk : kMuted)),
                        const SizedBox(height: 3),
                        Text(labels[index],
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.dmSans(
                                color: isActive ? kNeon : kMuted,
                                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                                fontSize: 10)),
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
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab({required this.state, required this.controller});

  final TrainerDashboardState state;
  final TrainerDashboardController controller;

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
      GestureDetector(
        onTap: () => showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder: (_) => _TrainerProfileScreen(controller: controller)),
        child: LiquidTile(
            radius: 20,
            accent: kNeon,
            child: Row(children: [
              Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: kNeon.withOpacity(0.5)),
                      color: kNeon.withOpacity(0.18)),
                  child: ClipOval(
                      child: state.profilePhotoUrl.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: state.profilePhotoUrl,
                              fit: BoxFit.cover,
                              memCacheWidth: 168,
                              memCacheHeight: 168,
                              errorWidget: (_, __, ___) => const Icon(Icons.fitness_center_rounded, color: kNeon))
                          : const Icon(Icons.fitness_center_rounded, color: kNeon))),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Welcome, ${state.displayName}',
                    style: GoogleFonts.dmSans(color: Colors.white, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('Manage profile, availability, posts and bookings',
                    style: GoogleFonts.dmSans(color: kMuted, fontSize: 12))
              ])),
            ])),
      ),
      const SizedBox(height: 14),
      Row(children: [
        Expanded(
            child: _PlainKpi(
                title: 'Monthly Income', value: '\$${state.monthlyIncome.toStringAsFixed(0)}', color: kLilac)),
        const SizedBox(width: 10),
        Expanded(child: _PlainKpi(title: 'Rating', value: state.avgRating.toStringAsFixed(1), color: kCoral))
      ]),
      const SizedBox(height: 14),
      Row(children: [
        Expanded(
            child: _PlainKpi(
                title: 'Active Days',
                value: state.availability.values.where((v) => v['enabled'] == true).length.toString(),
                color: kSky)),
        const SizedBox(width: 10),
        Expanded(
            child: _PlainKpi(
                title: 'Live Posts',
                value: state.posts.where((p) => p['isActive'] != false).length.toString(),
                color: kNeon))
      ]),
      const SizedBox(height: 14),
      LiquidTile(
          radius: 18,
          accent: kLilac,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Trainer Control Center', style: GoogleFonts.dmSans(color: Colors.white, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text('Update profile, set working hours, publish content, and keep upcoming sessions under control.',
                style: GoogleFonts.dmSans(color: kMuted, fontSize: 12)),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: _SmallActionButton(label: 'Availability', color: kSky, onTap: () => controller.changeTab(2))),
              const SizedBox(width: 8),
              Expanded(child: _SmallActionButton(label: 'Create Post', color: kNeon, onTap: () => controller.changeTab(5)))
            ])
          ])),
    ]);
  }
}

class _BookingsTab extends StatelessWidget {
  const _BookingsTab({required this.state, required this.controller});

  final TrainerDashboardState state;
  final TrainerDashboardController controller;

  @override
  Widget build(BuildContext context) {
    final requests = state.bookings.where((b) => (b['status'] == 'pending' || b['status'] == 'requested')).toList();
    final upcoming = state.bookings.where((b) => (b['status'] == 'confirmed' || b['status'] == 'accepted')).toList();

    if (requests.isEmpty && upcoming.isEmpty)
      return const Center(child: Text('No booking activity yet', style: TextStyle(color: Colors.white70)));

    return ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
      _sectionHeading('Booking Requests', '${requests.length} waiting'),
      const SizedBox(height: 8),
      if (requests.isEmpty)
        const _EmptyPanel(message: 'No pending client requests.')
      else
        ...requests.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 10), child: _buildBookingCard(item, controller))),
      const SizedBox(height: 10),
      _sectionHeading('Upcoming Schedule', '${upcoming.length} confirmed'),
      const SizedBox(height: 8),
      if (upcoming.isEmpty)
        const _EmptyPanel(message: 'No confirmed sessions yet.')
      else
        ...upcoming.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 10), child: _buildBookingCard(item, controller))),
    ]);
  }

  Widget _buildBookingCard(Map<String, dynamic> item, TrainerDashboardController controller) {
    final status = (item['status'] ?? 'pending').toString();
    return LiquidTile(
        radius: 16,
        accent: kSky,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text((item['clientName'] ?? item['userName'] ?? 'Client').toString(),
              style: GoogleFonts.dmSans(color: Colors.white, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text('${item['sessionType'] ?? item['specialty'] ?? 'Session'} • ${item['date'] ?? ''} ${item['time'] ?? ''}',
              style: GoogleFonts.dmSans(color: kMuted, fontSize: 12)),
          const SizedBox(height: 10),
          Row(children: [
            _StatusChip(status: status),
            const Spacer(),
            if (status == 'pending' || status == 'requested') ...[
              _SmallActionButton(label: 'Accept', color: kNeon, onTap: () => controller.acceptBooking(item)),
              const SizedBox(width: 8),
              _SmallActionButton(label: 'Reject', color: kCoral, onTap: () => controller.rejectBooking(item)),
            ] else
              _SmallActionButton(label: 'Cancel', color: kCoral, onTap: () => controller.cancelBooking(item)),
          ])
        ]));
  }

  Widget _sectionHeading(String title, String subtitle) => Row(children: [
        Text(title, style: GoogleFonts.dmSans(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
        const Spacer(),
        Text(subtitle, style: GoogleFonts.dmSans(color: kMuted, fontSize: 11))
      ]);
}

class _AvailabilityTab extends StatelessWidget {
  const _AvailabilityTab({required this.state, required this.controller});

  final TrainerDashboardState state;
  final TrainerDashboardController controller;

  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final activeCount = state.availability.values.where((day) => day['enabled'] == true).length;
    return ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
      LiquidTile(
          radius: 16,
          accent: kNeon,
          child: Row(children: [
            Expanded(
                child: Text('Set days and working times',
                    style: GoogleFonts.dmSans(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14))),
            Text('$activeCount active',
                style: GoogleFonts.dmSans(color: kNeon, fontWeight: FontWeight.w700, fontSize: 12))
          ])),
      const SizedBox(height: 12),
      GridView.builder(
          itemCount: _days.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 0.82),
          itemBuilder: (_, index) {
            final day = _days[index];
            final value = state.availability[day] ?? {'enabled': false, 'date': '', 'start': '09:00', 'end': '18:00'};
            final enabled = value['enabled'] == true;
            final date = (value['date'] ?? '').toString();
            final start = (value['start'] ?? '09:00').toString();
            final end = (value['end'] ?? '18:00').toString();
            return LiquidTile(
                radius: 16,
                accent: enabled ? kNeon : kLilac,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Text(day, style: GoogleFonts.dmSans(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                    const Spacer(),
                    Switch(
                        value: enabled,
                        activeColor: kNeon,
                        onChanged: (v) => controller.updateDayAvailability(day: day, enabled: v))
                  ]),
                  const SizedBox(height: 4),
                  Text(enabled ? 'Available' : 'Off day',
                      style: GoogleFonts.dmSans(color: enabled ? kNeon : kMuted, fontSize: 11, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  _dateButton(
                      context: context,
                      value: date.isNotEmpty ? _formatDateDisplay(date) : 'Set day/month',
                      enabled: enabled,
                      onTap: enabled
                          ? () => _pickDate(
                              context: context, day: day, current: value, enabled: enabled, controller: controller)
                          : null),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(
                        child: _timeButton(
                            context: context,
                            label: 'Start',
                            value: start,
                            enabled: enabled,
                            onTap: enabled
                                ? () => _pickSingleTime(
                                    context: context,
                                    day: day,
                                    current: value,
                                    enabled: enabled,
                                    editStart: true,
                                    controller: controller)
                                : null)),
                    const SizedBox(width: 8),
                    Expanded(
                        child: _timeButton(
                            context: context,
                            label: 'End',
                            value: end,
                            enabled: enabled,
                            onTap: enabled
                                ? () => _pickSingleTime(
                                    context: context,
                                    day: day,
                                    current: value,
                                    enabled: enabled,
                                    editStart: false,
                                    controller: controller)
                                : null))
                  ])
                ]));
          }),
    ]);
  }

  Future<void> _pickSingleTime(
      {required BuildContext context,
      required String day,
      required Map<String, dynamic> current,
      required bool enabled,
      required bool editStart,
      required TrainerDashboardController controller}) async {
    final startValue = current['start']?.toString() ?? '09:00';
    final endValue = current['end']?.toString() ?? '18:00';
    final picked = await showTimePicker(
        context: context, initialTime: _parseTime(editStart ? startValue : endValue), initialEntryMode: TimePickerEntryMode.input);
    if (picked == null) return;
    final newStart = editStart ? _formatTime(picked) : startValue;
    final newEnd = editStart ? endValue : _formatTime(picked);
    await controller.updateDayAvailability(day: day, enabled: enabled, start: newStart, end: newEnd);
  }

  Future<void> _pickDate(
      {required BuildContext context,
      required String day,
      required Map<String, dynamic> current,
      required bool enabled,
      required TrainerDashboardController controller}) async {
    final now = DateTime.now();
    final currentDate = _parseDate(current['date']?.toString() ?? '') ?? now;
    final selected = await showDatePicker(
        context: context, initialDate: currentDate, firstDate: DateTime(now.year - 1), lastDate: DateTime(now.year + 2));
    if (selected == null) return;
    await controller.updateDayAvailability(day: day, enabled: enabled, date: _formatDateIso(selected));
  }

  TimeOfDay _parseTime(String raw) {
    final parts = raw.split(':');
    final hour = int.tryParse(parts.isNotEmpty ? parts.first : '') ?? 9;
    final min = int.tryParse(parts.length > 1 ? parts[1] : '') ?? 0;
    return TimeOfDay(hour: hour, minute: min);
  }

  String _formatTime(TimeOfDay t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  DateTime? _parseDate(String raw) => DateTime.tryParse(raw);
  String _formatDateIso(DateTime dt) =>
      '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  String _formatDateDisplay(String raw) {
    final d = _parseDate(raw);
    if (d == null) return raw;
    return '${d.day}/${d.month}/${d.year}';
  }

  Widget _dateButton({required BuildContext context, required String value, required bool enabled, required VoidCallback? onTap}) => GestureDetector(
      onTap: onTap,
      child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
              color: enabled ? kNeon.withOpacity(0.06) : Colors.white.withOpacity(0.02),
              borderRadius: BorderRadius.circular(8)),
          child: Text(value, style: GoogleFonts.dmSans(color: enabled ? Colors.white : Colors.white54))));

  Widget _timeButton({required BuildContext context, required String label, required String value, required bool enabled, required VoidCallback? onTap}) =>
      GestureDetector(
          onTap: onTap,
          child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                  color: enabled ? kNeon.withOpacity(0.06) : Colors.white.withOpacity(0.02),
                  borderRadius: BorderRadius.circular(8)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(label, style: GoogleFonts.dmSans(color: kMuted, fontSize: 10)),
                const SizedBox(height: 1),
                Text(value, style: GoogleFonts.dmSans(color: enabled ? Colors.white : Colors.white54))
              ])));
}

class _EarningsTab extends StatelessWidget {
  const _EarningsTab({required this.state, required this.controller});
  final TrainerDashboardState state;
  final TrainerDashboardController controller;
  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
      LiquidTile(
          radius: 16,
          accent: kLilac,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Payouts', style: GoogleFonts.dmSans(color: Colors.white, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text('Request a payout from your available balance', style: GoogleFonts.dmSans(color: kMuted, fontSize: 12)),
            const SizedBox(height: 12),
            TextField(
                controller: controller.payoutAmountController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                    hintText: 'Amount',
                    hintStyle: const TextStyle(color: Colors.white24),
                    filled: true,
                    fillColor: Colors.white10,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none))),
            const SizedBox(height: 10),
            _SmallActionButton(label: 'Request Payout', color: kNeon, onTap: () => controller.requestPayout())
          ]))
    ]);
  }
}

class _ReviewsTab extends StatelessWidget {
  const _ReviewsTab({required this.state, required this.controller});
  final TrainerDashboardState state;
  final TrainerDashboardController controller;
  @override
  Widget build(BuildContext context) {
    final list = state.reviews;
    if (list.isEmpty) return const Center(child: Text('No reviews yet', style: TextStyle(color: Colors.white70)));
    return ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: list
            .map((r) => LiquidTile(
                radius: 12,
                accent: kCoral,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text((r['title'] ?? 'Review').toString(),
                      style: GoogleFonts.dmSans(color: Colors.white, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text((r['comment'] ?? '').toString(), style: GoogleFonts.dmSans(color: kMuted, fontSize: 12))
                ])))
            .toList());
  }
}

class _PostsTab extends StatelessWidget {
  const _PostsTab({required this.state, required this.controller});
  final TrainerDashboardState state;
  final TrainerDashboardController controller;
  @override
  Widget build(BuildContext context) {
    final posts = state.posts;
    return ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: posts.isEmpty
            ? [const _EmptyPanel(message: 'No posts yet.')]
            : posts
                .map((p) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: LiquidTile(
                      radius: 12,
                      accent: kNeon,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text((p['title'] ?? '').toString(),
                            style: GoogleFonts.dmSans(color: Colors.white, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        Text((p['caption'] ?? '').toString(), style: GoogleFonts.dmSans(color: kMuted, fontSize: 12)),
                        const SizedBox(height: 8),
                        Row(children: [
                          Expanded(
                              child: _SmallActionButton(
                                  label: 'Toggle', color: kLilac, onTap: () => controller.togglePostVisibility(p))),
                          const SizedBox(width: 8),
                          _SmallActionButton(label: 'Delete', color: kCoral, onTap: () => controller.deletePost(p))
                        ])
                      ])),
                ))
                .toList());
  }
}

class _TrainerProfileScreen extends StatelessWidget {
  const _TrainerProfileScreen({required this.controller});
  final TrainerDashboardController controller;
  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.6,
        maxChildSize: 0.95,
        builder: (_, ctl) => Container(
            padding: const EdgeInsets.all(16),
            color: kInk,
            child: ListView(controller: ctl, children: [
              Text('Edit Profile', style: GoogleFonts.dmSans(color: Colors.white, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              TextField(
                  controller: controller.bioController,
                  maxLines: 3,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                      hintText: 'Bio',
                      hintStyle: const TextStyle(color: Colors.white24),
                      filled: true,
                      fillColor: Colors.white10,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none))),
              const SizedBox(height: 12),
              _SmallActionButton(
                  label: 'Save',
                  color: kNeon,
                  onTap: () async {
                    await controller.saveProfile();
                    Navigator.of(context).pop();
                  })
            ])));
  }
}

class _EmptyPanel extends StatelessWidget {
  const _EmptyPanel({required this.message});
  final String message;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(12)),
      child: Text(message, style: GoogleFonts.dmSans(color: kMuted)));
}

class _PlainKpi extends StatelessWidget {
  const _PlainKpi({required this.title, required this.value, required this.color});
  final String title;
  final String value;
  final Color color;
  @override
  Widget build(BuildContext context) => LiquidTile(
      radius: 12,
      accent: color,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: GoogleFonts.dmSans(color: kMuted, fontSize: 11)),
        const SizedBox(height: 6),
        Text(value, style: GoogleFonts.dmSans(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18))
      ]));
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});
  final String status;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(12)),
      child: Text(status.toUpperCase(), style: GoogleFonts.dmSans(color: kMuted, fontSize: 11)));
}

class _SmallActionButton extends StatelessWidget {
  const _SmallActionButton({required this.label, required this.color, required this.onTap});
  final String label;
  final Color color;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          padding: const EdgeInsets.symmetric(vertical: 12)),
      child: Text(label, style: GoogleFonts.dmSans(color: kInk, fontWeight: FontWeight.w700)));
}
