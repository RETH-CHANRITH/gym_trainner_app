import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../config/glass_ui.dart';
import '../../controllers/admin_dashboard_notifier.dart';
import '../components/admin_components.dart';

class ConsoleTab extends ConsumerWidget {
  const ConsoleTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(adminDashboardNotifierProvider);
    final notifier = ref.read(adminDashboardNotifierProvider.notifier);
    if (state.isLoading) return _buildLoadingState();

    return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── System Status Banner ───────────────────────────────────────
            _buildStatusBanner(),
            const SizedBox(height: 24),

            // ─── KPI Grid 1: Core Metrics ───────────────────────────────────
            Text(
              'Platform Overview',
              style: GoogleFonts.dmSans(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                KpiCard(
                  title: 'Active Users',
                  value: '${state.activeUsersCount}',
                  icon: Icons.people_rounded,
                  accentColor: kSky,
                ),
                KpiCard(
                  title: 'Active Trainers',
                  value: '${state.activeTrainersCount}',
                  icon: Icons.verified_rounded,
                  accentColor: kLilac,
                ),
                KpiCard(
                  title: 'Open Bookings',
                  value: '${state.openBookingsCount}',
                  icon: Icons.calendar_month_rounded,
                  accentColor: kNeon,
                ),
                KpiCard(
                  title: 'Pending Apps',
                  value: '${state.pendingTrainerApplicationsCount}',
                  icon: Icons.pending_actions_rounded,
                  accentColor: Colors.orange,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // ─── KPI Grid 2: Operational Metrics ─────────────────────────────
            Text(
              'Operational Status',
              style: GoogleFonts.dmSans(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                KpiCard(
                  title: 'Support Queue',
                  value: '${state.supportOpenCount}',
                  icon: Icons.support_agent_rounded,
                  accentColor: kCoral,
                ),
                KpiCard(
                  title: 'Open Disputes',
                  value: '${state.disputeOpenCount}',
                  icon: Icons.gavel_rounded,
                  accentColor: Colors.red,
                ),
                KpiCard(
                  title: 'Pending Payouts',
                  value: '${state.payoutPendingCount}',
                  icon: Icons.account_balance_wallet_rounded,
                  accentColor: kSky,
                ),
                KpiCard(
                  title: 'Pending Refunds',
                  value: '${state.refundPendingCount}',
                  icon: Icons.money_off_rounded,
                  accentColor: Colors.amber,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // ─── Finance KPI ────────────────────────────────────────────────
            Text(
              'Finance',
              style: GoogleFonts.dmSans(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [kNeon.withOpacity(0.15), kLilac.withOpacity(0.15)],
                ),
                border: Border.all(color: Colors.white.withOpacity(0.12)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Monthly Revenue',
                        style: GoogleFonts.dmSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: kMuted,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: kNeon.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Active',
                          style: GoogleFonts.dmSans(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: kNeon,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '\$${state.monthlyRevenue.toStringAsFixed(2)}',
                    style: GoogleFonts.dmSans(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${state.transactions.length} transactions',
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: kMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ─── GDPR & Audit Status ────────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: KpiCard(
                    title: 'GDPR Requests',
                    value: '${state.gdprPendingCount}',
                    icon: Icons.privacy_tip_rounded,
                    accentColor: Colors.purple,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: KpiCard(
                    title: 'Audit Logs',
                    value: '${state.auditLogs.length}',
                    icon: Icons.history_rounded,
                    accentColor: kSky,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // ─── Recent Activity ─────────────────────────────────────────────
            Text(
              'Recent Activity',
              style: GoogleFonts.dmSans(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: Colors.white.withOpacity(0.08),
                border: Border.all(color: Colors.white.withOpacity(0.12)),
              ),
              child: () {
                  if (state.recentActivity.isEmpty) {
                  return EmptyStateWidget(
                    title: 'No Activity',
                    message: 'No recent activity to display',
                    icon: Icons.history_rounded,
                  );
                }
                  return Column(
                    children: List.generate(state.recentActivity.length, (
                      index,
                    ) {
                      final activity = state.recentActivity[index];
                    return Column(
                      children: [
                        ActivityItem(
                          title: activity['title'] ?? 'Activity',
                          subtitle: activity['subtitle'] ?? '',
                          time: activity['time'] ?? 'Now',
                        ),
                        if (index < controller.recentActivity.length - 1)
                          Divider(
                            color: Colors.white.withOpacity(0.08),
                            height: 16,
                          ),
                      ],
                    );
                  }),
                );
              }),
            ),
            const SizedBox(height: 32),
          ],
        ),
      );
    });
  }

  Widget _buildStatusBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [kNeon.withOpacity(0.1), kLilac.withOpacity(0.1)],
        ),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: Colors.green,
              borderRadius: BorderRadius.circular(6),
              boxShadow: [
                BoxShadow(color: Colors.green.withOpacity(0.6), blurRadius: 10),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'System Status: Operational',
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'All systems running normally',
                  style: GoogleFonts.dmSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: kMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const SizedBox(height: 100),
          CircularProgressIndicator(color: kNeon),
          const SizedBox(height: 16),
          Text(
            'Loading dashboard...',
            style: GoogleFonts.dmSans(fontSize: 13, color: kMuted),
          ),
        ],
      ),
    );
  }
}
