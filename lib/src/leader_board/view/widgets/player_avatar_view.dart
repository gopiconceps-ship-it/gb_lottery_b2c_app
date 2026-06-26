import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class PlayerIdentityView extends StatelessWidget {
  final double size;

  const PlayerIdentityView({super.key, this.size = 35.71});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Image.asset(
        'assets/images/leader/user.webp',
        fit: BoxFit.cover,
        // Fallback placeholder if the SVG fails to load
        // placeholderBuilder: (context) => Container(
        //   decoration: const BoxDecoration(
        //     color: Color(0xFFC4C4C4),
        //     shape: BoxShape.circle,
        //   ),
        // ),
      ),
    );
  }
}
