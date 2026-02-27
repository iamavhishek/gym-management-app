part of 'trainer_management_bloc.dart';

abstract class TrainerManagementEvent {
  const TrainerManagementEvent();
}

class FetchTrainers extends TrainerManagementEvent {
  const FetchTrainers();
}

class CreateTrainer extends TrainerManagementEvent {
  final Map<String, dynamic> data;
  const CreateTrainer({required this.data});
}

class UpdateTrainer extends TrainerManagementEvent {
  final String userId;
  final Map<String, dynamic> data;
  const UpdateTrainer({
    required this.userId,
    required this.data,
  });
}

class DeleteTrainer extends TrainerManagementEvent {
  final String userId;
  const DeleteTrainer({required this.userId});
}
