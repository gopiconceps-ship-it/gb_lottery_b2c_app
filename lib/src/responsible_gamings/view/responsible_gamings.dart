import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ResponsibleGamings extends StatefulWidget {
  const ResponsibleGamings({super.key});

  @override
  State<ResponsibleGamings> createState() => _ResponsibleGamingsState();
}

class _ResponsibleGamingsState extends State<ResponsibleGamings> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(
        0xFF1C1B20,
      ), // Background color from your code
      appBar: AppBar(
        backgroundColor: const Color(0xFF1C1B20),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            context.go('/home');
          },
        ),
        title: Text(
          "Responsible Gamings",
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Center(
        // Centers the content horizontally and vertically
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center, // Centers children inside the column
          children: [
            // Icon or Illustration
            Icon(
              Icons.analytics_outlined,
              size: 80,
              color: Colors.white.withValues(alpha: 0.2), // Subtle contrast
            ),

            SizedBox(height: 16),

            // Primary No Data Text
            Text(
              "No Data Available",
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w500,
                fontFamily: GoogleFonts.inter().fontFamily,
              ),
            ),

            SizedBox(height: 8),

            // Sub-text for context
            Text(
              "There are no gaming records to show right now.",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 14,
                fontFamily: GoogleFonts.inter().fontFamily,
              ),
            ),
          ],
        ),
      ),
    );
  }
}






