import 'package:flutter/material.dart';
import 'package:gb_lottery/src/app/color_palette.dart';
import 'package:google_fonts/google_fonts.dart';

class LotteryDropdownWidget extends StatelessWidget {
  final double Function(double) s;
  final String text;
  final List<String> items;
  final ValueChanged<String> onSelected;
  final bool isEnabled;

  const LotteryDropdownWidget({
    super.key,
    required this.s,
    required this.text,
    required this.items,
    required this.onSelected,
    this.isEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: s(66),
      padding: EdgeInsets.symmetric(horizontal: s(16)),
      decoration: BoxDecoration(
        color: ColorPalette.backgroundDark,
        borderRadius: BorderRadius.circular(s(10)),

      ),
      child: PopupMenuButton<String>(
        enabled: isEnabled,
        onSelected: onSelected,
        color: ColorPalette.backgroundDark,
        offset: Offset(0, s(66)), // Show below the widget
        constraints: BoxConstraints(
          maxHeight: s(180),
          minWidth: MediaQuery.of(context).size.width - s(32),
        ),
        itemBuilder: (context) {
          return items.map((item) {
            return PopupMenuItem<String>(
              value: item,
              child: Text(
                item,
                style: GoogleFonts.dmSans(color: Colors.white, fontSize: s(14)),
              ),
            );
          }).toList();
        },
        child: Row(
          children: [
            Expanded(
              child: Text(
                text,
                style: GoogleFonts.dmSans(
                  color: isEnabled
                      ? const Color(0xFF9F9F9F)
                      : const Color(0xFF6F6F6F),
                  fontSize: s(15),
                  fontWeight: FontWeight.w600,

                  height: 20 / 15,
                ),
              ),
            ),
            if (isEnabled)
              Image.asset(
                "assets/images/buy_ticket/ep_arrow-down-bold.png",
                height: s(16),
                width: s(16),
              ),
          ],
        ),
      ),
    );
  }
}
