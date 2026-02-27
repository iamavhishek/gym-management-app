import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gym_management_app/core/config/constants.dart';
import 'package:gym_management_app/core/models/user_model.dart';
import 'package:gym_management_app/core/repositories/storage_repository.dart';
import 'package:gym_management_app/core/repositories/user_management_repository.dart';
import 'package:gym_management_app/core/utils/logger.dart';

part 'trainer_management_event.dart';
part 'trainer_management_state.dart';

class TrainerManagementBloc
    extends Bloc<TrainerManagementEvent, TrainerManagementState> {
  final UserManagementRepository _repository;
  final StorageRepository _storageRepository;

  TrainerManagementBloc(this._repository, this._storageRepository)
    : super(const TrainerManagementInitial()) {
    on<FetchTrainers>((event, emit) async {
      emit(const TrainerManagementLoading());
      try {
        final gymId = await _storageRepository.getString(
          AppConstants.selectedGymIdKey,
        );
        if (gymId == null) {
          emit(const TrainerManagementError('No gym selected'));
          return;
        }
        final trainers = await _repository.getUsers('trainer', gymId);
        emit(TrainerManagementLoaded(trainers));
      } catch (e) {
        GymLogger.error('Fetch trainers failed', error: e);
        emit(TrainerManagementError(e.toString()));
      }
    });

    on<CreateTrainer>((event, emit) async {
      emit(const TrainerManagementLoading());
      try {
        final gymId = await _storageRepository.getString(
          AppConstants.selectedGymIdKey,
        );
        if (gymId == null) {
          emit(const TrainerManagementError('No gym selected'));
          return;
        }
        await _repository.createUser('trainer', gymId, event.data);
        emit(const TrainerManagementSuccess('Trainer created successfully'));
        add(const FetchTrainers());
      } catch (e) {
        GymLogger.error('Create trainer failed', error: e);
        emit(TrainerManagementError(e.toString()));
      }
    });

    on<UpdateTrainer>((event, emit) async {
      emit(const TrainerManagementLoading());
      try {
        final gymId = await _storageRepository.getString(
          AppConstants.selectedGymIdKey,
        );
        if (gymId == null) {
          emit(const TrainerManagementError('No gym selected'));
          return;
        }
        await _repository.updateUser(
          'trainer',
          gymId,
          event.userId,
          event.data,
        );
        emit(const TrainerManagementSuccess('Trainer updated successfully'));
        add(const FetchTrainers());
      } catch (e) {
        GymLogger.error('Update trainer failed', error: e);
        emit(TrainerManagementError(e.toString()));
      }
    });

    on<DeleteTrainer>((event, emit) async {
      emit(const TrainerManagementLoading());
      try {
        final gymId = await _storageRepository.getString(
          AppConstants.selectedGymIdKey,
        );
        if (gymId == null) {
          emit(const TrainerManagementError('No gym selected'));
          return;
        }
        await _repository.deleteUser('trainer', gymId, event.userId);
        emit(const TrainerManagementSuccess('Trainer deleted successfully'));
        add(const FetchTrainers());
      } catch (e) {
        GymLogger.error('Delete trainer failed', error: e);
        emit(TrainerManagementError(e.toString()));
      }
    });
  }
}
