import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:gb_lottery/src/home/data/home_mock_data.dart';

class PureLuckSection extends StatelessWidget {
  const PureLuckSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Center(
          child: Image.asset(
            "assets/images/home/all_images/pure_luck.webp",
            fit: BoxFit.fill,
          ),
        ),
        const SizedBox(height: 34),
        ...List.generate((HomeMockData.pureLuckGames.length / 4).ceil(), (
          rowIndex,
        ) {
          final startIdx = rowIndex * 4;
          final items = HomeMockData.pureLuckGames
              .asMap()
              .entries
              .where((e) => e.key >= startIdx && e.key < startIdx + 4)
              .toList();

          return Padding(
            padding: EdgeInsets.only(
              bottom:
                  rowIndex < (HomeMockData.pureLuckGames.length / 4).ceil() - 1
                  ? 12
                  : 0,
            ),
            child: Row(
              children: items
                  .map(
                    (e) => Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: _PureLuckCard(
                          game: e.value,
                          gameNumber: e.key + 1,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          );
        }),
      ],
    );
  }
}

class _PureLuckCard extends StatefulWidget {
  const _PureLuckCard({required this.game, required this.gameNumber});
  final PureLuckGame game;
  final int gameNumber;

  @override
  State<_PureLuckCard> createState() => _PureLuckCardState();
}

class _PureLuckCardState extends State<_PureLuckCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const goldColor = Color(0xFFE6CD7D);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final double animValue = Curves.easeInOut.transform(_controller.value);
        final double scale = widget.game.isPopular
            ? 1.0 + (animValue * 0.10)
            : 1.0;

        return Transform.scale(
          scale: scale,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // --- FRAME LOGIC WITHOUT POSITIONED ---
              Container(
                width: 75,
                height: 87,
                padding: const EdgeInsets.all(
                  6,
                ), // Creates space for the frame border
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(
                      "assets/images/home/all_images/pure_luck_frame.webp",
                    ),
                    fit: BoxFit.fill,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Image.asset(
                    widget.game.imagePath,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.casino_rounded,
                      color: goldColor,
                      size: 32,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }
}
