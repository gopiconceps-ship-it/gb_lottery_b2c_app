import 'package:flutter/material.dart';
import 'package:gb_lottery/src/home/data/home_mock_data.dart';
import 'package:google_fonts/google_fonts.dart';

class GameCenterSection extends StatelessWidget {
  const GameCenterSection({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final scale = w / 440;
    double s(double v) => v * scale;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(height: s(20)),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: HomeMockData.gameCenterItems.map((item) {
            return _GameCenterCard(
              label: item.label,
              imagePath: item.imagePath,
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _GameCenterCard extends StatelessWidget {
  final String label;
  final String imagePath;

  const _GameCenterCard({required this.label, required this.imagePath});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final scale = w / 375;
    double s(double v) => v * scale;

    const textColor = Color(0xFFDFC45C);

    return Container(
      width: s(75),
      height: s(87),
      alignment: Alignment.center, // Centers the column automatically
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage(
            "assets/images/home/all_images/game_center_frame.webp",
          ),
          fit: BoxFit.fill,
        ),
      ),
      // Padding inside the frame
      padding: EdgeInsets.all(s(12)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: s(40),
            height: s(40),
            child: Image.asset(
              imagePath,
              fit: BoxFit.contain,
              errorBuilder: (context, _, __) => Icon(
                Icons.image_not_supported,
                color: Colors.white,
                size: s(20),
              ),
            ),
          ),
          SizedBox(height: s(7)),
          FittedBox(
            child: Text(
              label,
              maxLines: 1,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textColor,
                fontSize: s(8),
                fontFamily: GoogleFonts.dmSans().fontFamily,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
