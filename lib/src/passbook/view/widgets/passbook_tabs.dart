import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';

class PassbookTabs extends StatelessWidget {
  final TabController tabController;

  const PassbookTabs({super.key, required this.tabController});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: const Color(0xFF1C1B20), // Matches your background
      child: TabBar(
        controller: tabController,
        // The "White Line" indicator styling
        indicatorColor: Colors.white,
        indicatorWeight: 2,
        indicatorSize: TabBarIndicatorSize.tab,

        // Active Tab Style (Transactions)
        labelColor: Colors.white,
        labelStyle: TextStyle(
          fontSize: 16,
          fontFamily: GoogleFonts.inter().fontFamily,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.16,
        ),

        // Inactive Tab Style (Passbook)
        unselectedLabelColor: Colors.white.withValues(alpha: 0.50),
        unselectedLabelStyle: TextStyle(
          fontSize: 16,
          fontFamily: GoogleFonts.inter().fontFamily,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.16,
        ),

        tabs: const [
          Tab(height: 40, text: 'Passbook'),
          Tab(height: 40, text: 'Transactions'),
        ],
      ),
    );
  }
}





