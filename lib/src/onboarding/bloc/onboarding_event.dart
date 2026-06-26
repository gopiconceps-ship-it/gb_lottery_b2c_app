part of 'onboarding_bloc.dart';

sealed class OnboardingEvent extends Equatable {
  const OnboardingEvent();

  @override
  List<Object> get props => [];
}

class PageChangedEvent extends OnboardingEvent {
  final int index;
  const PageChangedEvent(this.index);

  @override
  List<Object> get props => [index];
}

class NextPageEvent extends OnboardingEvent {
  const NextPageEvent();
}
