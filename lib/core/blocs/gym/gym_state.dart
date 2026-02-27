import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gym_management_app/core/models/gym_model.dart';

part 'gym_state.freezed.dart';

@freezed
class GymState with _$GymState {
  const factory GymState.initial() = GymInitial;
  const factory GymState.loading() = GymLoading;
  const factory GymState.loaded({
    required List<GymModel> availableGyms,
    GymModel? selectedGym,
  }) = GymLoaded;
  const factory GymState.error(String message) = GymError;
  const factory GymState.needsSelection(List<GymModel> availableGyms) =
      GymNeedsSelection;
}
