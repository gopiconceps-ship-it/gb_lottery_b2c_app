import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'success_event.dart';
part 'success_state.dart';

class SuccessBloc extends Bloc<SuccessEvent, SuccessState> {
  SuccessBloc() : super(SuccessState.initial) {
    on<ShowSuccessMessage>(_onShowSuccessMessage);
  }

  void _onShowSuccessMessage(
    ShowSuccessMessage event,
    Emitter<SuccessState> emit,
  ) {
    emit(
      state.copyWith(
        status: () => SuccessStatus.displayed,
        message: () => event.message,
      ),
    );
  }
}
