abstract class TrainerEvent {
  const TrainerEvent();
}

class FetchTrainers extends TrainerEvent {
  const FetchTrainers();
}

class FetchTrainerDetails extends TrainerEvent {
  final String id;
  const FetchTrainerDetails(this.id);
}

class CreateTrainer extends TrainerEvent {
  final Map<String, dynamic> data;
  const CreateTrainer(this.data);
}

class UpdateTrainer extends TrainerEvent {
  final String id;
  final Map<String, dynamic> data;
  const UpdateTrainer({required this.id, required this.data});
}
