import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/onboarding/bloc/onboarding_bloc.dart';

class OnboardingBottomControls extends StatelessWidget {
  const OnboardingBottomControls({super.key, required this.pageCount});

  final int pageCount;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BlocBuilder<OnboardingBloc, OnboardingState>(
          builder: (context, state) {
            return OnboardingPageIndicator(
              currentPage: state.currentIndex,
              pageCount: pageCount,
            );
          },
        ),
        const SizedBox(height: 41),
        _NextButton(pageCount: pageCount),
      ],
    );
  }
}

class OnboardingPageIndicator extends StatelessWidget {
  const OnboardingPageIndicator({
    super.key,
    required this.currentPage,
    required this.pageCount,
  });

  final int currentPage;
  final int pageCount;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: List.generate(pageCount, (index) {
        final isSelected = currentPage == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.only(right: 2),
          height: 6,
          width: isSelected ? 24 : 6,
          decoration: ShapeDecoration(
            color: Colors.white.withValues(alpha: isSelected ? 1.0 : 0.40),
            shape: isSelected
                ? RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  )
                : const OvalBorder(),
          ),
        );
      }),
    );
  }
}

class _NextButton extends StatelessWidget {
  const _NextButton({required this.pageCount});

  final int pageCount;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OnboardingBloc, OnboardingState>(
      builder: (context, state) {
        final isLastPage = state.currentIndex >= pageCount - 1;

        return GestureDetector(
          onTap: () {
            context.read<OnboardingBloc>().add(const NextPageEvent());
          },
          child: Container(
            width: double.infinity,
            height: 50,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              gradient: const LinearGradient(
                begin: Alignment.centerRight,
                end: Alignment.centerLeft,
                colors: [Color(0xFFDFC45C), Color(0xFFA89A5F)],
              ),
            ),
            child: Text(
              isLastPage ? 'Get Started' : 'Next',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16.77,
                fontWeight: FontWeight.w600,
                height: 1.43,
              ),
            ),
          ),
        );
      },
    );
  }
}

