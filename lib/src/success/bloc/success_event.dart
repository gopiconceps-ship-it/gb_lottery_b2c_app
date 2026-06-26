part of 'success_bloc.dart';

abstract class SuccessEvent extends Equatable {
  const SuccessEvent();

  @override
  List<Object?> get props => [];
}

class ShowSuccessMessage extends SuccessEvent {
  const ShowSuccessMessage(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
