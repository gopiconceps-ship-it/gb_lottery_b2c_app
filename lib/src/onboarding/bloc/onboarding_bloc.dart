import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'onboarding_event.dart';
part 'onboarding_state.dart';

class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  OnboardingBloc() : super(OnboardingState.initial) {
    on<PageChangedEvent>(_onPageChanged);
    on<NextPageEvent>(_onNextPage);
  }

  final PageController pageController = PageController();

  void _onPageChanged(PageChangedEvent event, Emitter<OnboardingState> emit) {
    emit(
      state.copyWith(
        status: OnboardingStatus.pageChanged,
        currentIndex: event.index,
      ),
    );
  }

  void _onNextPage(NextPageEvent event, Emitter<OnboardingState> emit) {
    final currentIndex = state.currentIndex;

    if (currentIndex < 2) {
      emit(state.copyWith(status: OnboardingStatus.loading));
      pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.ease,
      );
    } else {
      emit(state.copyWith(status: OnboardingStatus.completed));
    }
  }
}
