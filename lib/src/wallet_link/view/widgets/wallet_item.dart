
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class WalletItem extends StatelessWidget {
  const WalletItem({super.key});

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
              'Paytm',
              style: TextStyle(color: Colors.white),
            ),
          ),

          InkWell(
            onTap: () {
              context.push('/walletLinkingPage');
            },
            child: const Text(
              'Link Now',
              style: TextStyle(color: Color(0xFF16996B)),
            ),
          ),
        ],
      ),
    );
  }
}