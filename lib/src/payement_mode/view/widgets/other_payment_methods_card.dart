import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';

class OtherPaymentMethodsCard extends StatelessWidget {
  const OtherPaymentMethodsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity, // âœ… responsive
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF24232A),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// ðŸ”¹ HEADER
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'Other',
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

          /// ðŸ”¹ LIST ITEMS
          PaymentRow(
            title: 'UPI',
            image: "assets/images/payment_icon/upi_Icon1.png",
            hasBackground: true, // âœ… keep circle
          ),
          PaymentRow(
            title: 'Debit/Credit Cards',
            image: "assets/images/payment_icon/wallet_Icon.png",
            hasBackground: false,
          ),
          PaymentRow(
            title: 'Net Banking',
            image: "assets/images/payment_icon/bank_Icon.png",
            hasBackground: false,
          ),
        ],
      ),
    );
  }
}

/// ðŸ”¥ REUSABLE ROW (FIGMA PERFECT)
class PaymentRow extends StatelessWidget {
  final String title;
  final String image;
  final bool hasBackground; // âœ… NEW

  const PaymentRow({
    super.key,
    required this.title,
    required this.image,
    this.hasBackground = true, // default
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            /// ðŸ”¹ LEFT ICON
            hasBackground
                ? Container(
              width: 24,
              height: 24,
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Image.asset(
                image,
                fit: BoxFit.contain,
              ),
            )
                : Image.asset( // âœ… NO BACKGROUND
              image,
              width: 24,
              height: 24,
              fit: BoxFit.contain,
            ),

            SizedBox(width: 12),

            /// ðŸ”¹ TEXT
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontFamily: GoogleFonts.inter().fontFamily,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),

            /// ðŸ”¹ RIGHT ARROW
            Image.asset(
              "assets/images/myAccount/right_arrow_icon.png",
              width: 20,
              height: 20,
            ),
          ],
        ),
      ),
    );
  }
}





