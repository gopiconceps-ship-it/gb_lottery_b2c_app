import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/common/models/terms_conditions_model.dart';
import 'package:logger/logger.dart';
import 'package:gb_lottery/src/terms_conditions/repo/terms_conditions_repository.dart';

part 'terms_conditions_event.dart';
part 'terms_conditions_state.dart';

class TermsConditionsBloc
    extends Bloc<TermsConditionsEvent, TermsConditionsState> {
  TermsConditionsBloc({required TermsConditionsRepository repository})
    : _repository = repository,
      super(TermsConditionsState.initial) {
    on<FetchTermsAndConditions>(_onFetchTermsAndConditions);
  }

  final TermsConditionsRepository _repository;
  final _log = Logger();

  Future<void> _onFetchTermsAndConditions(
    FetchTermsAndConditions event,
    Emitter<TermsConditionsState> emit,
  ) async {
    try {
      emit(state.copyWith(status: () => TermsConditionsStatus.loading));
      final terms = await _repository.getTermsAndConditions();
      emit(
        state.copyWith(
          status: () => TermsConditionsStatus.loaded,
          termsConditions: () => terms,
        ),
      );
    } catch (e) {
      _log.e('TermsConditionsBloc::_onFetchTermsAndConditions::Error: $e');
      emit(
        state.copyWith(
          status: () => TermsConditionsStatus.failure,
          message: () => e.toString(),
        ),
      );
    }
  }
}
