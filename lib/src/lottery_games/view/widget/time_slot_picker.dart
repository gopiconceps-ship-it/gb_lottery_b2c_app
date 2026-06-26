import 'package:flutter/material.dart';
import 'package:gb_lottery/src/app/color_palette.dart';
import 'package:google_fonts/google_fonts.dart';

class TimeSlotPicker extends StatelessWidget {
  final double Function(double) s;
  final List<String> slots;
  final String? selectedTime;
  final Function(String) onSelectionChanged;

  const TimeSlotPicker({
    super.key,
    required this.s,
    required this.slots,
    this.selectedTime,
    required this.onSelectionChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: s(60),
      padding: EdgeInsets.only(top: s(12), bottom: s(12)),
      color: const Color(0xFF1B1A1F),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: slots.length,
        separatorBuilder: (_, __) => SizedBox(width: s(10)),
        itemBuilder: (context, index) {
          final time = slots[index];
          final isSelected = selectedTime == time;

          return GestureDetector(
            onTap: () => onSelectionChanged(time),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: s(14), vertical: s(9)),
              decoration: BoxDecoration(
                gradient: isSelected
                    ? const LinearGradient(
                        begin: Alignment.centerRight,
                        end: Alignment.centerLeft,
                        colors: [Color(0xFFDFC45C), Color(0xFFA89A5F)],
                      )
                    : null,
                color: isSelected ? null : ColorPalette.backgroundDark,
                borderRadius: BorderRadius.circular(s(8)),
              ),
              child: Center(
                child: Text(
                  time,
                  style: GoogleFonts.dmSans(
                    color: Colors.white,
                    fontSize: s(14),
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    height: 1.3,
                    letterSpacing: s(-0.14),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
