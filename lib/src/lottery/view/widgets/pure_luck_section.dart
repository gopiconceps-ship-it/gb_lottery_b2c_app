import 'package:flutter/material.dart';
import 'package:logger/logger.dart';

final log = Logger();

// Model class for the games
class PureLuckGame {
  final String title;
  final String imagePath;
  final String? categoryBanner;

  const PureLuckGame({
    required this.title,
    required this.imagePath,
    this.categoryBanner,
  });
}

class PureLuckSection extends StatelessWidget {
  const PureLuckSection({super.key});

  // --- Asset Configuration ---
  static const String _base = 'assets/images/home';

  // --- Internal Data ---
  static const List<PureLuckGame> _games = [
    PureLuckGame(
      title: 'MORE SLOTS',
      imagePath: '$_base/home_lobby_slots.webp',
      categoryBanner: 'MORE SLOTS',
    ),
    PureLuckGame(
      title: 'E - GAMING',
      imagePath: '$_base/home_lobby_ezg.webp',
      categoryBanner: 'MORE SLOTS',
    ),
    PureLuckGame(
      title: 'MARBLES LOBBY',
      imagePath: '$_base/home_lobby_asg.webp',
      categoryBanner: 'MARBLES',
    ),
    PureLuckGame(
      title: 'PLAY NOW',
      imagePath: '$_base/home_lobby_marbles.webp',
    ),
    PureLuckGame(
      title: 'WINFINITY',
      imagePath: '$_base/home_lobby_win_live.webp',
      categoryBanner: 'MORE SLOTS',
    ),
    PureLuckGame(
      title: 'ASIA GAMING',
      imagePath: '$_base/home_game_03.webp',
      categoryBanner: 'MORE SLOTS',
    ),
    PureLuckGame(
      title: 'EZUGI',
      imagePath: '$_base/home_lobby_vivo.webp',
      categoryBanner: 'MORE SLOTS',
    ),
    PureLuckGame(
      title: 'VIVO GAMING',
      imagePath: '$_base/home_lobby_asg.webp',
      categoryBanner: 'MORE SLOTS',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    const goldColor = Color(0xFFE6CD7D);
    const taglineColor = Color(0xFFD4D4D4);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // --- Title & Tagline ---
          const Text(
            'Pure Luck - Instant results.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 18,
              color: goldColor,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'No strategy. Just spin and see',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: taglineColor,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 20),

          // --- 4-Column Grid logic ---
          ...List.generate((_games.length / 4).ceil(), (rowIndex) {
            final startIdx = rowIndex * 4;
            final rowItems = _games
                .asMap()
                .entries
                .where((e) => e.key >= startIdx && e.key < startIdx + 4)
                .toList();

            return Padding(
              padding: EdgeInsets.only(
                bottom: rowIndex < (_games.length / 4).ceil() - 1 ? 12 : 0,
              ),
              child: Row(
                children: rowItems.map((e) {
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: e.key % 4 == 0 ? 0 : 6,
                        right: e.key % 4 == 3 ? 0 : 6,
                      ),
                      child: _PureLuckCard(
                        game: e.value,
                        gameNumber: e.key + 1,
                      ),
                    ),
                  );
                }).toList(),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _PureLuckCard extends StatelessWidget {
  const _PureLuckCard({required this.game, required this.gameNumber});
  final PureLuckGame game;
  final int gameNumber;

  @override
  Widget build(BuildContext context) {
    const goldColor = Color(0xFFE6CD7D);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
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
              game.imagePath,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: const Color(0xFF24232A),
                child: const Icon(Icons.casino, color: goldColor),
              ),
            ),
          ),
        ),
        // const SizedBox(height: 4),
        // Text(
        //   'Game ${gameNumber.toString().padLeft(2, '0')}',
        //   style: TextStyle(fontSize: 10, color: Colors.white70),
        // ),
      ],
    );
  }
}
