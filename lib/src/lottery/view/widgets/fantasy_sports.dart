import 'dart:async';
import 'package:flutter/material.dart';

class FantasySports extends StatefulWidget {
  const FantasySports({super.key});

  @override
  State<FantasySports> createState() => _FantasySportsState();
}

class _FantasySportsState extends State<FantasySports> {
  static const String _base = 'assets/images/home';

  // 1. Scroll Controller and Timer for Auto-loop
  final ScrollController _scrollCtrl = ScrollController();
  Timer? _timer;

  // 2. Data List (Base items)
  final List<String> _banners = [
    '$_base/home_placeholder_1.webp',
    '$_base/home_ipl_logo.webp',
    '$_base/home_placeholder_1.webp',
  ];

  @override
  void initState() {
    super.initState();
    // Start auto-scroll after layout is rendered
    WidgetsBinding.instance.addPostFrameCallback((_) => _startLoop());
  }

  void _startLoop() {
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (!_scrollCtrl.hasClients) return;

      double maxScroll = _scrollCtrl.position.maxScrollExtent;
      double currentScroll = _scrollCtrl.offset;
      double step = 162.0; // Image width (150) + spacing (12)

      if (currentScroll >= maxScroll - 5) {
        _scrollCtrl.jumpTo(0); // Silent jump back to start
      } else {
        _scrollCtrl.animateTo(
          currentScroll + step,
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Tripled list for a seamless infinite scroll illusion
    final loopingList = [..._banners, ..._banners, ..._banners];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // --- 1. TITLE WITH HIGHLIGHT ---
          Center(
            child: Text(
              'Fantasy Sports',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 18,
                fontStyle: FontStyle.italic,
                foreground: Paint()
                  ..shader = const LinearGradient(
                    colors: [
                      Color(0xFFDFC45C),
                      Color(0xFFF3E5AB),
                      Color(0xFFDFC45C),
                    ],
                  ).createShader(const Rect.fromLTWH(0.0, 0.0, 200.0, 20.0)),
              ),
            ),
          ),
          const SizedBox(height: 2),
          const Center(
            child: Text(
              'Build your team. Play smart. Win real rewards.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontStyle: FontStyle.italic,
                color: Colors.white70,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          const SizedBox(height: 12),

          // --- 2. AUTO-LOOPING BANNERS ---
          SizedBox(
            height: 64,
            child: SingleChildScrollView(
              controller: _scrollCtrl,
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: loopingList
                    .map((path) => _buildBannerImage(path))
                    .toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBannerImage(String fullPath) {
    return Container(
      width: 150,
      height: 64,
      margin: const EdgeInsets.only(right: 12), // Consistent spacing
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.asset(
          fullPath,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            color: const Color(0xFF24232A),
            child: const Icon(Icons.broken_image, color: Colors.white10),
          ),
        ),
      ),
    );
  }
}
