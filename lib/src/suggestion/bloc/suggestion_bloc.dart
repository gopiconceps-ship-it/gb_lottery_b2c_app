import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/common/models/suggestion_model.dart';
import 'package:logger/logger.dart';
import 'package:gb_lottery/src/suggestion/repo/suggestion_repository.dart';

part 'suggestion_event.dart';
part 'suggestion_state.dart';

class SuggestionBloc extends Bloc<SuggestionEvent, SuggestionState> {
  SuggestionBloc({required SuggestionRepository repository})
    : _repository = repository,
      super(SuggestionState.initial) {
    on<SubmitSuggestion>(_onSubmitSuggestion);
  }

  final SuggestionRepository _repository;
  final _log = Logger();

  Future<void> _onSubmitSuggestion(
    SubmitSuggestion event,
    Emitter<SuggestionState> emit,
  ) async {
    try {
      emit(state.copyWith(status: () => SuggestionStatus.loading));
      final success = await _repository.submitSuggestion(event.suggestionText);
      emit(
        state.copyWith(
          status: () => SuggestionStatus.success,
          suggestionResult: () => success,
        ),
      );
    } catch (e) {
      _log.e('SuggestionBloc::_onSubmitSuggestion::Error: $e');
      emit(
        state.copyWith(
          status: () => SuggestionStatus.failure,
          message: () => e.toString(),
        ),
      );
    }
  }
}
