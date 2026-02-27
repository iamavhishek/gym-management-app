part of 'customer_bloc.dart';

abstract class CustomerState {
  const CustomerState();
}

class CustomerInitial extends CustomerState {
  const CustomerInitial();
}

class CustomerLoading extends CustomerState {
  const CustomerLoading();
}

class CustomerLoaded extends CustomerState {
  final List<UserModel> customers;
  const CustomerLoaded(this.customers);
}

class CustomerError extends CustomerState {
  final String message;
  const CustomerError(this.message);
}

class CustomerSuccess extends CustomerState {
  final String message;
  const CustomerSuccess(this.message);
}
