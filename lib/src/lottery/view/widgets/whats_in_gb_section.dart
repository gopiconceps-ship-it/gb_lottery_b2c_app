import 'package:gb_lottery/src/app/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:gb_lottery/src/common/models/game_model.dart';

class WhatsInGbSection extends StatelessWidget {
  final List<LotteryFeatureModel> features;

  const WhatsInGbSection({super.key, required this.features});

  @override
  Widget build(BuildContext context) {
    if (features.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        Text(
          "What's in GB",
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFFDFC45C),
            fontSize: 16,
            fontStyle: FontStyle.italic,
            fontFamily: GoogleFonts.inter().fontFamily,
            fontWeight: FontWeight.w600,
            height: 1.38,
          ),
        ),
        SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: features.map((feature) {
              return _buildFeatureItem(feature.label, feature.imagePath, context);
            }).toList(),
          ),
        ),
      ],
    );
  }

 Widget _buildFeatureItem(String label, String imagePath, BuildContext context) {
  final theme = Theme.of(context);

  return Column(
    children: [
      SizedBox(
        width: 49,
        height: 61,
        child: Stack(
          children: [
            // 🔹 Background frame (same size as box)
            Image.asset(
              "assets/images/home/all_images/framegame.webp",
              width: 49,
              height: 61,
              fit: BoxFit.fill,
            ),

            // 🔹 Inner image with proper clipping
            Padding(
              padding: const EdgeInsets.all(4.5),
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(50),
                  topRight: Radius.circular(50),
                ),
                child: Image.asset(
                  imagePath,
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => const Center(
                    child: Icon(
                      Icons.image_not_supported,
                      color: Colors.white24,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 2),
      Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: theme.colorScheme.primary, 
          fontSize: 10,
          fontFamily: GoogleFonts.inter().fontFamily,
          fontWeight: FontWeight.w600,
        ),
      ),
    ],
  );
}}
