part of 'terms_conditions_bloc.dart';

abstract class TermsConditionsEvent extends Equatable {
  const TermsConditionsEvent();

  @override
  List<Object?> get props => [];
}

class FetchTermsAndConditions extends TermsConditionsEvent {
  const FetchTermsAndConditions();
}
