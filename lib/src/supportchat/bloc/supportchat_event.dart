part of 'supportchat_bloc.dart';

abstract class SupportchatEvent extends Equatable {
  const SupportchatEvent();

  @override
  List<Object?> get props => [];
}

class LoadChatHistory extends SupportchatEvent {
  const LoadChatHistory();
}

class SendMessage extends SupportchatEvent {
  const SendMessage({required this.message});
  final String message;

  @override
  List<Object?> get props => [message];
}
