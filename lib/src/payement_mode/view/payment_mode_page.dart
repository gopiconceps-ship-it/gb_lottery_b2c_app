import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:gb_lottery/src/common/widgets/default_top_navigation_bar.dart';
import 'package:gb_lottery/src/payement_mode/view/widgets/bottom_PayNow_bar.dart';
import 'widgets/payment_summary_card.dart';
import 'widgets/recommended_methods_card.dart';
import 'widgets/wallet_link_card.dart';
import 'widgets/other_payment_methods_card.dart';

class PaymentModePage extends StatelessWidget {
  final bool isWalletLinked;

  const PaymentModePage({super.key, required this.isWalletLinked});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1C1B20),

      appBar: DefaultTopNavigationBar(
        title: 'Payment Mode',
        showwallet: false,
        onBackTap: () => context.pop(),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Center(child: ViewOffersButton()),
          ),
        ],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            children: [
              const PaymentSummaryCard(),
              SizedBox(height: 16),
              const RecommendedMethodsCard(),
              SizedBox(height: 16),
              WalletLinkCard(isWalletLinked: isWalletLinked),
              SizedBox(height: 16),
              const OtherPaymentMethodsCard(),

              SizedBox(height: 100), // âœ… space for bottom bar
            ],
          ),
        ),
      ),

      /// âœ… NOW WORKS
      bottomNavigationBar: SafeArea(
        child: BottomPayNowBar(isWalletLinked: isWalletLinked),
      ),
    );
  }
}

class ViewOffersButton extends StatelessWidget {
  const ViewOffersButton({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => debugPrint("View Offers Tapped"),
      child: Container(
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFF24232A),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          'View Offers',
          style: TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontFamily: GoogleFonts.inter().fontFamily,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
