import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class QuickActionsRow extends StatelessWidget {
  const QuickActionsRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Padding matches your GameCenter/Welcome sections
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildActionCard(
            'Add Money',
            'assets/images/lottery_home/add_money.png',
          ),
          _buildActionCard(
            'My Results',
            'assets/images/lottery_home/my_result.png',
          ),
          _buildActionCard(
            'Customer Support',
            'assets/images/lottery_home/customer_support.png',
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(String label, String imagePath) {
  const borderColor = Color(0xFFFFE683);
  const textColor = Color(0xFFCFB95D);

  return Container(
    width: 104,
    height: 102,
    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
    decoration: ShapeDecoration(
      shape: RoundedRectangleBorder(
        side: const BorderSide(width: 1, color: borderColor),
        borderRadius: BorderRadius.circular(8),
      ),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          imagePath,
          height: 65,
          width: 65,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) => const Icon(
            Icons.help_outline,
            color: borderColor,
            size: 30,
          ),
        ),

        const SizedBox(height: 5),

        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: textColor,
            fontSize: 10,
            fontFamily: GoogleFonts.dmSans().fontFamily,
            fontWeight: FontWeight.w400,
            height: 1.1,
          ),
        ),
      ],
    ),
  );
}
}
