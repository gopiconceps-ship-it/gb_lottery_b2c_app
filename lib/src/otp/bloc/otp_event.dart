part of 'otp_bloc.dart';

abstract class OtpEvent extends Equatable {
  const OtpEvent();

  @override
  List<Object?> get props => [];
}

class VerifyOtp extends OtpEvent {
  const VerifyOtp({
    required this.otp,
    required this.mobile,
    this.referralCode, 
  });

  final String otp;
  final String mobile;
  final String? referralCode; 

  @override
  List<Object?> get props => [otp, mobile, referralCode];
}
