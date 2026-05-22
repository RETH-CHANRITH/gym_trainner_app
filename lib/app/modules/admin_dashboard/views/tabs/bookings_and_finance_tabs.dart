import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../config/glass_ui.dart';
import '../../controllers/admin_dashboard_notifier.dart';
import '../components/admin_components.dart';
import '../../../../routes/app_router.dart';

class BookingsTab extends ConsumerWidget {
  const BookingsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(adminDashboardNotifierProvider);
    final notifier = ref.read(adminDashboardNotifierProvider.notifier);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: AdminActionButton(
            label: 'Refresh Bookings',
            icon: Icons.refresh_rounded,
            onPressed: () => notifier.loadBookings(),
            width: double.infinity,
          ),
        ),
        Expanded(
          child: Builder(
            builder: (context) {
              if (state.isLoading) {
                return const Center(child: CircularProgressIndicator(color: kNeon));
              }

              if (state.bookings.isEmpty) {
                return const EmptyStateWidget(
                  title: 'No Bookings',
                  message: 'No bookings to display',
                  icon: Icons.calendar_today_rounded,
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: state.bookings.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) => _buildBookingCard(context, ref, state.bookings[index]),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildBookingCard(BuildContext context, WidgetRef ref, Map<String, dynamic> booking) {
    final state = ref.watch(adminDashboardNotifierProvider);
    final notifier = ref.read(adminDashboardNotifierProvider.notifier);
    final bookingId = booking['id'] as String? ?? '';
    final trainerName = booking['trainerName'] as String? ?? 'Unknown';
    final status = booking['status'] as String? ?? 'pending';
    final scheduledAt = booking['scheduledAt'] as String? ?? 'N/A';
    final price = booking['price'] as num? ?? 0;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.white.withOpacity(0.08),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    trainerName,
                    style: GoogleFonts.dmSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    scheduledAt,
                    style: GoogleFonts.dmSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                      color: kMuted,
                    ),
                  ),
                ],
              ),
              StatusBadge(status),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Amount',
                style: GoogleFonts.dmSans(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: kMuted,
                ),
              ),
              Text(
                '\$$price',
                style: GoogleFonts.dmSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: kNeon,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (status != 'completed' && status != 'cancelled')
            Row(
              children: [
                Expanded(
                  child: AdminActionButton(
                    label: 'Cancel',
                    icon: Icons.close_rounded,
                    isDestructive: true,
                    isLoading: state.isActionLoading,
                    onPressed: bookingId.isNotEmpty ? () => _showCancelDialog(context, ref, bookingId) : null,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AdminActionButton(
                    label: 'Reassign',
                    icon: Icons.type_specimen_rounded,
                    isOutlined: true,
                    onPressed: bookingId.isNotEmpty ? () => _showReassignDialog(context, ref, bookingId) : null,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  void _showCancelDialog(BuildContext context, WidgetRef ref, String bookingId) {
    final reasonController = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A0330),
        title: Text('Cancel Booking', style: GoogleFonts.dmSans(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
        content: TextField(
          controller: reasonController,
          maxLines: 3,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(hintText: 'Cancellation reason...', hintStyle: const TextStyle(color: kMuted), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)), filled: true, fillColor: Colors.white.withOpacity(0.05)),
        ),
        actions: [
          AdminActionButton(label: 'Keep', isOutlined: true, onPressed: () => Navigator.of(context).pop()),
          const SizedBox(width: 8),
          Consumer(builder: (context, ref, _) {
            final isLoading = ref.watch(adminDashboardNotifierProvider).isActionLoading;
            return AdminActionButton(
              label: 'Cancel',
              isDestructive: true,
              isLoading: isLoading,
              onPressed: () {
                ref.read(adminDashboardNotifierProvider.notifier).cancelBooking(bookingId, reasonController.text);
                Navigator.of(context).pop();
              },
            );
          }),
        ],
      ),
    );
  }

  void _showReassignDialog(BuildContext context, WidgetRef ref, String bookingId) {
    final trainerIdController = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A0330),
        title: Text('Reassign Booking', style: GoogleFonts.dmSans(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
        content: TextField(
          controller: trainerIdController,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(hintText: 'New Trainer ID...', hintStyle: const TextStyle(color: kMuted), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)), filled: true, fillColor: Colors.white.withOpacity(0.05)),
        ),
        actions: [
          AdminActionButton(label: 'Cancel', isOutlined: true, onPressed: () => Navigator.of(context).pop()),
          const SizedBox(width: 8),
          AdminActionButton(
            label: 'Reassign',
            onPressed: () {
              if (trainerIdController.text.isNotEmpty) {
                ref.read(adminDashboardNotifierProvider.notifier).reassignBooking(bookingId, trainerIdController.text);
                Navigator.of(context).pop();
              }
            },
          ),
        ],
      ),
    );
  }
}

