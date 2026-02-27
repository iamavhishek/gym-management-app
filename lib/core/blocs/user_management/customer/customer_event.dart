part of 'customer_bloc.dart';

abstract class CustomerEvent {
  const CustomerEvent();
}

class FetchCustomers extends CustomerEvent {
  const FetchCustomers();
}

class CreateCustomer extends CustomerEvent {
  final Map<String, dynamic> data;
  const CreateCustomer({required this.data});
}

class UpdateCustomer extends CustomerEvent {
  final String userId;
  final Map<String, dynamic> data;
  const UpdateCustomer({
    required this.userId,
    required this.data,
  });
}

class DeleteCustomer extends CustomerEvent {
  final String userId;
  const DeleteCustomer({required this.userId});
}
