import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class HomeBottomNav extends StatefulWidget {
  const HomeBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  final int selectedIndex;
  final ValueChanged<int> onTap;

  @override
  State<HomeBottomNav> createState() => _HomeBottomNavState();
}

class _HomeBottomNavState extends State<HomeBottomNav>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  static const _navIcons = [
    'assets/images/home/home.png',
    'assets/images/home/games.png',
    'assets/images/home/leader_board.png',
    'assets/images/home/profile.png',
  ];

  static const _iconSizes = [
    Size(24, 24),
    Size(24, 24),
    Size(24, 24),
    Size(24, 24),
  ];

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        height: 80,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF161616),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: Colors.white.withOpacity(0.1),
            width: 1,
          ),
        ),
        child: Container(
          margin: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF313038),
                Color(0xFF1C1B20),
              ],
            ),
          ),
          child: Row(
            children: List.generate(4, (index) {
              final bool showDivider =
                  index < 3 &&
                  widget.selectedIndex != index &&
                  widget.selectedIndex != (index + 1);

              return Expanded(
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    _buildNavItem(index),
                    if (showDivider)
                      Positioned(
                        right: 0,
                        child: _buildImageDivider(),
                      ),
                  ],
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _buildImageDivider() {
    return SizedBox(
      width: 1,
      height: 30,
      child: Opacity(
        opacity: 0.4,
        child: Image.asset(
          'assets/images/home/line.webp',
          fit: BoxFit.fill,
          errorBuilder: (_, __, ___) {
            return Container(
              color: Colors.white.withOpacity(0.2),
            );
          },
        ),
      ),
    );
  }

  Widget _buildNavItem(int index) {
    final isSelected = widget.selectedIndex == index;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (!isSelected) {
          HapticFeedback.lightImpact();
          widget.onTap(index);
        }
      },
      child: Padding(
        padding: const EdgeInsets.only(right: 1),
        child: SizedBox.expand(
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: isSelected
                  ? _selectedDesign(index)
                  : _normalIcon(index),
            ),
          ),
        ),
      ),
    );
  }

  Widget _selectedDesign(int index) {
  return AnimatedBuilder(
    animation: _controller,
    builder: (context, child) {
      return SizedBox(
        key: ValueKey("sel_$index"),
        width: 58,
        height: 56,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // ⭐ OUTER GOLD GRADIENT BORDER
            Container(
              width: 64,
              height: 62,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFFFFE684),
                    Color(0xFF796B32),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),

            // ⭐ INNER DARK PANEL
            Padding(
              padding: const EdgeInsets.all(3),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF1A1A1A),
                      Color(0xFF0F0F0F),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.7),
                      blurRadius: 6,
                      spreadRadius: -2,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),

            // ⭐ SWEEP ANIMATION
            CustomPaint(
              size: const Size(64, 62),
              painter: _BlackSweepOverlay(
                _controller.value,
              ),
            ),

            // ⭐ ICON
            Container(
              width: 58,
              height: 56,
              alignment: Alignment.center,
              child: ShaderMask(
                blendMode: BlendMode.srcIn,
                shaderCallback: (rect) {
                  return const LinearGradient(
                    colors: [
                      Color(0xFFFFE684),
                      Color(0xFFB8972E),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ).createShader(rect);
                },
                child: Image.asset(
                  _navIcons[index],
                  width: _iconSizes[index].width,
                  height: _iconSizes[index].height,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

Widget _normalIcon(int index) {
  return Image.asset(
    _navIcons[index],
    key: ValueKey("norm_$index"),
    width: _iconSizes[index].width,
    height: _iconSizes[index].height,
    color: const Color(0xFF6B6B6B),
  );
}
    }

class _BlackSweepOverlay extends CustomPainter {
  final double progress;

  _BlackSweepOverlay(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    final gradient = LinearGradient(
      begin: Alignment.bottomLeft,
      end: Alignment.topRight,
      colors: const [
        Colors.transparent,
        Color(0xFF3A2F12),
        Color(0xFF8A6B2A),
        Color(0xFF8A6B2A),
        Color(0xFF5A471A),
        Colors.transparent,
      ],
      stops: const [
        0.0,
        0.25,
        0.4,
        0.55,
        0.75,
        1.0,
      ],
      transform: GradientRotation(progress * math.pi * 2),
    );

    final paint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.3
      ..maskFilter = const MaskFilter.blur(
        BlurStyle.solid,
        3,
      );

    final rrect = RRect.fromRectAndRadius(
      rect.deflate(2),
      const Radius.circular(16),
    );

    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _BlackSweepOverlay oldDelegate) {
    return oldDelegate.progress != progress;
  }
}