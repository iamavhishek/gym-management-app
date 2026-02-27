import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gym_management_app/core/models/gym_model.dart';

part 'gym_event.freezed.dart';

@freezed
abstract class GymEvent with _$GymEvent {
  const factory GymEvent.started() = GymStarted;
  const factory GymEvent.fetchMyGyms() = FetchMyGyms;
  const factory GymEvent.switchGym(GymModel gym) = SwitchGym;
}
