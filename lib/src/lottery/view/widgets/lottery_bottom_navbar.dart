import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart'; // Ensure go_router is imported

class LotteryBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTabSelected;

  const LotteryBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
  });

  static const _labels = ["Home", "Favorites", "Result", "Profile"];
  static const _icons = [
    "assets/images/bottom_icons/navi_home.png",
    "assets/images/bottom_icons/navi_favourites.png",
    "assets/images/bottom_icons/navi_result.png",
    "assets/images/bottom_icons/navi_profile.png",
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF1B1A1F),
        border: Border(top: BorderSide(color: Color(0xFF313038), width: 0.5)),
      ),
      child: SafeArea(
        child: SizedBox(
          height: 65,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(_labels.length, (index) {
              final isSelected = currentIndex == index;
              final color = isSelected
                  ? const Color(0xFFDFC45C)
                  : const Color(0xFFE2E2E2);

              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  
                  if (index == 3) {
                    context.pushNamed("myAccount");
                  } else {
                    // Handle other tabs as normal
                    onTabSelected(index);
                  }
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      _icons[index],
                      width: 24,
                      height: 21,
                      fit: BoxFit.contain,
                      color: color,
                    ),
                    SizedBox(height: 4),
                    Text(
                      _labels[index],
                      style: TextStyle(
                        fontSize: 10,
                        fontFamily: GoogleFonts.dmSans().fontFamily,
                        color: color,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}





