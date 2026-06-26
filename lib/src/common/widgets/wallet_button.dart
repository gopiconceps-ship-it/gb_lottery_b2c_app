import 'package:gb_lottery/src/common/services/services_locator.dart';
import 'package:gb_lottery/src/common/services/wallet_service.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:gb_lottery/src/app/color_palette.dart';

class WalletButton extends StatelessWidget {
  const WalletButton({super.key, this.balance, this.onTap});

  final String? balance;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final walletService = getIt<WalletService>();

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          height: 32,
          width: 110,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: ShapeDecoration(
            gradient: const LinearGradient(
              begin: Alignment(1.00, 0.50),
              end: Alignment(0.00, 0.50),
              colors: [Color(0xFFDFC45C), Color(0xFFA89A5F)],
            ),
            shape: RoundedRectangleBorder(
              side: BorderSide(width: 1, color: Colors.white.withOpacity(0.10)),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: ListenableBuilder(
                  listenable: walletService,
                  builder: (context, child) {
                    final balanceValue = walletService.getBalance();
                    final balance = balanceValue.toStringAsFixed(2);
                    return Text(
  '₹ $balance',
  textAlign: TextAlign.center,
  maxLines: 1,
  style: TextStyle(
    fontWeight: FontWeight.w600,
    fontSize: 14,
    fontFamily: GoogleFonts.inter().fontFamily,
    color: Colors.white,
    letterSpacing: 0.14,
  ),
);
                  },
                ),
              ),

              Container(
                width: 20,
                height: 20,
                decoration: const BoxDecoration(
                  color: Colors.white24,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
