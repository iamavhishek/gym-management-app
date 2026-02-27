import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gym_management_app/core/config/constants.dart';
import 'package:gym_management_app/core/models/user_model.dart';
import 'package:gym_management_app/core/repositories/storage_repository.dart';
import 'package:gym_management_app/core/repositories/user_management_repository.dart';
import 'package:gym_management_app/core/utils/logger.dart';

part 'customer_event.dart';
part 'customer_state.dart';

class CustomerBloc extends Bloc<CustomerEvent, CustomerState> {
  final UserManagementRepository _repository;
  final StorageRepository _storageRepository;

  CustomerBloc(this._repository, this._storageRepository)
    : super(const CustomerInitial()) {
    on<FetchCustomers>((event, emit) async {
      emit(const CustomerLoading());
      try {
        final gymId = await _storageRepository.getString(
          AppConstants.selectedGymIdKey,
        );
        if (gymId == null) {
          emit(const CustomerError('No gym selected'));
          return;
        }
        final customers = await _repository.getUsers('customer', gymId);
        emit(CustomerLoaded(customers));
      } catch (e) {
        GymLogger.error('Fetch customers failed', error: e);
        emit(CustomerError(e.toString()));
      }
    });

    on<CreateCustomer>((event, emit) async {
      emit(const CustomerLoading());
      try {
        final gymId = await _storageRepository.getString(
          AppConstants.selectedGymIdKey,
        );
        if (gymId == null) {
          emit(const CustomerError('No gym selected'));
          return;
        }
        await _repository.createUser('customer', gymId, event.data);
        emit(const CustomerSuccess('Customer created successfully'));
        add(const FetchCustomers());
      } catch (e) {
        GymLogger.error('Create customer failed', error: e);
        emit(CustomerError(e.toString()));
      }
    });

    on<UpdateCustomer>((event, emit) async {
      emit(const CustomerLoading());
      try {
        final gymId = await _storageRepository.getString(
          AppConstants.selectedGymIdKey,
        );
        if (gymId == null) {
          emit(const CustomerError('No gym selected'));
          return;
        }
        await _repository.updateUser(
          'customer',
          gymId,
          event.userId,
          event.data,
        );
        emit(const CustomerSuccess('Customer updated successfully'));
        add(const FetchCustomers());
      } catch (e) {
        GymLogger.error('Update customer failed', error: e);
        emit(CustomerError(e.toString()));
      }
    });

    on<DeleteCustomer>((event, emit) async {
      emit(const CustomerLoading());
      try {
        final gymId = await _storageRepository.getString(
          AppConstants.selectedGymIdKey,
        );
        if (gymId == null) {
          emit(const CustomerError('No gym selected'));
          return;
        }
        await _repository.deleteUser('customer', gymId, event.userId);
        emit(const CustomerSuccess('Customer deleted successfully'));
        add(const FetchCustomers());
      } catch (e) {
        GymLogger.error('Delete customer failed', error: e);
        emit(CustomerError(e.toString()));
      }
    });
  }
}
