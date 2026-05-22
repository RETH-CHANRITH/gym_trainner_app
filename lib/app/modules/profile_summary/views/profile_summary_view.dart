import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../services/user_profile_service.dart';
import '../../../routes/app_router.dart';
import '../../../../config/glass_ui.dart';

class ProfileSummaryView extends ConsumerWidget {
  const ProfileSummaryView({Key? key}) : super(key: key);

  Future<void> _openEditSheet(BuildContext context, WidgetRef ref) async {
    final p = ref.read(userProfileControllerProvider);
    final nameCtrl = TextEditingController(text: p.name ?? '');
    final ageCtrl = TextEditingController(text: (p.age ?? 0).toString());
    final weightCtrl = TextEditingController(text: (p.weight ?? 0).toString());
    final heightCtrl = TextEditingController(text: (p.height ?? 0).toString());

    final genders = ['Male', 'Female', 'Other'];
    final goals = [
      'Weight Loss',
      'Muscle Gain',
      'Build Endurance',
      'Improve Flexibility',
    ];
    final activities = [
      'Sedentary',
      'Lightly Active',
      'Moderately Active',
      'Very Active',
    ];
    final fitnessLevels = ['Beginner', 'Intermediate', 'Advanced'];

    String selectedGender = p.gender ?? genders.first;
    String selectedGoal = p.fitnessGoal ?? goals.first;
    String selectedActivity = p.activityLevel ?? activities.first;
    String selectedFitness = p.fitnessLevel ?? fitnessLevels.first;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          decoration: const BoxDecoration(
            color: Color(0xFF17171F),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: SingleChildScrollView(
            child: StatefulBuilder(builder: (context, setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text('Edit Profile',
                      style: GoogleFonts.dmSans(
                          color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 14),
                  Center(
                    child: Consumer(builder: (context, r, _) {
                      final live = r.watch(userProfileControllerProvider);
                      return Column(
                        children: [
                          Stack(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(colors: [kNeon, kSky]),
                                  borderRadius: BorderRadius.circular(48),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(45),
                                  child: SizedBox(
                                    width: 90,
                                    height: 90,
                                    child: live.photoUrl != null && live.photoUrl!.isNotEmpty
                                        ? Image.network(live.photoUrl!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(
                                            color: const Color(0xFF1E1E28),
                                            child: const Icon(Icons.person_rounded, color: kMuted, size: 30),
                                          ))
                                        : Container(
                                            color: const Color(0xFF1E1E28),
                                            child: const Icon(Icons.person_rounded, color: kMuted, size: 30),
                                          ),
                                  ),
                                ),
                              ),
                              Positioned(
                                right: 0,
                                bottom: 0,
                                child: Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(colors: [kNeon, kSky]),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: const Color(0xFF17171F), width: 2),
                                  ),
                                  child: live.isUploadingPhoto
                                      ? const Padding(padding: EdgeInsets.all(7), child: CircularProgressIndicator(strokeWidth: 2, color: kInk))
                                      : const Icon(Icons.camera_alt_rounded, size: 16, color: kInk),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: live.isUploadingPhoto ? null : () => r.read(userProfileControllerProvider.notifier).pickAndUploadProfilePhoto(),
                            child: Text(live.isUploadingPhoto ? 'Uploading...' : 'Change photo', style: GoogleFonts.dmSans(color: kNeon, fontWeight: FontWeight.w700)),
                          ),
                        ],
                      );
                    }),
                  ),
                  const SizedBox(height: 14),
                  _editField(nameCtrl, 'Full Name', keyboardType: TextInputType.name),
                  const SizedBox(height: 10),
                  _editField(ageCtrl, 'Age', keyboardType: TextInputType.number),
                  const SizedBox(height: 10),
                  _editField(weightCtrl, 'Weight (kg)', keyboardType: TextInputType.number),
                  const SizedBox(height: 10),
                  _editField(heightCtrl, 'Height (cm)', keyboardType: TextInputType.number),
                  const SizedBox(height: 10),
                  _dropdownField(label: 'Gender', value: selectedGender, items: genders, onChanged: (v) => setState(() => selectedGender = v)),
                  const SizedBox(height: 10),
                  _dropdownField(label: 'Fitness Goal', value: selectedGoal, items: goals, onChanged: (v) => setState(() => selectedGoal = v)),
                  const SizedBox(height: 10),
                  _dropdownField(label: 'Activity Level', value: selectedActivity, items: activities, onChanged: (v) => setState(() => selectedActivity = v)),
                  const SizedBox(height: 10),
                  _dropdownField(label: 'Fitness Level', value: selectedFitness, items: fitnessLevels, onChanged: (v) => setState(() => selectedFitness = v)),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        // call notifier to update profile
                        ref.read(userProfileControllerProvider.notifier).updateProfile(
                          fullName: nameCtrl.text,
                          selectedGender: selectedGender,
                          selectedAge: int.tryParse(ageCtrl.text) ?? 0,
                          selectedWeight: int.tryParse(weightCtrl.text) ?? 0,
                          selectedHeight: int.tryParse(heightCtrl.text) ?? 0,
                          selectedGoal: selectedGoal,
                          selectedActivity: selectedActivity,
                          selectedFitness: selectedFitness,
                        );

                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: kNeon, foregroundColor: kInk, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      child: Text('Save Changes', style: GoogleFonts.dmSans(fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _editField(TextEditingController controller, String hint, {TextInputType keyboardType = TextInputType.text}) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: GoogleFonts.dmSans(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.dmSans(color: kMuted),
        filled: true,
        fillColor: const Color(0xFF1E1E28),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.white.withOpacity(0.18))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: kNeon)),
      ),
    );
  }

