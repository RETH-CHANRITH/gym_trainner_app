import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../routes/app_router.dart';
import '../../../../config/glass_ui.dart';
import '../controllers/book_session_controller.dart';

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

class BookSessionView extends ConsumerWidget {
  const BookSessionView({super.key});

  String _uiDate(DateTime date) {
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${weekdays[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(bookSessionControllerProvider);
    final controller = ref.read(bookSessionControllerProvider.notifier);
    return Scaffold(
      backgroundColor: ink,
      appBar: AppBar(
        backgroundColor: surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(CupertinoIcons.back, color: Colors.white),
          onPressed: () => AppRouter.pop(),
        ),
        centerTitle: true,
        title: const Text(
          'Book a Session',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
      body: Stack(
        children: [
          Positioned.fill(child: trainerBackground()),
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTrainerCard(state),
                const SizedBox(height: 24),
                _buildSectionLabel('Session Type'),
                const SizedBox(height: 12),
                _buildSessionTypes(state, controller),
                const SizedBox(height: 24),
                _buildSectionLabel('Select Date'),
                const SizedBox(height: 12),
                _buildDatePicker(context, state, controller),
                const SizedBox(height: 10),
                _buildQuickDateChips(state, controller),
                const SizedBox(height: 24),
                _buildSectionLabel('Morning'),
                const SizedBox(height: 12),
                _buildSlots(state, controller, controller.morningSlots),
                const SizedBox(height: 20),
                _buildSectionLabel('Afternoon'),
                const SizedBox(height: 12),
                _buildSlots(state, controller, controller.afternoonSlots),
                const SizedBox(height: 20),
                _buildSectionLabel('Evening'),
                const SizedBox(height: 12),
                _buildSlots(state, controller, controller.eveningSlots),
                const SizedBox(height: 26),
                _buildBookingSummary(state),
                const SizedBox(height: 32),
                _buildConfirmButton(state, controller),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrainerCard(BookSessionState state) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: stroke),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: neon.withOpacity(0.15),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: neon.withOpacity(0.3)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child:
                  state.portrait != null
                      ? Image.network(
                    'https://randomuser.me/api/portraits/men/${state.portrait}.jpg',
                        fit: BoxFit.cover,
                        errorBuilder:
                            (_, __, ___) => const Icon(
                              CupertinoIcons.person_fill,
                              color: neon,
                              size: 28,
                            ),
                      )
                      : const Icon(
                        CupertinoIcons.person_fill,
                        color: neon,
                        size: 28,
                      ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.trainerName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  state.specialty,
                  style: TextStyle(color: muted, fontSize: 13),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(CupertinoIcons.star_fill, color: neon, size: 12),
                    const SizedBox(width: 4),
                    const Text(
                      '4.9',
                      style: TextStyle(
                        color: neon,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Icon(
                      CupertinoIcons.money_dollar_circle,
                      color: muted,
                      size: 12,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '\$${state.price}/session',
                      style: TextStyle(color: muted, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w700,
        fontSize: 15,
      ),
    );
  }

  Widget _buildSessionTypes(
    BookSessionState state,
    BookSessionController controller,
  ) {
    return Row(
      children:
          controller.sessionTypes.map((type) {
            final selected = state.selectedType == type;
            return Padding(
              padding: const EdgeInsets.only(right: 10),
              child: GestureDetector(
                onTap: () => controller.pickType(type),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: selected ? neon.withOpacity(0.15) : card,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: selected ? neon : stroke,
                      width: selected ? 2 : 1,
                    ),
                  ),
                  child: Text(
                    type,
                    style: TextStyle(
                      color: selected ? neon : muted,
                      fontWeight:
                          selected ? FontWeight.w700 : FontWeight.w400,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
    );
  }

  Widget _buildDatePicker(
    BuildContext context,
    BookSessionState state,
    BookSessionController controller,
  ) {
    final picked = state.selectedDate;
    return GestureDetector(
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: DateTime.now().add(const Duration(days: 1)),
          firstDate: DateTime.now(),
          lastDate: DateTime.now().add(const Duration(days: 60)),
          builder:
              (ctx, child) => Theme(
                data: ThemeData.dark().copyWith(
                  colorScheme: const ColorScheme.dark(
                    primary: neon,
                    onPrimary: ink,
                    surface: card,
                    onSurface: Colors.white,
                  ),
                  dialogBackgroundColor: surface,
                ),
                child: child!,
              ),
        );
        if (date != null) controller.pickDate(date);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: picked != null ? neon : stroke,
            width: picked != null ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              CupertinoIcons.calendar,
              color: picked != null ? neon : muted,
              size: 20,
            ),
            const SizedBox(width: 12),
            Text(
              picked != null
                  ? '${picked.day}/${picked.month}/${picked.year}'
                  : 'Tap to pick a date',
              style: TextStyle(
                color: picked != null ? Colors.white : muted,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlots(
    BookSessionState state,
    BookSessionController controller,
    List<Map<String, dynamic>> slots,
  ) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children:
          slots.map((slot) {
            final time = slot['time'] as String;
            final available = slot['available'] as bool;
            final selected = state.selectedSlot == time;
            return GestureDetector(
              onTap: available ? () => controller.pickSlot(time) : null,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color:
                      !available
                          ? raised.withOpacity(0.5)
                          : selected
                          ? neon.withOpacity(0.15)
                          : card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color:
                        !available
                            ? stroke.withOpacity(0.4)
                            : selected
                            ? neon
                            : stroke,
                    width: selected ? 2 : 1,
                  ),
                ),
                child: Text(
                  time,
                  style: TextStyle(
                    color:
                        !available
                            ? muted.withOpacity(0.4)
                            : selected
                            ? neon
                            : Colors.white,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                    fontSize: 13,
                    decoration:
                        !available
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                  ),
                ),
              ),
            );
          }).toList(),
    );
  }

  Widget _buildQuickDateChips(
    BookSessionState state,
    BookSessionController controller,
  ) {
    final options = [
      {'label': 'Today', 'days': 0},
      {'label': 'Tomorrow', 'days': 1},
      {'label': '+2 Days', 'days': 2},
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children:
          options.map((opt) {
            final date = DateTime.now().add(
              Duration(days: opt['days']! as int),
            );
            final selected =
                state.selectedDate != null &&
                state.selectedDate!.year == date.year &&
                state.selectedDate!.month == date.month &&
                state.selectedDate!.day == date.day;
            return GestureDetector(
              onTap: () => controller.pickQuickDate(opt['days']! as int),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: selected ? neon.withOpacity(0.16) : card,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: selected ? neon : stroke),
                ),
                child: Text(
                  opt['label']! as String,
                  style: TextStyle(
                    color: selected ? neon : muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            );
          }).toList(),
    );
  }

  Widget _buildBookingSummary(BookSessionState state) {
    final date = state.selectedDate;
    final slot = state.selectedSlot;
    final ready = slot.isNotEmpty && date != null;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ready ? neon.withOpacity(0.7) : stroke),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(CupertinoIcons.doc_text, color: sky, size: 16),
              const SizedBox(width: 8),
              const Text(
                'Booking Summary',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              const Spacer(),
              Text(
                '\$${state.price}',
                style: const TextStyle(
                  color: neon,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(CupertinoIcons.calendar, color: muted, size: 14),
              const SizedBox(width: 8),
              Text(
                date != null ? _uiDate(date) : 'Select a date',
                style: TextStyle(
                  color: date != null ? Colors.white : muted,
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 16),
              Icon(CupertinoIcons.clock, color: muted, size: 14),
              const SizedBox(width: 8),
              Text(
                slot.isNotEmpty ? slot : 'Select time',
                style: TextStyle(
                  color: slot.isNotEmpty ? Colors.white : muted,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(CupertinoIcons.person_2, color: muted, size: 14),
              const SizedBox(width: 8),
              Text(
                state.selectedType,
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmButton(
    BookSessionState state,
    BookSessionController controller,
  ) {
    final enabled =
        state.selectedDate != null &&
        state.selectedSlot.isNotEmpty &&
        !state.isSubmitting;
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: enabled ? controller.confirmBooking : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: enabled ? neon : raised,
          disabledBackgroundColor: raised,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child:
            state.isSubmitting
                ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    valueColor: AlwaysStoppedAnimation<Color>(ink),
                  ),
                )
                : Text(
                  enabled ? 'Confirm Booking' : 'Select Date & Time',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: enabled ? ink : muted,
                  ),
                ),
      ),
    );
  }
}
