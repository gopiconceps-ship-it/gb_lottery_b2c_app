import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const List<String> kOnboardingCollageAssets = [
  'assets/images/onboarding/onboarding_1.webp',
  'assets/images/onboarding/onboarding_2.webp',
  'assets/images/onboarding/onboarding_3.webp',
  'assets/images/onboarding/onboarding_4.webp',
  'assets/images/onboarding/onboarding_5.webp',
  'assets/images/onboarding/onboarding_6.webp',
  'assets/images/onboarding/onboarding_7.webp',
  'assets/images/onboarding/onboarding_8.webp',
  'assets/images/onboarding/onboarding_9.webp',
];

const String kOnboardingHeroHorseRacing =
    'assets/images/onboarding/onboarding_10.webp';
const String kOnboardingHeroAthlete =
    'assets/images/onboarding/onboarding_11.webp';

const String _title = 'Play Smart.\nWin Real Money.';
const String _description =
    'Pick your favorite game, enter the contest, and place your bet with confidence. Simple, fast, and secure.';

class OnboardingPageContent extends StatelessWidget {
  const OnboardingPageContent({
    super.key,
    required this.pageIndex,
    required this.animation,
  });

  final int pageIndex;
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 600),
            child: pageIndex == 0
                ? _buildCollage(animation)
                : _HeroZoomEffect(
                    // Applied Zoom Animation here
                    key: ValueKey(pageIndex),
                    child: _buildHeroImage(
                      path: pageIndex == 1
                          ? kOnboardingHeroHorseRacing
                          : kOnboardingHeroAthlete,
                    ),
                  ),
          ),
        ),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 30, 20, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _title,
                style: GoogleFonts.inter(
                  fontSize: 32,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  height: 1.25,
                ),
              ),
              SizedBox(height: 20),
              SizedBox(
                width: 318,
                child: Text(
                  _description,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    height: 1.67,
                    color: Colors.white.withValues(alpha: 0.80),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeroImage({required String path}) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          path,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          gaplessPlayback: true,
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            height: 150,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Color(0xFF1C1B20)],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCollage(Animation<double> animation) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final rowHeight = constraints.maxHeight / 3.2;
        const imageWidth = 160.0;
        return Column(
          children: [
            _marqueeRow(
              [0, 1, 2, 0, 1, 2],
              animation,
              imageWidth,
              rowHeight,
              true,
            ),
            SizedBox(height: 10),
            _marqueeRow(
              [3, 4, 5, 3, 4, 5],
              animation,
              imageWidth,
              rowHeight,
              false,
            ),
            SizedBox(height: 10),
            _marqueeRow(
              [6, 7, 8, 6, 7, 8],
              animation,
              imageWidth,
              rowHeight,
              true,
            ),
          ],
        );
      },
    );
  }

  Widget _marqueeRow(
    List<int> indices,
    Animation<double> animation,
    double imgWidth,
    double rowHeight,
    bool forward,
  ) {
    const padding = 6.0;
    final double singleItemWidth = imgWidth + padding * 2;
    final double totalSetWidth = singleItemWidth * 3;

    return Expanded(
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, child) {
          final double offset = animation.value * totalSetWidth;

          return Transform.translate(
            offset: Offset(forward ? -offset : offset - totalSetWidth, 0),
            child: OverflowBox(
              maxWidth: double.infinity,
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: indices.map((i) {
                  return Container(
                    width: imgWidth,
                    height: rowHeight,
                    margin: const EdgeInsets.symmetric(horizontal: padding),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.asset(
                        kOnboardingCollageAssets[i],
                        fit: BoxFit.cover,
                        gaplessPlayback: true,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          );
        },
      ),
    );
  }
}

// --- ZOOM IN / ZOOM OUT COMPONENT ---
class _HeroZoomEffect extends StatefulWidget {
  final Widget child;
  const _HeroZoomEffect({super.key, required this.child});

  @override
  State<_HeroZoomEffect> createState() => _HeroZoomEffectState();
}

class _HeroZoomEffectState extends State<_HeroZoomEffect>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _zoomAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4), // Slow, cinematic zoom
    )..repeat(reverse: true);

    _zoomAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(scale: _zoomAnimation, child: widget.child);
  }
}
