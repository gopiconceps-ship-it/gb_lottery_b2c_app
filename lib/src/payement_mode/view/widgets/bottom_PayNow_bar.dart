
import 'package:flutter/material.dart';
import 'package:gb_lottery/src/app/route_names.dart';
import 'package:go_router/go_router.dart';

class BottomPayNowBar extends StatelessWidget {
  final bool isWalletLinked;

  const BottomPayNowBar({super.key, required this.isWalletLinked});

  @override
  Widget build(BuildContext context) {
    if (!isWalletLinked) return const SizedBox(); // 🔥 hide if not linked

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
      decoration: const BoxDecoration(
        color: Color(0xFF24232A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          /// 🔹 WALLET INFO CARD
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                /// ICON
                Container(
                  width: 24,
                  height: 24,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Image.asset(
                    "assets/images/payment_icon/paytm-icon1.png",
                    fit: BoxFit.contain,
                  ),
                ),

                const SizedBox(width: 8),

                /// TEXT
                Expanded(
                  child: RichText(
                    text: const TextSpan(
                      children: [
                        TextSpan(
                          text: "Pay using ",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                        ),
                        TextSpan(
                          text: "Paytm Wallet",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const Text(
                  "(₹1234.50)",
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          /// 🔹 PAY BUTTON
          GestureDetector(
            onTap: () {
              /// 🔥 Navigate to success screen
              context.goNamed(RouteName.walletLinkingSuccess);
            },
            child: Container(
              height: 48,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFDFC45C), Color(0xFFA89A5F)],
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Row(
                    children: [
                      Text(
                        "Total ",
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                      Text(
                        "₹200",
                        style: TextStyle(color: Colors.white, fontSize: 14),
                      ),
                    ],
                  ),
                  Text(
                    "Pay Now",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}