part of 'success_bloc.dart';

enum SuccessStatus { initial, displayed }

class SuccessState extends Equatable {
  const SuccessState({this.status = SuccessStatus.initial, this.message = ''});

  final SuccessStatus status;
  final String message;

  static const initial = SuccessState();

  SuccessState copyWith({
    SuccessStatus Function()? status,
    String Function()? message,
  }) {
    return SuccessState(
      status: status != null ? status() : this.status,
      message: message != null ? message() : this.message,
    );
  }

  @override
  List<Object?> get props => [status, message];
}
