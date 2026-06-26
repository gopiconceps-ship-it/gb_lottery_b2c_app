import 'package:gb_lottery/src/app/app_theme.dart';
import 'package:gb_lottery/src/lottery_games/view/lottery_games_page.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:gb_lottery/src/common/models/game_model.dart';

import 'dart:async';

class AbcGameSection extends StatelessWidget {
  final String selectedState;
  final List<GameModel> games;

  const AbcGameSection({
    super.key,
    required this.selectedState,
    required this.games,
  });

  @override
  Widget build(BuildContext context) {
    // 🔥 Setup Scaling: 375 is the standard design width (iPhone 11/12/13 size)
    final double screenWidth = MediaQuery.of(context).size.width;
    final double scale = screenWidth / 375;
    double s(double v) => v * scale;

    final filteredGames = selectedState == "All"
        ? games
        : games.where((g) => g.state == selectedState).toList();

    return Column(
      children: [
        SizedBox(height: s(10)),
        Text(
          "ABC Game",
          style: TextStyle(
            color: theme.context.of(context).colorScheme.primary,
            fontSize: s(16),
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: s(16)),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.symmetric(),

          itemCount: filteredGames.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: s(12),
            crossAxisSpacing: s(12),

            childAspectRatio: 167 / 160,
          ),
          itemBuilder: (context, index) {
            return GameCard(game: filteredGames[index], s: s);
          },
        ),
      ],
    );
  }
}

class GameCard extends StatefulWidget {
  final GameModel game;
  final double Function(double) s; // Pass scaling function

  const GameCard({super.key, required this.game, required this.s});

  @override
  State<GameCard> createState() => _GameCardState();
}

class _GameCardState extends State<GameCard> {
  Timer? _tickTimer;
  late String _hours;
  late String _minutes;
  late String _seconds;

  @override
  void initState() {
    super.initState();
    _hours = widget.game.hours;
    _minutes = widget.game.minutes;
    _seconds = widget.game.seconds;
    _startTimer();
  }

  void _startTimer() {
    final target = widget.game.targetDrawTime;
    if (target == null) return;

    _tickTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final now = DateTime.now();
      final diff = target.difference(now);

      if (diff.isNegative) {
        timer.cancel();
        setState(() {
          _hours = '00h';
          _minutes = '00m';
          _seconds = '00s';
        });
      } else {
        setState(() {
          _hours = '${diff.inHours.toString().padLeft(2, '0')}h';
          _minutes = '${(diff.inMinutes % 60).toString().padLeft(2, '0')}m';
          _seconds = '${(diff.inSeconds % 60).toString().padLeft(2, '0')}s';
        });
      }
    });
  }

  @override
  void dispose() {
    _tickTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final game = widget.game;

    return Container(
      padding: EdgeInsets.all(s(10)),
      decoration: BoxDecoration(
        color: const Color(0xFF24232A),
        borderRadius: BorderRadius.circular(s(8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          /// Top Section (Logo + Details)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Scaled Logo
              Container(
                width: s(50),
                height: s(50),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(s(8)),
                  image: DecorationImage(
                    image: AssetImage(game.image),
                    fit: BoxFit.fill,
                  ),
                ),
              ),
              SizedBox(width: s(10)),

              /// Scaled Text Section
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _text(
                      game.drawName.isNotEmpty ? game.drawName : game.state,
                      s(12),
                      Colors.white,
                      FontWeight.w600,
                    ),
                    _text(
                      'Win Price',
                      s(10),
                      const Color(0xFF9F9F9F),
                      FontWeight.w400,
                    ),
                    _text(game.price, s(12), Colors.white, FontWeight.w600),
                  ],
                ),
              ),
            ],
          ),

          /// Draw Info
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _text(
                'Next draw starts in :',
                s(10),
                const Color(0xFF9F9F9F),
                FontWeight.w400,
              ),
              SizedBox(height: s(4)),

              /// Scaled Timer Row
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  children: [
                    _timer(_hours),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: s(2)),
                      child: _text(':', s(12), Colors.white, FontWeight.w600),
                    ),
                    _timer(_minutes),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: s(2)),
                      child: _text(':', s(12), Colors.white, FontWeight.w600),
                    ),
                    _timer(_seconds),
                  ],
                ),
              ),
              // if (game.drawTimes.isNotEmpty) ...[
              //  // SizedBox(height: s(4)),
              //   // _text(
              //   //   'Draw Times: ${game.drawTimes.join(", ")}',
              //   //   s(9),
              //   //   const Color(0xFFCFB95D),
              //   //   FontWeight.w400,
              //   // ),
              // ],
            ],
          ),

          /// Scaled Button
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => LotteryGamesPage()),
              );
            },
            child: Container(
              width: double.infinity,
              height: s(34),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFF313038),
                borderRadius: BorderRadius.circular(s(6)),
              ),
              child: _text('Play Now', s(12), Colors.white, FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _text(String t, double size, Color c, FontWeight w) => Text(
    t,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: TextStyle(
      color: c,
      fontSize: size,
      fontWeight: w,
      fontFamily: GoogleFonts.dmSans().fontFamily,
      height: 1.2,
    ),
  );

  Widget _timer(String t) {
    final s = widget.s;
    // Auto-formatting the time (e.g., "12h" -> "12 H")
    final value = t.replaceAll(RegExp(r'[a-zA-Z]'), '');
    final unit = t.replaceAll(RegExp(r'[^a-zA-Z]'), '');

    return Container(
      width: s(42),
      height: s(18),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFF313038),
        borderRadius: BorderRadius.circular(s(4)),
      ),
      child: Text(
        '$value $unit',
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
