import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';

class PaymentSummaryCard extends StatelessWidget {
  const PaymentSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity, // responsive
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF24232A),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          /// TEXT
          Expanded(
            child: Text(
              'Amount Payable: ₹200',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontFamily: GoogleFonts.inter().fontFamily,
                fontWeight: FontWeight.w600,
                height: 1.25,
                letterSpacing: 0.16,
              ),
            ),
          ),

          /// SPACE BETWEEN TEXT & ICON
          SizedBox(width: 12),

          /// RIGHT ICON (replace with your asset)
          Image.asset(
            "assets/images/payment_icon/edit.png", // change if needed
            width: 20,
            height: 20,
          ),
        ],
      ),
    );
  }
}





