import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:gb_lottery/src/leader_board/view/widgets/player_avatar_view.dart';

class LeaderboardRowItem extends StatelessWidget {
  final String rank;
  final String playerName;
  final String coinCount;
  final bool isHighlighted;

  const LeaderboardRowItem({
    super.key,
    required this.rank,
    required this.playerName,
    required this.coinCount,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 55,
      color: isHighlighted ? const Color(0xFF313038) : Colors.transparent,
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Row(
        children: [
          SizedBox(
            width: 25,
            child: Text(
              rank,
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontFamily: GoogleFonts.inter().fontFamily,
              ),
            ),
          ),
          SizedBox(width: 15),
          const PlayerIdentityView(),
          SizedBox(width: 12),
          Text(
            playerName,
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontFamily: GoogleFonts.inter().fontFamily,
            ),
          ),
          Spacer(),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                coinCount,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontFamily: GoogleFonts.inter().fontFamily,
                ),
              ),
              Text(
                'Win Coins',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontFamily: GoogleFonts.inter().fontFamily,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}






