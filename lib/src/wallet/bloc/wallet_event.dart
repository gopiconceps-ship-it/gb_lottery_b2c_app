part of 'wallet_bloc.dart';

abstract class WalletEvent extends Equatable {
  const WalletEvent();

  @override
  List<Object?> get props => [];
}

class FetchWalletDetails extends WalletEvent {
  const FetchWalletDetails();
}

class FetchWallet extends WalletEvent {
  final int page;
  final int limit;

  const FetchWallet({this.page = 1, this.limit = 10});

  @override
  List<Object?> get props => [page, limit];
}

class WalletBalanceUpdated extends WalletEvent {
  final double balance;
  const WalletBalanceUpdated(this.balance);

  @override
  List<Object?> get props => [balance];
}
