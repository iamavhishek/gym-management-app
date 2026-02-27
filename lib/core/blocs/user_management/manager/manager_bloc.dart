import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gym_management_app/core/config/constants.dart';
import 'package:gym_management_app/core/models/user_model.dart';
import 'package:gym_management_app/core/repositories/storage_repository.dart';
import 'package:gym_management_app/core/repositories/user_management_repository.dart';
import 'package:gym_management_app/core/utils/logger.dart';

part 'manager_event.dart';
part 'manager_state.dart';

class ManagerBloc extends Bloc<ManagerEvent, ManagerState> {
  final UserManagementRepository _repository;
  final StorageRepository _storageRepository;

  ManagerBloc(this._repository, this._storageRepository)
    : super(const ManagerInitial()) {
    on<FetchManagers>((event, emit) async {
      emit(const ManagerLoading());
      try {
        final gymId = await _storageRepository.getString(
          AppConstants.selectedGymIdKey,
        );
        if (gymId == null) {
          emit(const ManagerError('No gym selected'));
          return;
        }
        final managers = await _repository.getUsers('manager', gymId);
        emit(ManagerLoaded(managers));
      } catch (e) {
        GymLogger.error('Fetch managers failed', error: e);
        emit(ManagerError(e.toString()));
      }
    });

    on<CreateManager>((event, emit) async {
      emit(const ManagerLoading());
      try {
        final gymId = await _storageRepository.getString(
          AppConstants.selectedGymIdKey,
        );
        if (gymId == null) {
          emit(const ManagerError('No gym selected'));
          return;
        }
        await _repository.createUser('manager', gymId, event.data);
        emit(const ManagerSuccess('Manager created successfully'));
        add(const FetchManagers());
      } catch (e) {
        GymLogger.error('Create manager failed', error: e);
        emit(ManagerError(e.toString()));
      }
    });

    on<UpdateManager>((event, emit) async {
      emit(const ManagerLoading());
      try {
        final gymId = await _storageRepository.getString(
          AppConstants.selectedGymIdKey,
        );
        if (gymId == null) {
          emit(const ManagerError('No gym selected'));
          return;
        }
        await _repository.updateUser(
          'manager',
          gymId,
          event.userId,
          event.data,
        );
        emit(const ManagerSuccess('Manager updated successfully'));
        add(const FetchManagers());
      } catch (e) {
        GymLogger.error('Update manager failed', error: e);
        emit(ManagerError(e.toString()));
      }
    });

    on<DeleteManager>((event, emit) async {
      emit(const ManagerLoading());
      try {
        final gymId = await _storageRepository.getString(
          AppConstants.selectedGymIdKey,
        );
        if (gymId == null) {
          emit(const ManagerError('No gym selected'));
          return;
        }
        await _repository.deleteUser('manager', gymId, event.userId);
        emit(const ManagerSuccess('Manager deleted successfully'));
        add(const FetchManagers());
      } catch (e) {
        GymLogger.error('Delete manager failed', error: e);
        emit(ManagerError(e.toString()));
      }
    });
  }
}
