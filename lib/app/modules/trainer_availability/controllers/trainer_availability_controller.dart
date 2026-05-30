import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/snackbar_service.dart';

class TrainerDayAvailability {
  final bool active;
  final String startTime;
  final String endTime;

  TrainerDayAvailability({
    required this.active,
    required this.startTime,
    required this.endTime,
  });

  TrainerDayAvailability copyWith({
    bool? active,
    String? startTime,
    String? endTime,
  }) {
    return TrainerDayAvailability(
      active: active ?? this.active,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
    );
  }
}

class TrainerAvailabilityState {
  final Map<String, TrainerDayAvailability> availability;
  final int activeCount;

  TrainerAvailabilityState({
    required this.availability,
    required this.activeCount,
  });

  TrainerAvailabilityState copyWith({
    Map<String, TrainerDayAvailability>? availability,
    int? activeCount,
  }) {
    return TrainerAvailabilityState(
      availability: availability ?? this.availability,
      activeCount: activeCount ?? this.activeCount,
    );
  }
}

class TrainerAvailabilityController extends Notifier<TrainerAvailabilityState> {
  @override
  TrainerAvailabilityState build() {
    final initialMap = {
      'Mon': TrainerDayAvailability(active: false, startTime: '09:00', endTime: '17:00'),
      'Tue': TrainerDayAvailability(active: false, startTime: '09:00', endTime: '17:00'),
      'Wed': TrainerDayAvailability(active: false, startTime: '09:00', endTime: '17:00'),
      'Thu': TrainerDayAvailability(active: false, startTime: '09:00', endTime: '17:00'),
      'Fri': TrainerDayAvailability(active: false, startTime: '09:00', endTime: '17:00'),
      'Sat': TrainerDayAvailability(active: false, startTime: '10:00', endTime: '16:00'),
      'Sun': TrainerDayAvailability(active: false, startTime: '10:00', endTime: '16:00'),
    };
    return TrainerAvailabilityState(
      availability: initialMap,
      activeCount: 0,
    );
  }

  void toggleDay(String day) {
    final currentDay = state.availability[day]!;
    final updatedDay = currentDay.copyWith(active: !currentDay.active);
    final updatedMap = Map<String, TrainerDayAvailability>.from(state.availability);
    updatedMap[day] = updatedDay;
    
    state = state.copyWith(
      availability: updatedMap,
      activeCount: updatedMap.values.where((d) => d.active).length,
    );
  }

  void setStartTime(String day, String time) {
    final currentDay = state.availability[day]!;
    final updatedDay = currentDay.copyWith(startTime: time);
    final updatedMap = Map<String, TrainerDayAvailability>.from(state.availability);
    updatedMap[day] = updatedDay;
    state = state.copyWith(availability: updatedMap);
  }

  void setEndTime(String day, String time) {
    final currentDay = state.availability[day]!;
    final updatedDay = currentDay.copyWith(endTime: time);
    final updatedMap = Map<String, TrainerDayAvailability>.from(state.availability);
    updatedMap[day] = updatedDay;
    state = state.copyWith(availability: updatedMap);
  }

  void saveAvailability() {
    SnackbarService.show('Success', 'Availability saved! ${state.activeCount} days active.');
  }
}

final trainerAvailabilityControllerProvider = NotifierProvider<TrainerAvailabilityController, TrainerAvailabilityState>(
  TrainerAvailabilityController.new,
);
