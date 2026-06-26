part of 'kyc_bloc.dart';

abstract class KycEvent extends Equatable {
  const KycEvent();

  @override
  List<Object?> get props => [];
}

class LoadKycStatus extends KycEvent {
  const LoadKycStatus();
}

class SubmitKyc extends KycEvent {
  final String filePath;
  const SubmitKyc(this.filePath);

  @override
  List<Object?> get props => [filePath];
}

