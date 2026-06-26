import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/common/models/otp_model.dart';
import 'package:logger/logger.dart';
import 'package:gb_lottery/src/otp/repo/otp_repository.dart';

import 'package:gb_lottery/src/common/common.dart';

part 'otp_event.dart';
part 'otp_state.dart';

class OtpBloc extends Bloc<OtpEvent, OtpState> {
  OtpBloc({
    required OtpRepository repository,
    required PreferencesRepository preferencesRepository,
  })  : _repository = repository,
        _preferencesRepository = preferencesRepository,
        super(OtpState.initial) {
    on<VerifyOtp>(_onVerifyOtp);
  }

  final OtpRepository _repository;
  final PreferencesRepository _preferencesRepository;
  final _log = Logger();

  Future<void> _onVerifyOtp(
  VerifyOtp event,
  Emitter<OtpState> emit,
) async {
  try {
    emit(state.copyWith(status: () => OtpStatus.loading));

    final result = await _repository.verifyOtp(
      mobile: event.mobile,
      otp: event.otp,
      referralCode: event.referralCode,
    );

    // 🔥 IMPORTANT CHECK
    if (result == null || result.token.isEmpty) {
      throw Exception("Invalid OTP");
    }

    // Store token and userId locally
    await _preferencesRepository.setPreference(
      Constants.store.AUTH_TOKEN,
      result.token,
    );
    await _preferencesRepository.setPreference(
      Constants.store.USER_ID,
      result.userId,
    );

    emit(
      state.copyWith(
        status: () => OtpStatus.success,
        otpDetails: () => result,
      ),
    );
  } catch (e) {
    _log.e('OtpBloc::_onVerifyOtp::Error: $e');

    emit(
      state.copyWith(
        status: () => OtpStatus.failure,
        message: () =>
            e.toString().replaceAll("Exception: ", ""), // cleaner message
      ),
    );
  }
}
}
