part of 'privacy_bloc.dart';

enum PrivacyStatus { initial, loading, loaded, failure }

class PrivacyState extends Equatable {
  const PrivacyState({
    this.status = PrivacyStatus.initial,
    this.privacy,
    this.message = '',
  });

  final PrivacyStatus status;
  final PrivacyModel? privacy;
  final String message;

  static const initial = PrivacyState();

  PrivacyState copyWith({
    PrivacyStatus Function()? status,
    PrivacyModel? Function()? privacy,
    String Function()? message,
  }) {
    return PrivacyState(
      status: status != null ? status() : this.status,
      privacy: privacy != null
          ? privacy()
          : this.privacy,
      message: message != null ? message() : this.message,
    );
  }

  @override
  List<Object?> get props => [status, privacy, message];
}
