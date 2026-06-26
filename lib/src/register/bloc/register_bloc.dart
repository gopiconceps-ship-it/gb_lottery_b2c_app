import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/common/models/register_model.dart';
import 'package:logger/logger.dart';
import 'package:gb_lottery/src/register/repo/register_repository.dart';

part 'register_event.dart';
part 'register_state.dart';

class RegisterBloc extends Bloc<RegisterEvent, RegisterState> {
  RegisterBloc({required RegisterRepository repository})
    : _repository = repository,
      super(RegisterState.initial) {
    on<SubmitRegister>(_onSubmitRegister);
  }

  final RegisterRepository _repository;
  final _log = Logger();

 Future<void> _onSubmitRegister(
  RegisterEvent event,
  Emitter<RegisterState> emit,
) async {
  try {
    print("🚀 Register API Calling...");

    emit(state.copyWith(status: () => RegisterStatus.loading));

    // ✅ Cast event to access name
    final submitEvent = event as SubmitRegister;

    final result = await _repository.register(submitEvent.name);

    print("✅ REGISTER SUCCESS");
    print("TOKEN: ${result.token}");
    print("USER ID: ${result.userId}");

    emit(
      state.copyWith(
        status: () => RegisterStatus.success,
        registerDetails: () => result,
      ),
    );
  } catch (e) {
    print("❌ REGISTER ERROR: $e");

    emit(
      state.copyWith(
        status: () => RegisterStatus.failure,
        message: () => e.toString(),
      ),
    );
  }
}
}

