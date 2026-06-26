import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/common/models/transactions_model.dart';
import 'package:gb_lottery/src/passbook/repo/transaction_repository.dart';
import 'package:logger/logger.dart';

part 'transaction_event.dart';
part 'transaction_state.dart';

class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  TransactionBloc({required TransactionRepository repository})
      : _repository = repository,
        super(TransactionState.initial()) {
    on<FetchTransactions>(_onFetchTransactions);
  }

  final TransactionRepository _repository;
  final _log = Logger();

  Future<void> _onFetchTransactions(
    FetchTransactions event,
    Emitter<TransactionState> emit,
  ) async {
    try {
      emit(state.copyWith(status: () => TransactionStatus.loading));

      final transactions = await _repository.fetchTransactions();
      emit(
        state.copyWith(
          status: () => TransactionStatus.success,
          transactions: () => transactions,
        ),
      );
    } catch (e) {
      _log.e('TransactionBloc::_onFetchTransactions::Error: $e');

      emit(
        state.copyWith(
          status: () => TransactionStatus.failure,
          message: () => e.toString(),
        ),
      );
    }
  }
}