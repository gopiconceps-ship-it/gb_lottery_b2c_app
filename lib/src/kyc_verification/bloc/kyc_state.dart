part of 'kyc_bloc.dart';

enum KycStatus { initial, loading, loaded, failure }

class KycState extends Equatable {
  const KycState({
    this.status = KycStatus.initial,
    this.kycDetails,
    this.message = '',
  });

  final KycStatus status;
  final KycModel? kycDetails;
  final String message;

  static const initial = KycState();

  KycState copyWith({
    KycStatus Function()? status,
    KycModel? Function()? kycDetails,
    String Function()? message,
  }) {
    return KycState(
      status: status != null ? status() : this.status,
      kycDetails: kycDetails != null ? kycDetails() : this.kycDetails,
      message: message != null ? message() : this.message,
    );
  }

  @override
  List<Object?> get props => [status, kycDetails, message];
}
