import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/common/common.dart';
import 'package:gb_lottery/src/common/models/my_account_model.dart';
import 'package:logger/logger.dart';
import 'package:gb_lottery/src/myAccount/repo/my_account_repository.dart';
part 'my_account_event.dart';
part 'my_account_state.dart';

class MyAccountBloc extends Bloc<MyAccountEvent, MyAccountState> {  
 MyAccountBloc({
    required MyAccountRepository repository,
    required PreferencesRepository prefs,
  })  : _repository = repository,
        _prefs = prefs,
        super(MyAccountState.initial) {
    on<FetchAccountDetails>(_onFetchAccountDetails);
    on<UpdateUsername>(_onUpdateUsername);
  }

  final MyAccountRepository _repository;
  final PreferencesRepository _prefs;
   final _log = Logger(); 

    Future<void> _onFetchAccountDetails(
    FetchAccountDetails event,
    Emitter<MyAccountState> emit,
  ) async {
    try {
      emit(state.copyWith(status: () => MyAccountStatus.loading));

      final details = await _repository.getAccountDetails();

      /// ✅ NULL CHECK
      if (details == null) {
        throw Exception("Account details is null");
      }

      /// ✅ SAVE TO PREFS
      await _prefs.setPreference(Constants.store.USER_ID, details.id);
      await _prefs.setPreference(Constants.store.USER_NAME, details.name);
      await _prefs.setPreference(Constants.store.MOBILE, details.phoneNumber);

      emit(
        state.copyWith(
          status: () => MyAccountStatus.loaded,
          account: () => details,
        ),
      );
    } catch (e) {
      _log.e('FetchAccount Error: $e');
      emit(
        state.copyWith(
          status: () => MyAccountStatus.failure,
          message: () => e.toString(),
        ),
      );
    }
  }


  Future<void> _onUpdateUsername(
  UpdateUsername event,
  Emitter<MyAccountState> emit,
) async {
  try {
    emit(state.copyWith(status: () => MyAccountStatus.loading));

    final updatedName = await _repository.updateUsername(event.name);

    emit(
      state.copyWith(
        status: () => MyAccountStatus.updated,
        account: () => updatedName,
      ),
    );
  } catch (e) {
    _log.e('UpdateUsername Error: $e');

    emit(
      state.copyWith(
        status: () => MyAccountStatus.failure,
        message: () => e.toString(),
      ),
    );
  }
}
}
