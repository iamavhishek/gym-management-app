import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gym_management_app/core/blocs/trainer/trainer_event.dart';
import 'package:gym_management_app/core/blocs/trainer/trainer_state.dart';
import 'package:gym_management_app/core/repositories/trainer_repository.dart';
import 'package:gym_management_app/core/utils/logger.dart';

class TrainerBloc extends Bloc<TrainerEvent, TrainerState> {
  final TrainerRepository _trainerRepository;

  TrainerBloc(this._trainerRepository) : super(const TrainerInitial()) {
    on<FetchTrainers>((event, emit) async {
      emit(const TrainerLoading());
      try {
        final trainers = await _trainerRepository.getTrainers();
        emit(TrainerLoaded(trainers));
      } catch (e) {
        GymLogger.error('Fetch trainers failed', error: e);
        emit(TrainerError(e.toString()));
      }
    });

    on<FetchTrainerDetails>((event, emit) async {
      emit(const TrainerLoading());
      try {
        final trainer = await _trainerRepository.getTrainerById(event.id);
        emit(TrainerDetailLoaded(trainer));
      } catch (e) {
        GymLogger.error('Fetch trainer details failed', error: e);
        emit(TrainerError(e.toString()));
      }
    });

    on<CreateTrainer>((event, emit) async {
      emit(const TrainerLoading());
      try {
        await _trainerRepository.createTrainer(event.data);
        emit(const TrainerSuccess('Trainer created successfully'));
      } catch (e) {
        GymLogger.error('Create trainer failed', error: e);
        emit(TrainerError(e.toString()));
      }
    });

    on<UpdateTrainer>((event, emit) async {
      emit(const TrainerLoading());
      try {
        await _trainerRepository.updateTrainer(event.id, event.data);
        emit(const TrainerSuccess('Trainer updated successfully'));
      } catch (e) {
        GymLogger.error('Update trainer failed', error: e);
        emit(TrainerError(e.toString()));
      }
    });
  }
}
