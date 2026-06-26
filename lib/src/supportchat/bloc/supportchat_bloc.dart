import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/common/models/supportchat_model.dart';
import 'package:logger/logger.dart';
import 'package:gb_lottery/src/supportchat/repo/supportchat_repository.dart';

part 'supportchat_event.dart';
part 'supportchat_state.dart';

class SupportchatBloc extends Bloc<SupportchatEvent, SupportchatState> {
  SupportchatBloc({required SupportchatRepository repository})
    : _repository = repository,
      super(SupportchatState.initial) {
    on<LoadChatHistory>(_onLoadChatHistory);
    on<SendMessage>(_onSendMessage);
  }

  final SupportchatRepository _repository;
  final _log = Logger();

  Future<void> _onLoadChatHistory(
    LoadChatHistory event,
    Emitter<SupportchatState> emit,
  ) async {
    try {
      emit(state.copyWith(status: () => SupportchatStatus.loading));
      final messages = await _repository.getChatHistory();
      emit(
        state.copyWith(
          status: () => SupportchatStatus.loaded,
          messages: () => messages,
        ),
      );
    } catch (e) {
      _log.e('SupportchatBloc::_onLoadChatHistory::Error: $e');
      emit(
        state.copyWith(
          status: () => SupportchatStatus.failure,
          message: () => e.toString(),
        ),
      );
    }
  }

  Future<void> _onSendMessage(
    SendMessage event,
    Emitter<SupportchatState> emit,
  ) async {
    try {
      final success = await _repository.sendMessage(event.message);
      if (success) {
        final newMessage = SupportchatModel(
          id: DateTime.now().toString(),
          text: event.message,
          isMe: true,
          time: "Just Now",
        );
        final updatedMessages = List<SupportchatModel>.from(state.messages)..add(newMessage);
        emit(
          state.copyWith(
            status: () => SupportchatStatus.loaded,
            messages: () => updatedMessages,
          ),
        );
      }
    } catch (e) {
      _log.e('SupportchatBloc::_onSendMessage::Error: $e');
      emit(
        state.copyWith(
          status: () => SupportchatStatus.failure,
          message: () => e.toString(),
        ),
      );
    }
  }
}

