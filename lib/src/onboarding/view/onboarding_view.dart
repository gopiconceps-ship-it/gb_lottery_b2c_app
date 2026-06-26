import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/login/view/login_screen.dart';
import 'package:gb_lottery/src/onboarding/bloc/onboarding_bloc.dart';
import 'package:gb_lottery/src/onboarding/view/widgets/onboarding_bottom_controls.dart';
import 'package:gb_lottery/src/onboarding/view/widgets/onboarding_page_content.dart';

class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key});

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView>
    with TickerProviderStateMixin {
  late final OnboardingBloc _bloc;
  late AnimationController _animationController;
  late Animation<double> _smoothAnimation; // Defined here for class-wide use

  static const int _pageCount = 3;

  @override
  void initState() {
    super.initState();

    _bloc = OnboardingBloc();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15), // Slightly slower for better feel
    )..repeat();

    // Linear curve is CRITICAL to stop the shaking/jumping at the loop point
    _smoothAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.linear,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    for (var path in kOnboardingCollageAssets) {
      precacheImage(AssetImage(path), context);
    }
    precacheImage(AssetImage(kOnboardingHeroHorseRacing), context);
    precacheImage(AssetImage(kOnboardingHeroAthlete), context);
  }

  @override
  void dispose() {
    _animationController.dispose();
    _bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: BlocListener<OnboardingBloc, OnboardingState>(
        listener: (context, state) {
          if (state.status == OnboardingStatus.completed) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const LoginScreen()),
            );
          }
        },
        child: Scaffold(
          backgroundColor: const Color(0xFF1C1B20),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: PageView(
                    controller: _bloc.pageController,
                    onPageChanged: (index) =>
                        _bloc.add(PageChangedEvent(index)),
                    children: [
                      _KeepAliveWrapper(
                        child: OnboardingPageContent(
                          pageIndex: 0,
                          animation: _smoothAnimation,
                        ),
                      ),
                      _KeepAliveWrapper(
                        child: OnboardingPageContent(
                          pageIndex: 1,
                          animation: _smoothAnimation,
                        ),
                      ),
                      _KeepAliveWrapper(
                        child: OnboardingPageContent(
                          pageIndex: 2,
                          animation: _smoothAnimation,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
                  child: const OnboardingBottomControls(pageCount: _pageCount),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _KeepAliveWrapper extends StatefulWidget {
  final Widget child;
  const _KeepAliveWrapper({required this.child});

  @override
  State<_KeepAliveWrapper> createState() => _KeepAliveWrapperState();
}

class _KeepAliveWrapperState extends State<_KeepAliveWrapper>
    with AutomaticKeepAliveClientMixin {
  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }

  @override
  bool get wantKeepAlive => true;
}
