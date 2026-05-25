import 'package:flutter/material.dart';
// Using Flutter dialogs instead of GetX for dialogs/bottomsheets
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../config/glass_ui.dart';
// Controller accessed via Riverpod provider `adminDashboardControllerProvider`.
import '../../../../providers/app_providers.dart';
import '../components/admin_components.dart';

class TrainerApplicationsTab extends ConsumerWidget {
  const TrainerApplicationsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(adminDashboardControllerProvider);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: AdminActionButton(
            label: 'Refresh Applications',
            icon: Icons.refresh_rounded,
            onPressed: () => ref.read(adminDashboardControllerProvider).loadTrainerApplications(),
            width: double.infinity,
          ),
        ),
        Expanded(
          child: () {
            if (controller.loadingApplications) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: kNeon),
                    const SizedBox(height: 16),
                    Text(
                      'Loading applications...',
                      style: GoogleFonts.dmSans(fontSize: 13, color: kMuted),
                    ),
                  ],
                ),
              );
            }

            final pending = controller.trainerApplications.where((app) => app['status'] == 'pending').toList();

            if (pending.isEmpty) {
              return EmptyStateWidget(
                title: 'No Pending Applications',
                message: 'All trainer applications have been reviewed',
                icon: Icons.done_all_rounded,
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: pending.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) => _buildApplicationCard(context, pending[index], ref),
            );
          }(),
        ),
      ],
    );
  }

  Widget _buildApplicationCard(BuildContext context, Map<String, dynamic> app, WidgetRef ref) {
    final controller = ref.watch(adminDashboardControllerProvider);
    final appId = app['id'] as String? ?? '';
    final userId = app['userId'] as String? ?? '';
    final name = app['fullName'] as String? ?? 'Unknown';
    final email = app['email'] as String? ?? 'N/A';
    final specialty = app['specialty'] as String? ?? 'Not specified';
    final experience = app['yearsOfExperience'] as String? ?? '0';
    final status = app['status'] as String? ?? 'pending';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.white.withOpacity(0.08),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: kLilac.withOpacity(0.2),
                child: Icon(Icons.person_3_rounded, color: kLilac, size: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: GoogleFonts.dmSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      email,
                      style: GoogleFonts.dmSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                        color: kMuted,
                      ),
                    ),
                  ],
                ),
              ),
              StatusBadge(status),
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: Colors.white.withOpacity(0.08)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildInfoField('Specialty', specialty)),
              Expanded(
                child: _buildInfoField('Experience', '$experience years'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (app['certifications'] != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Certifications:',
                  style: GoogleFonts.dmSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  (app['certifications'] as String? ?? 'None')
                      .split(',')
                      .join('\n'),
                  style: GoogleFonts.dmSans(
                    fontSize: 10,
                    fontWeight: FontWeight.w400,
                    color: kMuted,
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          Row(
            children: [
              Expanded(
                child: AdminActionButton(
                  label: 'Reject',
                  icon: Icons.close_rounded,
                  isDestructive: true,
                  isLoading: controller.actionLoading,
                  onPressed: appId.isNotEmpty ? () => _showRejectDialog(context, appId, ref) : null,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AdminActionButton(
                  label: 'Approve',
                  icon: Icons.check_rounded,
                  isLoading: controller.actionLoading,
                  onPressed: appId.isNotEmpty && userId.isNotEmpty
                      ? () => ref.read(adminDashboardControllerProvider).approveTrainerApplication(appId, userId)
                      : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.dmSans(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: kMuted,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.dmSans(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  void _showRejectDialog(BuildContext context, String appId, WidgetRef ref) {
    final notesController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => SafeArea(
        top: false,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1A0330),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            border: Border(top: BorderSide(color: Colors.white.withOpacity(0.12))),
          ),
          padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + MediaQuery.of(ctx).viewInsets.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(child: Container(width: 44, height: 4, margin: const EdgeInsets.only(bottom: 12), decoration: BoxDecoration(color: Colors.white.withOpacity(0.18), borderRadius: BorderRadius.circular(999)))),
              Text('Reject Application', style: GoogleFonts.dmSans(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
              const SizedBox(height: 12),
              Text('Provide feedback for the applicant.', style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w400, color: kMuted, fontStyle: FontStyle.italic), textAlign: TextAlign.center),
              const SizedBox(height: 12),
              TextField(
                controller: notesController,
                maxLines: 4,
                style: GoogleFonts.dmSans(fontSize: 13, color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Rejection reason...',
                  hintStyle: GoogleFonts.dmSans(color: kMuted),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.white.withOpacity(0.12))),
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
                    label: 'Reject',
                    isDestructive: true,
                    isLoading: ref.read(adminDashboardControllerProvider).actionLoading,
                    onPressed: () {
                      ref.read(adminDashboardControllerProvider).rejectTrainerApplication(
                        appId,
                        notesController.text.isEmpty ? 'No feedback provided' : notesController.text,
                      );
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
}
