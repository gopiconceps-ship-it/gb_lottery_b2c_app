part of 'my_account_bloc.dart';

abstract class MyAccountEvent extends Equatable {
  const MyAccountEvent();

  @override
  List<Object?> get props => [];
}

class FetchAccountDetails extends MyAccountEvent {
  const FetchAccountDetails();
}

class UpdateUsername extends MyAccountEvent {
  final String name;

  const UpdateUsername(this.name);

  @override
  List<Object?> get props => [name];
}
