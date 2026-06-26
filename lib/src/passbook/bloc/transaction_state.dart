part of 'transaction_bloc.dart';

enum TransactionStatus { initial, loading, success, failure }

class TransactionState extends Equatable {
  final TransactionStatus status;
  final List<TransactionModel> transactions;
  final String message;

  const TransactionState({
    required this.status,
    required this.transactions,
    required this.message,
  });

  factory TransactionState.initial() {
    return const TransactionState(
      status: TransactionStatus.initial,
      transactions: [],
      message: '',
    );
  }

  TransactionState copyWith({
    TransactionStatus Function()? status,
    List<TransactionModel> Function()? transactions,
    String Function()? message,
  }) {
    return TransactionState(
      status: status != null ? status() : this.status,
      transactions: transactions != null ? transactions() : this.transactions,
      message: message != null ? message() : this.message,
    );
  }

  @override
  List<Object?> get props => [status, transactions, message];
}