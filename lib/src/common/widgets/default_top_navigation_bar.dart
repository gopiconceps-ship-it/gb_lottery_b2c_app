import 'package:flutter_svg/svg.dart';
import 'package:gb_lottery/src/app/route_names.dart';
import 'package:gb_lottery/src/common/models/my_account_model.dart';
import 'package:gb_lottery/src/common/widgets/cart_badge_icon.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:gb_lottery/src/common/widgets/wallet_button.dart';
import 'package:gb_lottery/src/app/app_theme.dart';
import 'package:go_router/go_router.dart';

class DefaultTopNavigationBar extends StatelessWidget
    implements PreferredSizeWidget {
  final String title;
  final String? balance;
  final VoidCallback? onBackTap;
  final List<Widget>? actions;
  //final Color backgroundColor;
  final bool showBackButton;
  final bool showDrawerButton;
  final bool showwallet;
  final bool isWalletTouchable;
  final int notificationCount;
  final IconData? backButtonIcon;

  const DefaultTopNavigationBar({
    super.key,
    required this.title,
    this.balance,
    this.onBackTap,
    this.actions,
    //this.backgroundColor = Colors.transparent,
    this.showBackButton = true,
    this.showDrawerButton = false, // Default to false
    this.showwallet = true,
    this.isWalletTouchable = true, // Default to true
    this.notificationCount = 0,
    this.backButtonIcon = Icons.arrow_back,
  });

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    // final effectiveBgColor = Colors.transparent  == Colors.transparent
    //     ? theme.context.of(context).appBarTheme.backgroundColor
    //     : Colors.transparent ;

    final w = MediaQuery.of(context).size.width;
    final scale = w / 375;
    double s(double v) => v * scale;

    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleSpacing: 0,
      automaticallyImplyLeading: false,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,

      // --- LEADING SECTION (Drawer vs Back Button) ---
      leading: showDrawerButton
          ? Builder(
              builder: (context) => IconButton(
                icon: const Icon(
                  Icons.menu_rounded,
                  color: Colors.white,
                  size: 24,
                ),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
            )
          : showBackButton
          ? Padding(
              padding: const EdgeInsets.only(left: 8),
              child: IconButton(
                icon: Icon(
                  backButtonIcon,
                  color: Colors.white,
                  size: backButtonIcon == Icons.arrow_back_ios ? 20 : 24,
                ),
                onPressed: () {
                  if (onBackTap != null) {
                    onBackTap!();
                  } else if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/home');
                  }
                },
              ),
            )
          : null,

      // --- TITLE SECTION ---
      title: Padding(
        padding: EdgeInsets.only(
          left: (showBackButton || showDrawerButton) ? 0 : 16,
        ),
        child: Text(
          title,
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontFamily: GoogleFonts.inter().fontFamily,
            fontWeight: FontWeight.w400,
            letterSpacing: -0.18,
          ),
        ),
      ),

      // --- ACTIONS SECTION ---
      actions: [
  // 1. Wallet
  if (showwallet)
    Center(
      child: WalletButton(
        balance: balance,
        onTap: isWalletTouchable
            ? () => context.pushNamed(RouteName.wallet)
            : null,
      ),
    ),
  SizedBox(width: s(10)),

  // 2. Custom actions (delete icon)
  if (actions != null) ...actions!,
 if (actions == null)
  Container(
    width: s(30),
  //  color: Colors.red,
    child: const CartBadgeIcon(),
  ),

  // 3. Notification last
  Stack(
    alignment: Alignment.center,
    children: [
      IconButton(
        icon: const Icon(Icons.notifications_rounded, color: Colors.white, size: 24),
        onPressed: () => context.pushNamed(RouteName.notifications),
      ),
      if (notificationCount > 0)
        Positioned(
          right: 8,
          top: 10,
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: Colors.red,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.transparent, width: 1.5),
            ),
            constraints: const BoxConstraints(minWidth: 14, minHeight: 14),
            child: Text(
              '$notificationCount',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 8,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
    ],
  ),

  const SizedBox(width: 8),
],
    );
  }
}

class DefaultTopNavigationBar1 extends StatelessWidget {
  final String title;
  final String? balance;
  final VoidCallback? onBackTap;
  final List<Widget>? actions;
  final bool showBackButton;
  final bool showDrawerButton;
  final bool showwallet;
  final bool isWalletTouchable;
  final int notificationCount;
  final IconData? backButtonIcon;
  final bool isScrolled;
  final Color? backgroundColor;
  final MyAccountModel? account;

  const DefaultTopNavigationBar1({
    super.key,
    required this.title,
    this.balance,
    this.onBackTap,
    this.actions,
    this.showBackButton = true,
    this.showDrawerButton = false,
    this.showwallet = true,
    this.isWalletTouchable = true,
    this.notificationCount = 0,
    this.backButtonIcon = Icons.arrow_back,
    this.isScrolled = false,
    this.backgroundColor,
    this.account,
  });

  @override
  Widget build(BuildContext context) {
    final uid = account?.uid ?? "";
    final name = account?.name ?? "";
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      color: isScrolled
          ? (backgroundColor ?? const Color(0xFF1C1B20))
          : Colors.transparent,
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedOpacity(
              opacity: isScrolled ? 0.0 : 1.0,
              duration: const Duration(milliseconds: 300),
              child: Image.asset(
                "assets/images/home/app_bar_backround.webp",
                fit: BoxFit.fitWidth,
              ),
            ),
          ),

          SafeArea(
            bottom: false,
            child: SizedBox(
              height: 85,
              child: Row(
                children: [
                  if (showDrawerButton)
                    Builder(
                      builder: (context) => IconButton(
                        icon: const Icon(
                          Icons.menu_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                        onPressed: () => Scaffold.of(context).openDrawer(),
                      ),
                    )
                  else if (showBackButton)
                    IconButton(
                      icon: Icon(backButtonIcon, color: Colors.white),
                      onPressed: () {
                        if (onBackTap != null) {
                          onBackTap!();
                        } else if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go('/home');
                        }
                      },
                    ),

                  /// Title / Welcome
                  if (title.isNotEmpty)
                    Text(
                      title,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontFamily: GoogleFonts.inter().fontFamily,
                      ),
                    )
                  else
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Welcome",
                          style: GoogleFonts.dmSans(
                            color: Colors.white70,
                            fontSize: 9,
                            fontWeight: FontWeight.w300,
                            fontStyle: FontStyle.italic,
                            letterSpacing: 0,
                          ),
                        ),
                        Text(
                          name,
                          style: GoogleFonts.dmSans(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w400,
                            letterSpacing: 0,
                          ),
                        ),
                      ],
                    ),

                  const Spacer(),

                  if (showwallet)
                    Center(
                      child: WalletButton(
                        balance: balance,

                        onTap: isWalletTouchable
                            ? () => context.pushNamed(RouteName.wallet)
                            : null,
                      ),
                    ),

                  // Notification Stack
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.notifications_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                        onPressed: () {
                          context.pushNamed(RouteName.notifications);
                        },
                      ),
                      if (notificationCount > 0)
                        Positioned(
                          right: 8,
                          top: 10,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.transparent,
                                width: 1.5,
                              ),
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 14,
                              minHeight: 14,
                            ),
                            child: Text(
                              '$notificationCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 8,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}