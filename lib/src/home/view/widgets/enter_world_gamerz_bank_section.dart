import 'package:flutter/material.dart';

class EnterWorldGamerzBankSection extends StatelessWidget {
  final String framePath;
  final String imagePath;
  final double height;

  const EnterWorldGamerzBankSection({
    super.key,
    required this.framePath,
    required this.imagePath,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final scale = w / 440;
    double s(double v) => v * scale;

    return SizedBox(
      height: s(height),
      width: double.infinity,
      child: Stack(
        children: [
          /// 🖼️ FRAME IMAGE
          Positioned.fill(child: Image.asset(framePath, fit: BoxFit.fill)),

          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                s(10), // left
                s(8), // top
                s(10), // right
                s(8), // bottom
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(s(10)),
                child: Image.asset(imagePath, fit: BoxFit.cover),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class EnterWorldGamerzBankBanner extends StatelessWidget {
  const EnterWorldGamerzBankBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final scale = w / 440;
    double s(double v) => v * scale;

    return Column(
      children: [
        EnterWorldGamerzBankSection(
          framePath: "assets/images/home/all_images/Frame_horizontal.webp",
          imagePath: "assets/images/home/all_images/rummy-banner.webp",
          height: s(175),
        ),

        SizedBox(height: s(17)),

        Row(
          children: [
            Expanded(
              child: EnterWorldGamerzBankSection(
                framePath: "assets/images/home/all_images/squrae_frame.webp",
                imagePath: "assets/images/home/all_images/cricket banner.webp",
                height: s(175),
              ),
            ),

            SizedBox(width: s(16)),

            Expanded(
              child: EnterWorldGamerzBankSection(
                framePath: "assets/images/home/all_images/squrae_frame.webp",
                imagePath: "assets/images/home/all_images/lottery banner.webp",
                height: s(175),
              ),
            ),
          ],
        ),

        SizedBox(height: s(17)),

        EnterWorldGamerzBankSection(
          framePath: "assets/images/home/all_images/Frame_horizontal.webp",
          imagePath: "assets/images/home/all_images/horse_race_banner.webp",
          height: s(175),
        ),
      ],
    );
  }
}
