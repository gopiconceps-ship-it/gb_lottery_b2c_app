part of 'onboarding_bloc.dart';

enum OnboardingStatus { initial, loading, pageChanged, completed }

class OnboardingState extends Equatable {
  final OnboardingStatus status;
  final int currentIndex;

  const OnboardingState({required this.status, required this.currentIndex});

  static const initial = OnboardingState(
    status: OnboardingStatus.initial,
    currentIndex: 0,
  );

  OnboardingState copyWith({OnboardingStatus? status, int? currentIndex}) {
    return OnboardingState(
      status: status ?? this.status,
      currentIndex: currentIndex ?? this.currentIndex,
    );
  }

  @override
  List<Object> get props => [status, currentIndex];
}
