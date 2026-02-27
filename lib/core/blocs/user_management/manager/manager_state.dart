part of 'manager_bloc.dart';

abstract class ManagerState {
  const ManagerState();
}

class ManagerInitial extends ManagerState {
  const ManagerInitial();
}

class ManagerLoading extends ManagerState {
  const ManagerLoading();
}

class ManagerLoaded extends ManagerState {
  final List<UserModel> managers;
  const ManagerLoaded(this.managers);
}

class ManagerError extends ManagerState {
  final String message;
  const ManagerError(this.message);
}

class ManagerSuccess extends ManagerState {
  final String message;
  const ManagerSuccess(this.message);
}
