part of 'trainer_management_bloc.dart';

abstract class TrainerManagementState {
  const TrainerManagementState();
}

class TrainerManagementInitial extends TrainerManagementState {
  const TrainerManagementInitial();
}

class TrainerManagementLoading extends TrainerManagementState {
  const TrainerManagementLoading();
}

class TrainerManagementLoaded extends TrainerManagementState {
  final List<UserModel> trainers;
  const TrainerManagementLoaded(this.trainers);
}

class TrainerManagementError extends TrainerManagementState {
  final String message;
  const TrainerManagementError(this.message);
}

class TrainerManagementSuccess extends TrainerManagementState {
  final String message;
  const TrainerManagementSuccess(this.message);
}
