import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/common/models/privacy_model.dart';
import 'package:logger/logger.dart';
import 'package:gb_lottery/src/privacy/repo/privacy_repository.dart';

part 'privacy_event.dart';
part 'privacy_state.dart';

class PrivacyBloc extends Bloc<PrivacyEvent, PrivacyState> {
  PrivacyBloc({required PrivacyRepository repository})
    : _repository = repository,
      super(PrivacyState.initial) {
    on<FetchPrivacyPolicy>(_onFetchPrivacyPolicy);
  }

  final PrivacyRepository _repository;
  final _log = Logger();

  Future<void> _onFetchPrivacyPolicy(
    FetchPrivacyPolicy event,
    Emitter<PrivacyState> emit,
  ) async {
    try {
      emit(state.copyWith(status: () => PrivacyStatus.loading));
      final policy = await _repository.getPrivacyPolicy();
      emit(
        state.copyWith(
          status: () => PrivacyStatus.loaded,
          privacy: () => policy,
        ),
      );
    } catch (e) {
      _log.e('PrivacyBloc::_onFetchPrivacyPolicy::Error: $e');
      emit(
        state.copyWith(
          status: () => PrivacyStatus.failure,
          message: () => e.toString(),
        ),
      );
    }
  }
}
