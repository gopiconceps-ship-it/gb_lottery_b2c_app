import 'package:gb_lottery/src/app/color_palette.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';

class WinnersSection extends StatelessWidget {
  const WinnersSection({super.key});

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double scale = (screenWidth / 375).clamp(0.9, 1.1);

    return Center(
      child: Container(
        width: 343 * scale,
        height: 216 * scale,
        decoration: ShapeDecoration(
          color: const Color(0xFF24232A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8 * scale),
          ),
        ),
        child: Column(
          children: [
            /// HEADER
            Align(
              alignment: Alignment.topCenter,
              child: Container(
                // width: 214 * scale,
                height: 40 * scale,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFCFB95D), Color(0xFFE595232)],
                  ),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(8),
                    topRight: Radius.circular(8),
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  'Yesterday Winners',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: ColorPalette.textPrimary,
                    fontSize: 12 * scale,
                    fontFamily: GoogleFonts.inter().fontFamily,
                    fontWeight: FontWeight.w600,
                    height: 1.83,
                  ),
                ),
              ),
            ),

            /// GRID
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 16 * scale,
                  vertical: 18 * scale,
                ),
                child: Row(
                  children: [
                    /// LEFT COLUMN
                    Column(
                      children: [
                        _buildWinnerTile(scale),
                         SizedBox(height: 15 * scale),
                        _buildWinnerTile(scale),
                         SizedBox(height: 15 * scale),
                        _buildWinnerTile(scale),
                      ],
                    ),

                    SizedBox(width: 25 * scale),

                    /// RIGHT COLUMN
                    Column(
                      children: [
                        _buildWinnerTile(scale),
                         SizedBox(height: 15 * scale),
                        _buildWinnerTile(scale),
                         SizedBox(height: 15 * scale),
                        _buildWinnerTile(scale),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWinnerTile(double scale) {
    return SizedBox(
      width: 134 * scale,
      height: 36 * scale,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          /// Avatar
          Container(
            width: 40 * scale,
            height: 40 * scale,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              image: const DecorationImage(
                image: AssetImage("assets/images/icons/kerala_lottry.webp"),
               fit: BoxFit.cover, // better than fill
              ),
            ),
            
          ),

          SizedBox(width: 6 * scale),

          /// TEXT
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start, 
              children: [
                _winnerInfoText('Player id : 125****', Colors.white, scale),
                SizedBox(height: 1 * scale),
                _winnerInfoText(
                  'Coimbatore',
                  const Color(0xFF9F9F9F),
                  scale,
                  showLocationIcon: true
                ),
                 SizedBox(height: 1 * scale),
                _winnerInfoText('₹40,000', Colors.white, scale),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _winnerInfoText(
  String label,
  Color color,
  double scale, {
  bool showLocationIcon = false,
}) {
  return SizedBox(
    height: 11 * scale,
    child: Row(
       crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (showLocationIcon) ...[
          Icon(
            Icons.location_on,
            size: 10 * scale,
            color: const Color(0xFF9F9F9F),
          ),
        ],
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: 10 * scale,
              fontFamily: GoogleFonts.dmSans().fontFamily,
              fontWeight: FontWeight.w500,
              height: 1.2,
              letterSpacing: -0.10,
            ),
          ),
        ),
      ],
    ),
  );
}
}

class HeaderTabPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()
      ..color = const Color(0xFF313038)
      ..style = PaintingStyle.fill;

    Path path = Path();
    path.moveTo(0, 0);
    path.lineTo(size.width, 0);
    path.quadraticBezierTo(
      size.width * 0.95,
      size.height * 0.1,
      size.width * 0.88,
      size.height * 0.8,
    );
    path.quadraticBezierTo(
      size.width * 0.85,
      size.height,
      size.width * 0.75,
      size.height,
    );
    path.lineTo(size.width * 0.25, size.height);
    path.quadraticBezierTo(
      size.width * 0.15,
      size.height,
      size.width * 0.12,
      size.height * 0.8,
    );
    path.quadraticBezierTo(size.width * 0.05, size.height * 0.1, 0, 0);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}