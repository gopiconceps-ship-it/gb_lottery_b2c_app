part of 'login_bloc.dart';

enum LoginStatus { initial, loading, success, failure }
class LoginState extends Equatable {
  const LoginState({
    this.status = LoginStatus.initial,
    this.loginDetails,
    this.message = '',
    this.otp,
    this.mobile,
  });

  final LoginStatus status;
  final LoginModel? loginDetails;
  final String message;

  final String? otp;     // ✅ ADD
  final String? mobile;  // ✅ ADD

  static const initial = LoginState();

  LoginState copyWith({
    LoginStatus Function()? status,
    LoginModel? Function()? loginDetails,
    String Function()? message,
    String? Function()? otp,        // ✅ ADD
    String? Function()? mobile,     // ✅ ADD
  }) {
    return LoginState(
      status: status != null ? status() : this.status,
      loginDetails: loginDetails != null ? loginDetails() : this.loginDetails,
      message: message != null ? message() : this.message,
      otp: otp != null ? otp() : this.otp,           // ✅ ADD
      mobile: mobile != null ? mobile() : this.mobile, // ✅ ADD
    );
  }

  @override
  List<Object?> get props => [status, loginDetails, message, otp, mobile];
}