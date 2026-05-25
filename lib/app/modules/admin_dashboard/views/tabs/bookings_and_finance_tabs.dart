import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../config/glass_ui.dart';
// Controller accessed via Riverpod provider `adminDashboardControllerProvider`.
import '../../../../providers/app_providers.dart';
import '../components/admin_components.dart';

class BookingsTab extends ConsumerWidget {
  const BookingsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(adminDashboardControllerProvider);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              AdminActionButton(
                label: 'Refresh Bookings',
                icon: Icons.refresh_rounded,
                onPressed: () => ref.read(adminDashboardControllerProvider).loadBookings(),
                width: double.infinity,
              ),
            ],
          ),
        ),
        Expanded(
          child: () {
            if (controller.loadingBookings) {
              return Center(child: CircularProgressIndicator(color: kNeon));
            }

            if (controller.bookings.isEmpty) {
              return EmptyStateWidget(
                title: 'No Bookings',
                message: 'No bookings to display',
                icon: Icons.calendar_today_rounded,
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: controller.bookings.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) => _buildBookingCard(context, controller.bookings[index], ref),
            );
          }(),
        ),
      ],
    );
  }

  Widget _buildBookingCard(BuildContext context, Map<String, dynamic> booking, WidgetRef ref) {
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
                    isLoading: ref.watch(adminDashboardControllerProvider).actionLoading,
                    onPressed: bookingId.isNotEmpty ? () => _showCancelDialog(context, bookingId, ref) : null,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AdminActionButton(
                    label: 'Reassign',
                    icon: Icons.type_specimen_rounded,
                    isOutlined: true,
                    onPressed: bookingId.isNotEmpty
                        ? () => _showReassignDialog(context, bookingId, ref)
                        : null,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  void _showCancelDialog(BuildContext context, String bookingId, WidgetRef ref) {
    final reasonController = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => SafeArea(
        top: false,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1A0330),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(top: BorderSide(color: Colors.white.withOpacity(0.12))),
          ),
          padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + MediaQuery.of(ctx).viewInsets.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(width: 44, height: 4, margin: const EdgeInsets.only(bottom: 12), decoration: BoxDecoration(color: Colors.white.withOpacity(0.18), borderRadius: BorderRadius.circular(999))),
              ),
              Text('Cancel Booking', style: GoogleFonts.dmSans(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
              const SizedBox(height: 12),
              TextField(
                controller: reasonController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Cancellation reason...',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.05),
                ),
              ),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: AdminActionButton(label: 'Keep', isOutlined: true, onPressed: () => Navigator.of(ctx).pop())),
                const SizedBox(width: 8),
                Expanded(
                  child: AdminActionButton(
                    label: 'Cancel',
                    isDestructive: true,
                    isLoading: ref.read(adminDashboardControllerProvider).actionLoading,
                    onPressed: () {
                      ref.read(adminDashboardControllerProvider).cancelBooking(bookingId, reasonController.text);
                      Navigator.of(ctx).pop();
                    },
                  ),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  void _showReassignDialog(BuildContext context, String bookingId, WidgetRef ref) {
    final trainerIdController = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => SafeArea(
        top: false,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1A0330),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(top: BorderSide(color: Colors.white.withOpacity(0.12))),
          ),
          padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + MediaQuery.of(ctx).viewInsets.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 44, height: 4, margin: const EdgeInsets.only(bottom: 12), decoration: BoxDecoration(color: Colors.white.withOpacity(0.18), borderRadius: BorderRadius.circular(999)))),
              Text('Reassign Booking', style: GoogleFonts.dmSans(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
              const SizedBox(height: 12),
              TextField(
                controller: trainerIdController,
                decoration: InputDecoration(
                  hintText: 'New Trainer ID...',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.05),
                ),
              ),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: AdminActionButton(label: 'Cancel', isOutlined: true, onPressed: () => Navigator.of(ctx).pop())),
                const SizedBox(width: 8),
                Expanded(
                  child: AdminActionButton(
                    label: 'Reassign',
                    onPressed: () {
                      if (trainerIdController.text.isNotEmpty) {
                        ref.read(adminDashboardControllerProvider).reassignBooking(bookingId, trainerIdController.text);
                        Navigator.of(ctx).pop();
                      }
                    },
                  ),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

class FinanceTab extends ConsumerWidget {
  const FinanceTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(adminDashboardControllerProvider);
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
    final controller = ref.watch(adminDashboardControllerProvider);
    if (controller.loadingFinance) {
      return Center(child: CircularProgressIndicator(color: kNeon));
    }

    if (controller.payouts.isEmpty) {
      return EmptyStateWidget(
        title: 'No Payouts',
        message: 'No payout requests',
        icon: Icons.account_balance_rounded,
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: controller.payouts.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final payout = controller.payouts[index];
        final status = payout['status'] as String? ?? 'pending';
        final amount = payout['amount'] as num? ?? 0;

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
                        isLoading: ref.read(adminDashboardControllerProvider).actionLoading,
                        onPressed: () => ref.read(adminDashboardControllerProvider).approvePayout(payout['id']),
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
                        isLoading: ref.read(adminDashboardControllerProvider).actionLoading,
                        onPressed: () => ref.read(adminDashboardControllerProvider).markPayoutAsPaid(payout['id']),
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
    final controller = ref.watch(adminDashboardControllerProvider);
    if (controller.loadingFinance) {
      return Center(child: CircularProgressIndicator(color: kNeon));
    }

    if (controller.refunds.isEmpty) {
      return EmptyStateWidget(
        title: 'No Refunds',
        message: 'No refund requests',
        icon: Icons.money_off_rounded,
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: controller.refunds.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final refund = controller.refunds[index];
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
              Row(
                children: [
                  Expanded(
                    child: AdminActionButton(
                      label: 'Approve',
                      isLoading: ref.read(adminDashboardControllerProvider).actionLoading,
                      onPressed: () => ref.read(adminDashboardControllerProvider).approveRefund(refund),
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
