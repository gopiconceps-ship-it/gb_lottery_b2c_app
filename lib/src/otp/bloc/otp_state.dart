part of 'otp_bloc.dart';

enum OtpStatus { initial, loading, success, failure }

class OtpState extends Equatable {
  const OtpState({
    this.status = OtpStatus.initial,
    this.otpDetails,
    this.message = '',
  });

  final OtpStatus status;
  final OtpModel? otpDetails;
  final String message;

  static const initial = OtpState();

  OtpState copyWith({
    OtpStatus Function()? status,
    OtpModel? Function()? otpDetails,
    String Function()? message,
  }) {
    return OtpState(
      status: status != null ? status() : this.status,
      otpDetails: otpDetails != null ? otpDetails() : this.otpDetails,
      message: message != null ? message() : this.message,
    );
  }

  @override
  List<Object?> get props => [status, otpDetails, message];
}