  Widget _dropdownField({required String label, required String value, required List<String> items, required ValueChanged<String> onChanged}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(color: const Color(0xFF1E1E28), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white.withOpacity(0.18))),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: const Color(0xFF17171F),
          style: GoogleFonts.dmSans(color: Colors.white),
          iconEnabledColor: kNeon,
          items: items.map((e) => DropdownMenuItem<String>(value: e, child: Text(e))).toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
          hint: Text(label, style: GoogleFonts.dmSans(color: kMuted)),
        ),
      ),
    );
  }

  Widget _profileInfoCard({required IconData icon, required String title, required String value, required Color accent}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: const Color(0xFF1E1E28), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white.withOpacity(0.06))),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: accent.withOpacity(0.12)),
            child: Icon(icon, color: accent),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w500, color: kMuted)),
              const SizedBox(height: 3),
              Text(value, style: GoogleFonts.dmSans(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white)),
            ]),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(userProfileControllerProvider);
    return Scaffold(
      backgroundColor: kInk,
      extendBodyBehindAppBar: true,
      appBar: glassAppBar(title: 'Profile Summary', onBack: () => AppRouter.pop()),
      body: Stack(children: [
        Positioned.fill(child: trainerBackground()),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
              const SizedBox(height: 18),
              Expanded(
                child: Column(children: [
                  Stack(children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(gradient: const LinearGradient(colors: [kNeon, kSky]), borderRadius: BorderRadius.circular(52)),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(49),
                        child: SizedBox(
                          width: 98,
                          height: 98,
                          child: p.photoUrl != null && p.photoUrl!.isNotEmpty
                              ? Image.network(p.photoUrl!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: const Color(0xFF1E1E28), child: const Icon(Icons.person_rounded, color: kMuted, size: 34)))
                              : Container(color: const Color(0xFF1E1E28), child: const Icon(Icons.person_rounded, color: kMuted, size: 34)),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: p.isUploadingPhoto ? null : () => ref.read(userProfileControllerProvider.notifier).pickAndUploadProfilePhoto(),
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(gradient: const LinearGradient(colors: [kNeon, kSky], begin: Alignment.topLeft, end: Alignment.bottomRight), borderRadius: BorderRadius.circular(17), border: Border.all(color: const Color(0xFF17171F), width: 2)),
                          child: p.isUploadingPhoto ? const Padding(padding: EdgeInsets.all(7), child: CircularProgressIndicator(strokeWidth: 2, color: kInk)) : const Icon(Icons.edit_rounded, size: 17, color: kInk),
                        ),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 10),
                  Text(p.name ?? '', style: GoogleFonts.dmSans(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white), textAlign: TextAlign.center),
                  const SizedBox(height: 4),
                  Text(p.email != null && p.email!.isNotEmpty ? p.email! : 'No email linked', style: GoogleFonts.dmSans(fontSize: 13, color: kMuted, fontWeight: FontWeight.w500), textAlign: TextAlign.center),
                  const SizedBox(height: 10),
                  Text('Review your information before continuing', style: GoogleFonts.dmSans(fontSize: 13, color: kMuted), textAlign: TextAlign.center),
                  const SizedBox(height: 18),
                  Expanded(child: SingleChildScrollView(physics: const BouncingScrollPhysics(), child: Column(children: [
                    _profileInfoCard(icon: Icons.person_rounded, title: 'Gender', value: p.gender ?? '', accent: kNeon),
                    const SizedBox(height: 12),
                    _profileInfoCard(icon: Icons.cake_rounded, title: 'Age', value: '${p.age ?? 0} years', accent: kCoral),
                    const SizedBox(height: 12),
                    _profileInfoCard(icon: Icons.monitor_weight_rounded, title: 'Weight', value: '${p.weight ?? 0} kg', accent: kSky),
                    const SizedBox(height: 12),
                    _profileInfoCard(icon: Icons.straighten_rounded, title: 'Height', value: '${p.height ?? 0} cm', accent: kLilac),
                    const SizedBox(height: 12),
                    _profileInfoCard(icon: Icons.emoji_events_rounded, title: 'Fitness Goal', value: p.fitnessGoal ?? '', accent: kNeon),
                    const SizedBox(height: 12),
                    _profileInfoCard(icon: Icons.bolt_rounded, title: 'Activity Level', value: p.activityLevel ?? '', accent: kCoral),
                    const SizedBox(height: 12),
                    _profileInfoCard(icon: Icons.fitness_center_rounded, title: 'Fitness Level', value: p.fitnessLevel ?? '', accent: kSky),
                  ]))),
                ]),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _openEditSheet(context, ref),
                      child: LiquidTile(
                        radius: 28,
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                        child: Center(
                          child: Text('Edit', style: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.w700, color: kNeon)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => AppRouter.pop(),
                      child: LiquidTile(
                        radius: 28,
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                        child: Center(
                          child: Text('Done', style: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.w700, color: kSky)),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
            ]),
          ),
        ),
      ]),
    );
  }
}
