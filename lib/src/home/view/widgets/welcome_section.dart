import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';

class WelcomeSection extends StatelessWidget {
  const WelcomeSection({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final scale = w / 440;
    double s(double v) => v * scale;

    return Padding(
      padding: EdgeInsets.only(left: s(22), right: s(40)), // scaled
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 8,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FadeInLeft(
                  child: SizedBox(
                    height: s(42),
                    width: s(165),
                    child: Image.asset(
                      "assets/images/home/all_images/Welcome to Gamerz.webp",
                      fit: BoxFit.cover,
                    ),
                  ),
                ),

                SizedBox(height: s(9)),

                Padding(
                  padding: EdgeInsets.only(left: s(3.0)),
                  child: SizedBox(
                    height: s(6.5),
                    width: s(120),
                    child: Image.asset(
                      "assets/images/home/all_images/des.webp",
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(width: s(40)),

          Expanded(
            flex: 3,
            child: Align(
              alignment: Alignment.centerRight,
              child: FadeInRight(
                child: SizedBox(
                  height: s(116),
                  width: s(116),
                  child: Image.asset(
                    "assets/images/home/all_images/gb_logo.webp",
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
