part of 'supportchat_bloc.dart';

enum SupportchatStatus { initial, loading, loaded, failure }

class SupportchatState extends Equatable {
  const SupportchatState({
    this.status = SupportchatStatus.initial,
    this.messages = const [],
    this.message = '',
  });

  final SupportchatStatus status;
  final List<SupportchatModel> messages;
  final String message;

  static const initial = SupportchatState();

  SupportchatState copyWith({
    SupportchatStatus Function()? status,
    List<SupportchatModel> Function()? messages,
    String Function()? message,
  }) {
    return SupportchatState(
      status: status != null ? status() : this.status,
      messages: messages != null ? messages() : this.messages,
      message: message != null ? message() : this.message,
    );
  }

  @override
  List<Object?> get props => [status, messages, message];
}
