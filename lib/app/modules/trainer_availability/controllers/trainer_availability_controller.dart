import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/snackbar_service.dart';

class TrainerAvailabilityDay {
  const TrainerAvailabilityDay({
    required this.active,
    required this.startTime,
    required this.endTime,
  });

  final bool active;
  final String startTime;
  final String endTime;

  TrainerAvailabilityDay copyWith({
    bool? active,
    String? startTime,
    String? endTime,
  }) {
    return TrainerAvailabilityDay(
      active: active ?? this.active,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
    );
  }
}

class TrainerAvailabilityState {
  const TrainerAvailabilityState({required this.availability});

  final Map<String, TrainerAvailabilityDay> availability;

  TrainerAvailabilityState copyWith({
    Map<String, TrainerAvailabilityDay>? availability,
  }) {
    return TrainerAvailabilityState(
      availability: availability ?? this.availability,
    );
  }
}

final trainerAvailabilityControllerProvider =
    NotifierProvider<TrainerAvailabilityController, TrainerAvailabilityState>(
      TrainerAvailabilityController.new,
    );

class TrainerAvailabilityController extends Notifier<TrainerAvailabilityState> {
  @override
  TrainerAvailabilityState build() {
    return TrainerAvailabilityState(
      availability: const {
        'Mon': TrainerAvailabilityDay(active: false, startTime: '09:00', endTime: '17:00'),
        'Tue': TrainerAvailabilityDay(active: false, startTime: '09:00', endTime: '17:00'),
        'Wed': TrainerAvailabilityDay(active: false, startTime: '09:00', endTime: '17:00'),
        'Thu': TrainerAvailabilityDay(active: false, startTime: '09:00', endTime: '17:00'),
        'Fri': TrainerAvailabilityDay(active: false, startTime: '09:00', endTime: '17:00'),
        'Sat': TrainerAvailabilityDay(active: false, startTime: '10:00', endTime: '16:00'),
        'Sun': TrainerAvailabilityDay(active: false, startTime: '10:00', endTime: '16:00'),
      },
    );
  }

  int get activeCount =>
      state.availability.values.where((day) => day.active).length;

  void toggleDay(String day) {
    final current = state.availability[day];
    if (current == null) return;
    final next = current.copyWith(active: !current.active);
    final updated = Map<String, TrainerAvailabilityDay>.from(
      state.availability,
    )..[day] = next;
    state = state.copyWith(availability: updated);
  }

  void setStartTime(String day, String time) {
    final current = state.availability[day];
    if (current == null) return;
    final updated = Map<String, TrainerAvailabilityDay>.from(
      state.availability,
    )..[day] = current.copyWith(startTime: time);
    state = state.copyWith(availability: updated);
  }

  void setEndTime(String day, String time) {
    final current = state.availability[day];
    if (current == null) return;
    final updated = Map<String, TrainerAvailabilityDay>.from(
      state.availability,
    )..[day] = current.copyWith(endTime: time);
    state = state.copyWith(availability: updated);
  }

  void saveAvailability() {
    // TODO: Implement saving to Firestore
    SnackbarService.show(
      'Success',
      'Availability saved! $activeCount days active.',
    );
  }
}
