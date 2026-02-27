part of 'manager_bloc.dart';

abstract class ManagerEvent {
  const ManagerEvent();
}

class FetchManagers extends ManagerEvent {
  const FetchManagers();
}

class CreateManager extends ManagerEvent {
  final Map<String, dynamic> data;
  const CreateManager({required this.data});
}

class UpdateManager extends ManagerEvent {
  final String userId;
  final Map<String, dynamic> data;
  const UpdateManager({
    required this.userId,
    required this.data,
  });
}

class DeleteManager extends ManagerEvent {
  final String userId;
  const DeleteManager({required this.userId});
}
