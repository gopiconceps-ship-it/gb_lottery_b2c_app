part of 'register_bloc.dart';

enum RegisterStatus { initial, loading, success, failure }

class RegisterState extends Equatable {
  const RegisterState({
    this.status = RegisterStatus.initial,
    this.registerDetails,
    this.message = '',
  });

  final RegisterStatus status;
  final RegisterModel? registerDetails;
  final String message;

  static const initial = RegisterState();

  RegisterState copyWith({
    RegisterStatus Function()? status,
    RegisterModel? Function()? registerDetails,
    String Function()? message,
  }) {
    return RegisterState(
      status: status != null ? status() : this.status,
      registerDetails: registerDetails != null
          ? registerDetails()
          : this.registerDetails,
      message: message != null ? message() : this.message,
    );
  }

  @override
  List<Object?> get props => [status, registerDetails, message];
}
