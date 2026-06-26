part of 'register_bloc.dart';

abstract class RegisterEvent extends Equatable {
  const RegisterEvent();

  @override
  List<Object?> get props => [];
}

class SubmitRegister extends RegisterEvent {
  final String name;

  const SubmitRegister({required this.name});

  @override
  List<Object?> get props => [name];
}