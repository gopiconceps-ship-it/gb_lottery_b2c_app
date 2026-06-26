import 'package:gb_lottery/src/app/route_names.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:gb_lottery/src/app/app_theme.dart';
import 'package:gb_lottery/src/common/widgets/wallet_button.dart';

class HomeHeaderSection extends StatefulWidget {
  const HomeHeaderSection({super.key});

  @override
  State<HomeHeaderSection> createState() => _HomeHeaderSectionState();
}

class _HomeHeaderSectionState extends State<HomeHeaderSection> {
  @override
  Widget build(BuildContext context) {
    const String userName = 'Userid-Name';

    return SliverAppBar(
      expandedHeight: 80,
      collapsedHeight: 80,
      pinned: true,
      elevation: 0,
      centerTitle: false,
      backgroundColor: const Color(
        0xFF1C1B20,
      ), // Exact background from your stack
      surfaceTintColor: Colors.transparent,
      automaticallyImplyLeading: false, // Using custom menu button
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.symmetric(horizontal: 16),
        title: SizedBox(
          height: 80,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 1. Menu Button
              Builder(
                builder: (context) {
                  return IconButton(
                    onPressed: () => Scaffold.of(context).openDrawer(),
                    icon: const Icon(
                      Icons.menu_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                    style: IconButton.styleFrom(padding: EdgeInsets.zero),
                  );
                },
              ),
              SizedBox(width: 8),

              // 2. Profile Avatar (Based on your "GB" Logo design)
              Container(
                width: 40,
                height: 40,
                decoration: ShapeDecoration(
                  color: Colors.white.withValues(alpha: 0.10),
                  shape: OvalBorder(
                    side: BorderSide(
                      width: 1,
                      color: Colors.white.withValues(alpha: 0.10),
                    ),
                  ),
                ),
                child: Center(
                  child: Text(
                    'GB',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontFamily:
                          GoogleFonts.ebGaramond().fontFamily, // Branding font
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 10),

              // 3. Welcome & User ID
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 9,
                        fontStyle: FontStyle.italic,
                        fontFamily: GoogleFonts.inter().fontFamily,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                    Text(
                      userName,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontFamily: GoogleFonts.inter().fontFamily,
                        fontWeight: FontWeight.w400,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              // 4. Your Exact Wallet Button
              WalletButton(
                onTap: () {
                  context.pushNamed(RouteName.wallet);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
