import 'package:gb_lottery/src/lottery_games/view/lottery_games_page.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:gb_lottery/src/common/models/game_model.dart';

class YzabcGameSection extends StatelessWidget {
  final List<GameModel> games;

  const YzabcGameSection({super.key, required this.games});

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double scale = screenWidth / 375;
    double s(double v) => v * scale;

    if (games.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        Center(
          child: Text(
            'YZABC Game',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: const Color(0xFFDFC45C),
              fontSize: 16,
              fontFamily: GoogleFonts.inter().fontFamily,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: games.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 9,
            mainAxisSpacing: 10,
            childAspectRatio: 167 / 160,
          ),
          itemBuilder: (context, index) {
            final game = games[index];
            return GameCard(
              title: game.state,
              price: game.price,
              imagePath: game.image,
              lotteryId: game.id,
              series: game.series,
              gamesData: game.rawGames,
              initialTimes: game.drawTimes,
              s: s,
            );
          },
        ),
      ],
    );
  }
}

class GameCard extends StatefulWidget {
  final String title;
  final String price;
  final String imagePath;
  final String lotteryId;
  final String series;
  final List<dynamic>? gamesData;
  final List<String> initialTimes;
  final double Function(double) s;

  const GameCard({
    super.key,
    required this.title,
    required this.price,
    required this.imagePath,
    required this.lotteryId,
    required this.series,
    this.gamesData,
    this.initialTimes = const [],
    required this.s,
  });

  @override
  State<GameCard> createState() => _GameCardState();
}

class _GameCardState extends State<GameCard> {
  @override
  Widget build(BuildContext context) {
    final s = widget.s;

    return Container(
      width: s(167),
      height: s(160),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF24232A),
        borderRadius: BorderRadius.circular(8),
      ),

      /// 🔥 SAME OVERFLOW FIX
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Top Section
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: s(50),
                  height: s(50),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    image: DecorationImage(
                      image: AssetImage(widget.imagePath),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                SizedBox(width: s(8)),

                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.topLeft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _text(
                          widget.title,
                          s(12),
                          Colors.white,
                          FontWeight.w600,
                        ),
                        _text(
                          'Win Price',
                          s(12),
                          const Color(0xFF9F9F9F),
                          FontWeight.w400,
                        ),
                        SizedBox(height: s(1)),
                        _text(
                          widget.price,
                          s(12),
                          Colors.white,
                          FontWeight.w600,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: s(8)),

            /// Next Draw
            _text(
              'Next draw starts in :',
              s(10.3),
              const Color(0xFF9F9F9F),
              FontWeight.w400,
            ),

            SizedBox(height: s(4)),

            /// Timer
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  _timeBox('01h'),
                  SizedBox(width: s(3)),
                  _text(':', s(12), Colors.white, FontWeight.w600),
                  SizedBox(width: s(3)),
                  _timeBox('01m'),
                  SizedBox(width: s(3)),
                  _text(':', s(12), Colors.white, FontWeight.w600),
                  SizedBox(width: s(3)),
                  _timeBox('30s'),
                ],
              ),
            ),

            SizedBox(height: s(8)),

            /// Button
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => LotteryGamesPage()),
                );
              },
              child: Container(
                width: double.infinity,
                height: s(34),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFF313038),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: _text('Play Now', s(12), Colors.white, FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 🔥 SAME TEXT STYLE (no italic anywhere)
  Widget _text(String t, double s, Color c, FontWeight w) => Text(
    t,
    style: TextStyle(
      color: c,
      fontSize: s,
      fontWeight: w,
      fontFamily: GoogleFonts.dmSans().fontFamily,
      textBaseline: TextBaseline.alphabetic,
    ),
  );

  String formatTime(String t) {
    final value = t.replaceAll(RegExp(r'[a-zA-Z]'), '');
    final unit = t.replaceAll(RegExp(r'[^a-zA-Z]'), '');
    return '$value $unit';
  }

  Widget _timeBox(String t) {
    final s = widget.s;
    return Container(
      width: s(42),
      height: s(18),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFF313038),
        borderRadius: BorderRadius.circular(s(4)),
      ),
      child: Text(
        formatTime(t),
        style: TextStyle(
          color: Colors.white,
          fontSize: s(10),
          fontFamily: GoogleFonts.dmSans().fontFamily,
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }
}
