import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/common/models/responsible_gamings_model.dart';
import 'package:logger/logger.dart';
import 'package:gb_lottery/src/responsible_gamings/repo/responsible_gamings_repository.dart';

part 'responsible_gamings_event.dart';
part 'responsible_gamings_state.dart';

class ResponsibleGamingsBloc
    extends Bloc<ResponsibleGamingsEvent, ResponsibleGamingsState> {
  ResponsibleGamingsBloc({required ResponsibleGamingsRepository repository})
    : _repository = repository,
      super(ResponsibleGamingsState.initial) {
    on<LoadResponsibleGamings>(_onLoadResponsibleGamings);
  }

  final ResponsibleGamingsRepository _repository;
  final _log = Logger();

  Future<void> _onLoadResponsibleGamings(
    LoadResponsibleGamings event,
    Emitter<ResponsibleGamingsState> emit,
  ) async {
    try {
      emit(state.copyWith(status: () => ResponsibleGamingsStatus.loading));
      final info = await _repository.getGamingsInfo();
      emit(
        state.copyWith(
          status: () => ResponsibleGamingsStatus.loaded,
          gamingsInfo: () => info,
        ),
      );
    } catch (e) {
      _log.e('ResponsibleGamingsBloc::_onLoadResponsibleGamings::Error: $e');
      emit(
        state.copyWith(
          status: () => ResponsibleGamingsStatus.failure,
          message: () => e.toString(),
        ),
      );
    }
  }
}