class BookingsTabContainer extends ConsumerWidget {
  const BookingsTabContainer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const BookingsTab();
  }
}

class FinanceTab extends ConsumerWidget {
  const FinanceTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          TabBar(
            labelColor: kNeon,
            unselectedLabelColor: kMuted,
            indicatorColor: kNeon,
            tabs: const [Tab(text: 'Payouts'), Tab(text: 'Refunds')],
          ),
          Expanded(
            child: TabBarView(
              children: [_buildPayoutsTab(ref), _buildRefundsTab(ref)],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPayoutsTab(WidgetRef ref) {
    final state = ref.watch(adminDashboardNotifierProvider);
    final notifier = ref.read(adminDashboardNotifierProvider.notifier);
    if (state.isLoading) return const Center(child: CircularProgressIndicator(color: kNeon));
    if (state.payouts.isEmpty) {
      return const EmptyStateWidget(
        title: 'No Payouts',
        message: 'No payout requests',
        icon: Icons.account_balance_rounded,
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: state.payouts.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final payout = state.payouts[index];
        final status = payout['status'] as String? ?? 'pending';
        final amount = payout['amount'] as num? ?? 0;
        final id = payout['id'] as String? ?? '';

        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: Colors.white.withOpacity(0.08),
            border: Border.all(color: Colors.white.withOpacity(0.12)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '\$$amount',
                    style: GoogleFonts.dmSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: kNeon,
                    ),
                  ),
                  StatusBadge(status),
                ],
              ),
              const SizedBox(height: 10),
              if (status == 'pending')
                Row(
                  children: [
                    Expanded(
                      child: AdminActionButton(
                        label: 'Approve',
                        isLoading: state.isActionLoading,
                        onPressed: id.isNotEmpty ? () => notifier.approvePayout(id) : null,
                      ),
                    ),
                  ],
                )
              else if (status == 'approved')
                Row(
                  children: [
                    Expanded(
                      child: AdminActionButton(
                        label: 'Mark as Paid',
                        isLoading: state.isActionLoading,
                        onPressed: id.isNotEmpty ? () => notifier.markPayoutAsPaid(id) : null,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRefundsTab(WidgetRef ref) {
    final state = ref.watch(adminDashboardNotifierProvider);
    final notifier = ref.read(adminDashboardNotifierProvider.notifier);
    if (state.isLoading) return const Center(child: CircularProgressIndicator(color: kNeon));
    if (state.refunds.isEmpty) {
      return const EmptyStateWidget(
        title: 'No Refunds',
        message: 'No refund requests',
        icon: Icons.money_off_rounded,
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: state.refunds.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final refund = state.refunds[index];
        final status = refund['status'] as String? ?? 'pending';
        final amount = refund['amount'] as num? ?? 0;

        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: Colors.white.withOpacity(0.08),
            border: Border.all(color: Colors.white.withOpacity(0.12)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '\$$amount',
                    style: GoogleFonts.dmSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.red,
                    ),
                  ),
                  StatusBadge(status),
                ],
              ),
              const SizedBox(height: 10),
              if (status == 'pending' || status == 'requested')
              Row(
                children: [
                  Expanded(
                    child: AdminActionButton(
                      label: 'Approve',
                      isLoading: state.isActionLoading,
                      onPressed: () => notifier.approveRefund(refund),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
