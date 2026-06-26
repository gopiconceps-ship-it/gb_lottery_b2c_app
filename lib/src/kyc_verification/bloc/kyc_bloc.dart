import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/common/models/kyc_model.dart';
import 'package:logger/logger.dart';
import 'package:gb_lottery/src/kyc_verification/repo/kyc_repository.dart';

part 'kyc_event.dart';
part 'kyc_state.dart';

class KycBloc extends Bloc<KycEvent, KycState> {
  KycBloc({required KycRepository repository})
    : _repository = repository,
      super(KycState.initial) {
    on<LoadKycStatus>(_onLoadKycStatus);
    on<SubmitKyc>(_onSubmitKyc);
  }

  final KycRepository _repository;
  final _log = Logger();

  Future<void> _onLoadKycStatus(
    LoadKycStatus event,
    Emitter<KycState> emit,
  ) async {
    try {
      emit(state.copyWith(status: () => KycStatus.loading));
      final status = await _repository.getKycStatus();
      emit(
        state.copyWith(
          status: () => KycStatus.loaded,
          kycDetails: () => status,  
        ),
      );
    } catch (e) {
      _log.e('KycBloc::_onLoadKycStatus::Error: $e');
      emit(
        state.copyWith(
          status: () => KycStatus.failure,
          message: () => e.toString(),
        ),
      );
    }
  }

  Future<void> _onSubmitKyc(
    SubmitKyc event,
    Emitter<KycState> emit,
  ) async {
    try {
      emit(state.copyWith(status: () => KycStatus.loading));
      final result = await _repository.submitKyc(event.filePath);
      emit(
        state.copyWith(
          status: () => KycStatus.loaded,
          kycDetails: () => result,
        ),
      );
    } catch (e) {
      _log.e('KycBloc::_onSubmitKyc::Error: $e');
      emit(
        state.copyWith(
          status: () => KycStatus.failure,
          message: () => e.toString(),
        ),
      );
    }
  }
}

