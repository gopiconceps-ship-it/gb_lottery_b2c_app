import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/common/models/login_model.dart';
import 'package:logger/logger.dart';
import 'package:gb_lottery/src/login/repo/login_repository.dart';

part 'login_event.dart';
part 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc({required LoginRepository repository})
    : _repository = repository,
      super(LoginState.initial) {
    on<SubmitLogin>(_onSubmitLogin);
  }

  final LoginRepository _repository;
  final _log = Logger();

  Future<void> _onSubmitLogin(
  SubmitLogin event,
  Emitter<LoginState> emit,
) async {
  try {
    emit(state.copyWith(status: () => LoginStatus.loading));

    final otp = await _repository.requestOtp(
      mobile: event.phoneNumber,
    );

    emit(
      state.copyWith(
        status: () => LoginStatus.success,
        message: () => "OTP sent successfully",
        otp: () => otp, 
        mobile: () => event.phoneNumber, 
      ),
    );
  } catch (e) {
    _log.e('LoginBloc::_onSubmitLogin::Error: $e');

    emit(
      state.copyWith(
        status: () => LoginStatus.failure,
        message: () => e.toString(),
      ),
    );
  }
}
}

