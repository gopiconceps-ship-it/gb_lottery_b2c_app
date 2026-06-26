part of 'my_account_bloc.dart';

enum MyAccountStatus { initial, loading, loaded, updated, failure }

class MyAccountState extends Equatable {
  const MyAccountState({
    this.status = MyAccountStatus.initial,
    this.account,
    this.message = '',
  });

  final MyAccountStatus status;
  final MyAccountModel? account;
  final String message;

  static const initial = MyAccountState();

  MyAccountState copyWith({
    MyAccountStatus Function()? status,
    MyAccountModel? Function()? account,
    String Function()? message,
  }) {
    return MyAccountState(
      status: status != null ? status() : this.status,
      account: account != null
          ? account()
          : this.account,
      message: message != null ? message() : this.message,
    );
  }

  @override
  List<Object?> get props => [status, account, message];
}
