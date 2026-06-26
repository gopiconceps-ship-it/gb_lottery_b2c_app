import 'package:gb_lottery/src/common/widgets/wallet_button.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';

class LotteryTopBar extends StatelessWidget {
  final String title;
  final Widget? leftIcon;
  final Widget? rightIcon;
  final bool showWallet;

  const LotteryTopBar({
    super.key,
    required this.title,
    this.leftIcon,
    this.rightIcon,
    this.showWallet = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          /// Left Icon
          SizedBox(width: 32, height: 32, child: leftIcon ?? const SizedBox()),

          /// Center Title
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontFamily: GoogleFonts.dmSans().fontFamily,
                fontWeight: FontWeight.w500,
                height: 1.30,
                letterSpacing: -0.17,
              ),
            ),
          ),

          /// Right Section (Wallet or Icon)
          if (showWallet)
            const WalletButton()
          else
            SizedBox(width: 32, height: 32, child: rightIcon ?? const SizedBox()),
        ],
      ),
    );
  }
}






