import 'package:gym_management_app/core/models/trainer_model.dart';

abstract class TrainerState {
  const TrainerState();
}

class TrainerInitial extends TrainerState {
  const TrainerInitial();
}

class TrainerLoading extends TrainerState {
  const TrainerLoading();
}

class TrainerLoaded extends TrainerState {
  final List<TrainerModel> trainers;
  const TrainerLoaded(this.trainers);
}

class TrainerDetailLoaded extends TrainerState {
  final TrainerModel trainer;
  const TrainerDetailLoaded(this.trainer);
}

class TrainerSuccess extends TrainerState {
  final String message;
  const TrainerSuccess(this.message);
}

class TrainerError extends TrainerState {
  final String message;
  const TrainerError(this.message);
}
