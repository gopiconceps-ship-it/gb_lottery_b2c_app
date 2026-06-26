import 'package:flutter/material.dart';
import 'package:gb_lottery/src/app/app_theme.dart';
import 'package:gb_lottery/src/wallet_link/view/widgets/wallet_item.dart';
import 'package:gb_lottery/src/wallet_link/view/widgets/wallet_linked_item.dart';
import 'package:go_router/go_router.dart';


class WalletLinkCard extends StatelessWidget {
  final bool isWalletLinked;

  const WalletLinkCard({
    super.key,
    required this.isWalletLinked,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: theme.context.of(context).cardColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'Wallets',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),

            /// 🔥 MAIN LOGIC HERE
            child: isWalletLinked
                ? const WalletLinkedItem()   // ✅ after success
                : const WalletItem(),        // ❌ before link
          ),
        ],
      ),
    );
  }
}