
import 'package:flutter/material.dart';

class WalletLinkedItem extends StatelessWidget {
  const WalletLinkedItem({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF313038),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Image.asset(
              "assets/images/payment_icon/paytm_Icon.png",
              fit: BoxFit.contain,
            ),
          ),

          const SizedBox(width: 12),

          const Expanded(
            child: Text(
              'Paytm (₹1234.50)',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),

          const Icon(Icons.check_circle, color: Colors.green, size: 18),
        ],
      ),
    );
  }
}