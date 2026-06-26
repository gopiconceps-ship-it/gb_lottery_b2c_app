import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:gb_lottery/src/wallet_link/view/widgets/otp_layout.dart';

import 'package:go_router/go_router.dart';

class WalletLinkingOtpPage extends StatelessWidget {
  const WalletLinkingOtpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1C1B20),
      body: SafeArea(
        child: Column(
          children: [
            // --- Custom App Bar ---
            _buildAppBar(context),

            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 20),
                  child: OtpLayout(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
          ),
          SizedBox(width: 12),
          Text(
            'Link Paytm Wallet',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontFamily: GoogleFonts.inter().fontFamily,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}






