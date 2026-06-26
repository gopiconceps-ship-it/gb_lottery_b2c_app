import 'package:gb_lottery/src/app/route_names.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';

class RecommendedMethodsCard extends StatelessWidget {
  const RecommendedMethodsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF24232A),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// ðŸ”¹ HEADER (FIGMA EXACT)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'Recommended',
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

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                PaymentItem(
                  image: "assets/images/payment_icon/phonepe_Icon.png",
                  label: "PhonePe",
                  hasBackground: false,
                  onTap: () {
                    context.pushNamed(RouteName.paymentModePage, extra: true);
                  },
                ),
                PaymentItem(
                  image: "assets/images/payment_icon/gpay_Icon.png",
                  label: "GPay",
                  onTap: () {
                    context.pushNamed(RouteName.paymentModePage, extra: true);
                  },
                ),
                PaymentItem(
                  image: "assets/images/payment_icon/paytm-icon1.png",
                  label: "Paytm",
                  onTap: () {
                    context.pushNamed(RouteName.paymentModePage, extra: true);
                  },
                ),
                PaymentItem(
                  image: "assets/images/payment_icon/upi_Icon1.png",
                  label: "BHIM",
                  onTap: () {
                    context.pushNamed(RouteName.paymentModePage, extra: true);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// ðŸ”¥ REUSABLE ITEM (Image top + text bottom)
class PaymentItem extends StatelessWidget {
  final String image;
  final String label;
  final bool hasBackground;
  final VoidCallback? onTap;

  const PaymentItem({
    super.key,
    required this.image,
    required this.label,
    this.hasBackground = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8), // Added some top padding for the ripple
            hasBackground
                ? Container(
                    width: 48,
                    height: 48,
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Image.asset(image, fit: BoxFit.contain),
                  )
                : Image.asset(
                    image,
                    width: 48,
                    height: 48,
                    fit: BoxFit.contain,
                  ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontFamily: GoogleFonts.inter().fontFamily,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8), // Bottom padding for ripple
          ],
        ),
      ),
    );
  }
}
