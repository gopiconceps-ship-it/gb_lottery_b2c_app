part of 'wallet_bloc.dart';

enum WalletStatus { initial, loading, loaded, failure, success }

class WalletState extends Equatable {
  const WalletState({
    this.status = WalletStatus.initial,
    this.wallet,
    this.message = '',
  });

  final WalletStatus status;
  final WalletModel? wallet;
  final String message;

  static const initial = WalletState();

  WalletState copyWith({
    WalletStatus Function()? status,
    WalletModel? Function()? wallet,
    String Function()? message,
  }) {
    return WalletState(
      status: status != null ? status() : this.status,
      wallet: wallet != null ? wallet() : this.wallet,
      message: message != null ? message() : this.message,
    );
  }

  @override
  List<Object?> get props => [status, wallet, message];
}
