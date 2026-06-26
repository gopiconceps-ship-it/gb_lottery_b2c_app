part of 'terms_conditions_bloc.dart';

enum TermsConditionsStatus { initial, loading, loaded, failure }

class TermsConditionsState extends Equatable {
  const TermsConditionsState({
    this.status = TermsConditionsStatus.initial,
    this.termsConditions,
    this.message = '',
  });

  final TermsConditionsStatus status;
  final TermsConditionsModel? termsConditions;
  final String message;

  static const initial = TermsConditionsState();

  TermsConditionsState copyWith({
    TermsConditionsStatus Function()? status,
    TermsConditionsModel? Function()? termsConditions,
    String Function()? message,
  }) {
    return TermsConditionsState(
      status: status != null ? status() : this.status,
      termsConditions: termsConditions != null
          ? termsConditions()
          : this.termsConditions,
      message: message != null ? message() : this.message,
    );
  }

  @override
  List<Object?> get props => [status, termsConditions, message];
}
