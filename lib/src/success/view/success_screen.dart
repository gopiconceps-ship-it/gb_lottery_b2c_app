import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gb_lottery/src/app/app_theme.dart';

class SuccessScreen extends StatelessWidget {
  const SuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: theme.context.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    /// Top spacing (Figma 102)
                    SizedBox(height: 102),

                    /// SUCCESS ICON
                    Image.asset(
                      "assets/images/auth/icon_check.png",
                      width: 211,
                      height: 230,
                      // colorFilter: const ColorFilter.mode(
                      //   theme.context.of(context).primaryColor,
                      //   BlendMode.srcIn,
                      // ),
                    ),

                    SizedBox(height: 43),

                    /// TITLE
                    SizedBox(
                      width: 141,
                      height: 27,
                      child: Text(
                        "Congratulations!",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: theme.context.of(context).textTheme.bodyLarge?.color,
                          fontSize: 18,
                          fontFamily: GoogleFonts.inter().fontFamily,
                          fontWeight: FontWeight.w700,
                          height: 1.97,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),

                    SizedBox(height: 20),

                    SizedBox(
                      width: 293,
                      child: Text(
                        "You have successfully completed the onboarding",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: theme.context.of(context).textTheme.bodySmall?.color,
                          fontSize: 14,
                          fontFamily: GoogleFonts.inter().fontFamily,
                          fontWeight: FontWeight.w500,
                          height: 1.43,
                        ),
                      ),
                    ),
                    SizedBox(height: 40),

                    /// CONTINUE BUTTON
                    GestureDetector(
                      onTap: () {
                        context.go("/home", extra: true);
                      },
                      child: SizedBox(
                        child: Container(
                          width: double.infinity,
                          height: 56,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                theme.context.of(context).primaryColor,
                                theme.context.of(context).primaryColor.withOpacity(0.8),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(9.58),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            "Continue",
                            textAlign: TextAlign.center,
                            style: GoogleFonts.roboto(
                              // Explicitly using Roboto
                              color: Colors.white,
                              fontSize: 16.77,
                              fontWeight: FontWeight.w600, // Semi-bold
                              height:
                                  1.43, // Crucial for vertical centering in the button
                            ),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}




