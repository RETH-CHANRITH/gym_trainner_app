import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/glass_ui.dart';
import '../controllers/settings_controller.dart';
import '../../../services/user_profile_service.dart';

// ─── Design Tokens ──────────────────────────────────────────────────────────
const Color ink = Color(0xFF0A0A0F);
const Color surface = Color(0xFF111118);
const Color card = Color(0xFF17171F);
const Color raised = Color(0xFF1E1E28);
const Color stroke = Color(0xFF2A2A36);
const Color neon = Color(0xFFCBFF47);
const Color coral = Color(0xFFFF5C5C);
const Color sky = Color(0xFF5CE8FF);
const Color lilac = Color(0xFFA78BFA);
const Color muted = Color(0xFF6B6B7E);

class SettingsView extends ConsumerWidget {
  const SettingsView({super.key});

  Future<void> _showEditProfileSheet(BuildContext context, WidgetRef ref) async {
    final profile = ref.read(userProfileControllerProvider);
    final nameCtrl = TextEditingController(text: profile.name ?? '');
    final emailCtrl = TextEditingController(text: profile.email ?? '');
    final currentPasswordCtrl = TextEditingController();
    final hideCurrentPassword = ValueNotifier<bool>(true);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          decoration: const BoxDecoration(color: card, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 42, height: 4, decoration: BoxDecoration(color: Colors.white.withOpacity(0.18), borderRadius: BorderRadius.circular(4)))),
                const SizedBox(height: 14),
                const Text('Change Gmail', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18)),
                const SizedBox(height: 14),
                Center(child: Builder(builder: (_) {
                  final profile = ref.watch(userProfileControllerProvider);
                  return Column(children: [
                    Stack(children: [
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(gradient: const LinearGradient(colors: [neon, sky]), borderRadius: BorderRadius.circular(44)),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(41),
                          child: SizedBox(
                            width: 82,
                            height: 82,
                            child: profile.photoUrl == null
                                ? Container(color: raised, child: const Icon(CupertinoIcons.person_fill, color: muted, size: 34))
                                : Image.network(profile.photoUrl!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: raised, child: const Icon(CupertinoIcons.person_fill, color: muted, size: 34))),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: GestureDetector(
                          onTap: profile.isUploadingPhoto ? null : () => ref.read(settingsControllerProvider.notifier).changeProfileImage(),
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(color: neon, borderRadius: BorderRadius.circular(16), border: Border.all(color: card, width: 2)),
                            child: profile.isUploadingPhoto ? const Padding(padding: EdgeInsets.all(7), child: CircularProgressIndicator(strokeWidth: 2, color: ink)) : const Icon(CupertinoIcons.camera_fill, size: 15, color: ink),
                          ),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 8),
                    Text('Change photo', style: TextStyle(color: neon, fontWeight: FontWeight.w700, fontSize: 14)),
                  ]);
                })),
                const SizedBox(height: 14),
                _sheetField(nameCtrl, 'Full Name', TextInputType.name),
                const SizedBox(height: 10),
                _sheetField(emailCtrl, 'Gmail Address', TextInputType.emailAddress),
                const SizedBox(height: 10),
                ValueListenableBuilder<bool>(valueListenable: hideCurrentPassword, builder: (_, hidden, __) => _sheetField(currentPasswordCtrl, 'Current Password (required for Gmail change)', TextInputType.visiblePassword, obscureText: hidden, suffixIcon: IconButton(onPressed: () => hideCurrentPassword.value = !hidden, icon: Icon(hidden ? CupertinoIcons.eye : CupertinoIcons.eye_slash, color: muted, size: 18)))),
                const SizedBox(height: 14),
                Text('For instant Gmail update, enter your current password.', style: TextStyle(color: muted, fontSize: 12)),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: Builder(builder: (ctx) {
                    final s = ref.watch(settingsControllerProvider);
                    return ElevatedButton(
                      onPressed: s.isSavingProfile ? null : () async {
                        final ok = await ref.read(settingsControllerProvider.notifier).saveAccountIdentity(fullName: nameCtrl.text, email: emailCtrl.text, currentPassword: currentPasswordCtrl.text);
                        if (ok) Navigator.pop(ctx);
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: neon, foregroundColor: ink, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      child: s.isSavingProfile ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: ink)) : const Text('Save Changes', style: TextStyle(fontWeight: FontWeight.w700)),
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sheetField(TextEditingController controller, String hint, TextInputType type, {bool obscureText = false, Widget? suffixIcon}) {
    return TextField(
      controller: controller,
      keyboardType: type,
      obscureText: obscureText,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: muted),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: raised,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.16)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: neon),
        ),
      ),
    );
  }

  Future<void> _showChangePasswordSheet(BuildContext context, WidgetRef ref) async {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    final hideCurrent = ValueNotifier<bool>(true);
    final hideNew = ValueNotifier<bool>(true);
    final hideConfirm = ValueNotifier<bool>(true);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          decoration: const BoxDecoration(color: card, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 42, height: 4, decoration: BoxDecoration(color: Colors.white.withOpacity(0.18), borderRadius: BorderRadius.circular(4)))),
                const SizedBox(height: 14),
                const Text('Change Password', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18)),
                const SizedBox(height: 14),
                ValueListenableBuilder<bool>(valueListenable: hideCurrent, builder: (_, hidden, __) => _sheetField(currentCtrl, 'Current Password', TextInputType.visiblePassword, obscureText: hidden, suffixIcon: IconButton(onPressed: () => hideCurrent.value = !hidden, icon: Icon(hidden ? CupertinoIcons.eye : CupertinoIcons.eye_slash, color: muted, size: 18)))),
                const SizedBox(height: 10),
                ValueListenableBuilder<bool>(valueListenable: hideNew, builder: (_, hidden, __) => _sheetField(newCtrl, 'New Password', TextInputType.visiblePassword, obscureText: hidden, suffixIcon: IconButton(onPressed: () => hideNew.value = !hidden, icon: Icon(hidden ? CupertinoIcons.eye : CupertinoIcons.eye_slash, color: muted, size: 18)))),
                const SizedBox(height: 10),
                ValueListenableBuilder<bool>(valueListenable: hideConfirm, builder: (_, hidden, __) => _sheetField(confirmCtrl, 'Confirm New Password', TextInputType.visiblePassword, obscureText: hidden, suffixIcon: IconButton(onPressed: () => hideConfirm.value = !hidden, icon: Icon(hidden ? CupertinoIcons.eye : CupertinoIcons.eye_slash, color: muted, size: 18)))),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: Builder(builder: (ctx) {
                    final s = ref.watch(settingsControllerProvider);
                    return ElevatedButton(
                      onPressed: s.isSavingPassword ? null : () async {
                        final ok = await ref.read(settingsControllerProvider.notifier).updatePasswordRealtime(currentPassword: currentCtrl.text, newPassword: newCtrl.text, confirmPassword: confirmCtrl.text);
                        if (ok) Navigator.pop(ctx);
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: neon, foregroundColor: ink, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      child: s.isSavingPassword ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: ink)) : const Text('Update Password', style: TextStyle(fontWeight: FontWeight.w700)),
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showSupportDialog(BuildContext context, WidgetRef ref) async {
    final subjectCtrl = TextEditingController();
    final messageCtrl = TextEditingController();

    final submitted = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A0330),
        title: const Text('Contact Support', style: TextStyle(color: Colors.white)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: subjectCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'Subject', hintStyle: TextStyle(color: Color(0xFF8484A0)))),
          const SizedBox(height: 10),
          TextField(controller: messageCtrl, maxLines: 4, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'Describe your issue', hintStyle: TextStyle(color: Color(0xFF8484A0)))),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel', style: TextStyle(color: Color(0xFF8484A0)))),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Submit', style: TextStyle(color: Color(0xFFCBFF47)))),
        ],
      ),
    );

    if (submitted != true) return;

    // call support service
    ref.read(settingsControllerProvider.notifier).openSupportCenter();
  }

  void _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A0330),
        title: const Text('Log Out', style: TextStyle(color: Colors.white)),
        content: const Text('Are you sure you want to log out?', style: TextStyle(color: Color(0xFF8484A0))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel', style: TextStyle(color: Color(0xFF8484A0)))),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Log Out', style: TextStyle(color: Color(0xFFFF4F4F)))),
        ],
      ),
    );
    if (confirmed != true) return;

    await ref.read(settingsControllerProvider.notifier).logout();
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (r) => false);
  }

  void _showDeleteAccountDialog(BuildContext context, WidgetRef ref) async {
    final reasonCtrl = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A0330),
        title: const Text('Delete Account', style: TextStyle(color: Colors.white)),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Your request will be reviewed by support before permanent deletion.', style: TextStyle(color: Color(0xFF8484A0))),
          const SizedBox(height: 10),
          TextField(controller: reasonCtrl, maxLines: 3, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'Reason for deletion', hintStyle: TextStyle(color: Color(0xFF8484A0)))),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel', style: TextStyle(color: Color(0xFF8484A0)))),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Submit Request', style: TextStyle(color: Color(0xFFFF4F4F)))),
        ],
      ),
    );

    if (confirmed != true) return;

    await ref.read(settingsControllerProvider.notifier).deleteAccount(reasonCtrl.text);
    await ref.read(settingsControllerProvider.notifier).logout();
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (r) => false);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsControllerProvider);
    final p = ref.watch(userProfileControllerProvider);

    return Scaffold(
      backgroundColor: ink,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(icon: const Icon(CupertinoIcons.back, color: Colors.white), onPressed: () => Navigator.pop(context)),
        centerTitle: true,
        title: const Text('Settings', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
      body: Stack(
        children: [
          Positioned.fill(child: trainerBackground()),
          ListView(
            padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + kToolbarHeight + 20, 20, 20),
            physics: const BouncingScrollPhysics(),
            children: [
              _buildUserCard(context, ref),
              const SizedBox(height: 28),
              _buildSectionHeader('Preferences'),
              const SizedBox(height: 10),
              _buildCard(children: [
                _buildToggle(icon: CupertinoIcons.bell_fill, iconColor: sky, label: 'Push Notifications', subtitle: 'Session reminders & updates', value: s.notificationsEnabled, onChanged: (v) => ref.read(settingsControllerProvider.notifier).toggleNotifications(v)),
                _buildDivider(),
                _buildToggle(icon: CupertinoIcons.envelope_fill, iconColor: lilac, label: 'Email Updates', subtitle: 'Weekly summaries & offers', value: s.emailUpdatesEnabled, onChanged: (v) => ref.read(settingsControllerProvider.notifier).toggleEmailUpdates(v)),
                _buildDivider(),
                _buildToggle(icon: CupertinoIcons.hand_thumbsup_fill, iconColor: neon, label: 'Biometric Login', subtitle: 'Use Face ID or fingerprint', value: s.biometricsEnabled, onChanged: (v) => ref.read(settingsControllerProvider.notifier).toggleBiometrics(v)),
              ]),
              const SizedBox(height: 24),
              _buildSectionHeader('Account'),
              const SizedBox(height: 10),
              _buildCard(children: [
                _buildArrowRow(icon: CupertinoIcons.pencil, iconColor: sky, label: 'Change Gmail', onTap: () => _showEditProfileSheet(context, ref)),
                _buildDivider(),
                _buildArrowRow(icon: CupertinoIcons.lock_fill, iconColor: lilac, label: 'Change Password', onTap: () => _showChangePasswordSheet(context, ref)),
                _buildDivider(),
                _buildArrowRow(icon: CupertinoIcons.creditcard_fill, iconColor: neon, label: 'Payment Methods', onTap: () => ref.read(settingsControllerProvider.notifier).openPaymentMethods()),
              ]),
              const SizedBox(height: 24),
              _buildSectionHeader('About'),
              const SizedBox(height: 10),
              _buildCard(children: [
                _buildArrowRow(icon: CupertinoIcons.info_circle_fill, iconColor: sky, label: 'App Version', trailing: const Text('1.0.0', style: TextStyle(color: muted, fontSize: 13)), onTap: () => ref.read(settingsControllerProvider.notifier).openAppVersion()),
                _buildDivider(),
                _buildArrowRow(icon: CupertinoIcons.doc_text_fill, iconColor: lilac, label: 'Privacy Policy', onTap: () => ref.read(settingsControllerProvider.notifier).openPrivacyPolicy()),
                _buildDivider(),
                _buildArrowRow(icon: CupertinoIcons.doc_plaintext, iconColor: muted, label: 'Terms of Service', onTap: () => ref.read(settingsControllerProvider.notifier).openTermsOfService()),
                _buildDivider(),
                _buildArrowRow(icon: CupertinoIcons.question_circle_fill, iconColor: sky, label: 'Help & Support', onTap: () => _showSupportDialog(context, ref)),
              ]),
              const SizedBox(height: 24),
              _buildCard(children: [
                _buildArrowRow(icon: CupertinoIcons.square_arrow_right, iconColor: coral, label: 'Log Out', labelColor: coral, showChevron: false, onTap: () => _confirmLogout(context, ref)),
                _buildDivider(),
                _buildArrowRow(icon: CupertinoIcons.trash_fill, iconColor: coral, label: 'Delete Account', labelColor: coral, showChevron: false, onTap: () => _showDeleteAccountDialog(context, ref)),
              ]),
              const SizedBox(height: 40),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUserCard(BuildContext context, WidgetRef ref) {
    final p = ref.watch(userProfileControllerProvider);
    return GestureDetector(
      onTap: () => _showEditProfileSheet(context, ref),
      child: LiquidTile(
        radius: 16,
        padding: const EdgeInsets.all(16),
        accent: kLilac,
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: lilac.withOpacity(0.15),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: lilac.withOpacity(0.3)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: p.photoUrl == null ? const Icon(CupertinoIcons.person_fill, color: lilac, size: 28) : Image.network(p.photoUrl!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(CupertinoIcons.person_fill, color: lilac, size: 28)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.name ?? '', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
                  const SizedBox(height: 3),
                  Text(p.email?.isNotEmpty == true ? p.email! : 'No email linked', style: TextStyle(color: muted, fontSize: 13)),
                ],
              ),
            ),
            Icon(CupertinoIcons.pencil, color: muted, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String label) {
    return Text(label, style: TextStyle(color: muted, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.8));
  }

  Widget _buildCard({required List<Widget> children}) {
    return LiquidTile(radius: 16, padding: EdgeInsets.zero, accent: kSky, child: Column(children: children));
  }

  Widget _buildDivider() => Container(height: 1, margin: const EdgeInsets.only(left: 56), color: Colors.white.withOpacity(0.12));

  Widget _buildToggle({required IconData icon, required Color iconColor, required String label, required String subtitle, required bool value, required Function(bool) onChanged}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(width: 36, height: 36, decoration: BoxDecoration(color: iconColor.withOpacity(0.12), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: iconColor, size: 18)),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500, fontSize: 14)), Text(subtitle, style: TextStyle(color: muted, fontSize: 11))])),
          CupertinoSwitch(value: value, onChanged: (v) => onChanged(v), activeColor: neon, trackColor: raised),
        ],
      ),
    );
  }

  Widget _buildArrowRow({required IconData icon, required Color iconColor, required String label, required VoidCallback onTap, Color labelColor = Colors.white, bool showChevron = true, Widget? trailing}) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(width: 36, height: 36, decoration: BoxDecoration(color: iconColor.withOpacity(0.12), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: iconColor, size: 18)),
            const SizedBox(width: 14),
            Expanded(child: Text(label, style: TextStyle(color: labelColor, fontWeight: FontWeight.w500, fontSize: 14))),
            if (trailing != null) trailing,
            if (showChevron) Icon(CupertinoIcons.chevron_right, color: muted, size: 16),
          ],
        ),
      ),
    );
  }
}
