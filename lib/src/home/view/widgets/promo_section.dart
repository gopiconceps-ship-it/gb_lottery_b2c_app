import 'package:flutter/material.dart';
import 'package:gb_lottery/src/home/data/home_mock_data.dart';

class PromoSection extends StatelessWidget {
  const PromoSection({super.key});

  @override
  Widget build(BuildContext context) {
    // Scaling logic
    final w = MediaQuery.of(context).size.width;
    final scale = w / 440;
    double s(double v) => v * scale;

    const goldColor = Color(0xFFE6CD7D);

    return Container(
      height: s(116),
      width: double.infinity,
      // Centering the text inside the container
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage(
            "assets/images/home/all_images/promotional_frame.webp",
          ),
          // This replaces Positioned.fill + Image.asset
          fit: BoxFit.fill,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: s(32),
        ), // Slightly more padding for the text
        child: Text(
          HomeMockData.promoTitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: s(16),
            fontStyle: FontStyle.italic,
            color: goldColor,
          ),
        ),
      ),
    );
  }
}
