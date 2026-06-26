import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:gb_lottery/src/app/app_theme.dart';
import 'package:go_router/go_router.dart';
import 'package:gb_lottery/src/app/route_names.dart';

class WalletLinkingPage extends StatelessWidget {
  const WalletLinkingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: theme.context.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          _buildCustomStatusBar(),
          _buildCustomAppBar(context),

          /// ðŸ”¹ MAIN CONTENT
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                child: _buildCard(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// ðŸ”¥ CARD (FIGMA MATCH)
  Widget _buildCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      decoration: BoxDecoration(
        color: theme.context.of(context).cardColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildLogoHeader(),
          SizedBox(height: 24),
          _buildActionButtons(context),
        ],
      ),
    );
  }

  /// ðŸ”¹ LOGO + TEXT
  Widget _buildLogoHeader() {
    return Column(
      children: [
        Container(
          width: 48,
          height: 48,
          padding: const EdgeInsets.all(6),
          decoration: const BoxDecoration(
            color: Color(0xFFF3F5F4),
            shape: BoxShape.circle,
          ),
          child: Image.asset(
            "assets/images/payment_icon/paytm-icon1.png", // âœ… your asset
            fit: BoxFit.contain,
          ),
        ),

        SizedBox(height: 16),

        Text(
          'Link Paytm wallet with',
          style: TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontFamily: GoogleFonts.inter().fontFamily,
            fontWeight: FontWeight.w400,
            height: 1.4,
          ),
        ),

        SizedBox(height: 4),

        Text(
          '9900887766',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontFamily: GoogleFonts.inter().fontFamily,
            fontWeight: FontWeight.w600,
            height: 1.3,
          ),
        ),
      ],
    );
  }

  /// ðŸ”¹ BUTTONS
  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        /// âœ… PROCEED
        InkWell(
          onTap: () => context.pushNamed(RouteName.walletOtpSent),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: double.infinity,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  theme.context.of(context).primaryColor,
                  theme.context.of(context).primaryColor.withValues(alpha: 0.8),
                ],
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'Proceed',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontFamily: GoogleFonts.inter().fontFamily,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.16,
              ),
            ),
          ),
        ),

        SizedBox(height: 12),

        /// âœ… CANCEL
        InkWell(
          onTap: () => context.pop(),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: double.infinity,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: theme.context.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontFamily: GoogleFonts.inter().fontFamily,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.16,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// ðŸ”¹ STATUS BAR
  Widget _buildCustomStatusBar() {
    return Container(
      height: 40,
      padding: const EdgeInsets.only(top: 10, left: 16, right: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('7:59 AM', style: TextStyle(color: Colors.white, fontSize: 12)),
          Icon(Icons.battery_full, color: Colors.white, size: 16),
        ],
      ),
    );
  }

  /// ðŸ”¹ APP BAR
  Widget _buildCustomAppBar(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => context.pop(),
          ),
          Text(
            'Link Paytm Wallet',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontFamily: GoogleFonts.inter().fontFamily,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}





