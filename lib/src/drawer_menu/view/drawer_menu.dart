import 'package:flutter/material.dart';
import 'package:gb_lottery/src/common/models/my_account_model.dart';
import 'package:gb_lottery/src/myAccount/repo/my_account_repository.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:gb_lottery/src/app/app_theme.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:gb_lottery/src/common/common.dart';
import 'package:gb_lottery/src/common/services/services_locator.dart';
import 'package:gb_lottery/src/common/services/update_service.dart';
import 'package:gb_lottery/src/common/widgets/update_dialog.dart';

class DrawerMenu extends StatefulWidget {
  const DrawerMenu({super.key});

  @override
  State<DrawerMenu> createState() => _DrawerMenuState();
}

class _DrawerMenuState extends State<DrawerMenu> {
  // image paths
  final String person_image = "assets/images/menu_drawer/A.webp";
  final String personIcon = "assets/images/menu_drawer/person_icon.png";
  final String referIcon = "assets/images/menu_drawer/refer_icon.png";
  final String premiumIcon = "assets/images/menu_drawer/premium_icon.png";
  final String walletIcon = "assets/images/menu_drawer/wallet_menu_icon.png";
  final String leaderBoardIcon =
      "assets/images/menu_drawer/leader_board_icon.png";
  final String gameHistoryIcon =
      "assets/images/menu_drawer/game_history_icon.png";
  final String supportChatIcon =
      "assets/images/menu_drawer/support_chat_icon.png";
  final String suggestionIcon = "assets/images/menu_drawer/suggestion_icon.png";
  final String termsIcon = "assets/images/menu_drawer/terms_icon.png";
  final String privacyIcon = "assets/images/menu_drawer/privacy_icon.png";
  final String responsibleIcon =
      "assets/images/menu_drawer/responsible_icon.png";
  final String logout_icon = "assets/images/menu_drawer/logout_Icon.png";
  final String cross_icon = "assets/images/menu_drawer/cross.png";
  final String right_icon = "assets/images/menu_drawer/right.png";

  String _appVersion = "1.0.0";
  String _updateStatus = "App is up to date";
  bool _isCheckingUpdate = false;
  MyAccountModel? _account;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAppVersion();
    _loadAccount();
  }

  Future<void> _loadAppVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    if (mounted) {
      setState(() {
        _appVersion = packageInfo.version;
      });
    }

    // Check for update status silently
    final updateService = getIt<UpdateService>();
    final updateInfo = await updateService.checkForUpdate();
    if (mounted && updateInfo != null) {
      setState(() {
        _updateStatus = "Update Available";
      });
    }
  }

  Future<void> _loadAccount() async {
    try {
      final repo = getIt<MyAccountRepository>();

      final data = await repo.getAccountDetails();

      if (mounted) {
        setState(() {
          _account = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Account Load Error: $e");

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _handleUpdateCheck() async {
    if (_isCheckingUpdate) return;

    setState(() => _isCheckingUpdate = true);

    final updateService = getIt<UpdateService>();
    final updateInfo = await updateService.checkForUpdate();

    if (mounted) {
      setState(() => _isCheckingUpdate = false);
      if (updateInfo != null) {
        showDialog(
          context: context,
          barrierDismissible: !updateInfo.isMandatory,
          builder: (context) => UpdateDialog(updateInfo: updateInfo),
        );
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("App is up to date")));
      }
    }
  }

  /// Returns a responsive drawer width based on screen size
  double _drawerWidth(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    const figmaWidth = 360;
    const figmaDrawerWidth = 270;

    final scale = screenWidth / figmaWidth;
    double width = figmaDrawerWidth * scale;

    // Optional limits (recommended)
    if (width < 260) width = 260; // minimum
    if (width > 360) width = 360; // maximum

    return width;
  }

  @override
  Widget build(BuildContext context) {
    final drawerWidth = _drawerWidth(context);
    return SafeArea(
      child: Drawer(
        width: drawerWidth, // ← KEY FIX: explicit responsive width
        backgroundColor: theme.context.of(context).scaffoldBackgroundColor,
        elevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        child: Column(
          children: [
            /// HEADER
            _buildHeader(context),

            /// MENU LIST
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _buildMenuItem(
                    context,
                    personIcon,
                    "My Account",
                    route: "/myAccount",
                  ),
                  _buildMenuItem(
                    context,
                    referIcon,
                    "Refer & Earn",
                    route: "/referAndEarn",
                  ),
                  _buildMenuItem(
                    context,
                    premiumIcon,
                    "Premium Membership",
                    route: "/premium_membership",
                  ),
                  _buildMenuItem(
                    context,
                    walletIcon,
                    "Wallet",
                    route: "/wallet",
                  ),
                  _buildMenuItem(
                    context,
                    leaderBoardIcon,
                    "Leaderboard",
                    route: "/leaderboard",
                  ),
                  _buildMenuItem(
                    context,
                    gameHistoryIcon,
                    "Game History",
                    route: "/gameHistory",
                  ),
                  _buildMenuItem(
                    context,
                    supportChatIcon,
                    "Support Chat",
                    route: "/chat",
                  ),
                  _buildMenuItem(
                    context,
                    suggestionIcon,
                    "Suggestion Box",
                    route: "/suggestion",
                  ),
                  _buildMenuItem(
                    context,
                    termsIcon,
                    "Terms & Conditions",
                    route: "/terms_conditions",
                  ),
                  _buildMenuItem(
                    context,
                    privacyIcon,
                    "Privacy",
                    route: "/privacy_policy",
                  ),
                  _buildMenuItem(
                    context,
                    privacyIcon,
                    "My Cart",
                    route: "/mycart",
                  ),
                  _buildMenuItem(
                    context,
                    responsibleIcon,
                    "Responsible Gaming",
                    route: "/responsible_gamings",
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  /// VERSION TEXT
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "App version $_appVersion",
                        style: GoogleFonts.archivo(
                          color: theme.context.of(context).hintColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          height: 1.4,
                          letterSpacing: 0.06,
                        ),
                      ),
                      Text(
                        _updateStatus,
                        style: GoogleFonts.archivo(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          height: 1.4,
                          letterSpacing: 0.07,
                        ),
                      ),
                    ],
                  ),

                  /// UPDATE BUTTON
                  SizedBox(
                    height: 36,
                    child: OutlinedButton(
                      onPressed: _handleUpdateCheck,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        side: const BorderSide(color: Colors.white, width: 1.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        "Update App",
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          height: 1.43,
                          letterSpacing: 0.14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            /// FOOTER
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    // Use MediaQuery to get the screen width
    final double screenWidth = MediaQuery.of(context).size.width;

    return Container(
      width: screenWidth, // Fills the screen width instead of a fixed 270
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: theme.context.of(context).scaffoldBackgroundColor,
      ),
      child: Row(
        children: [
          /// PROFILE IMAGE (Maintains fixed 48x48)
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: Color(0xFFC4C4C4),
              shape: BoxShape.circle,
            ),
            child: ClipOval(
              child: Image.asset(person_image, fit: BoxFit.cover),
            ),
          ),

          SizedBox(width: 16), // Standard Figma gutter
          /// NAME + PHONE (Flexible area)
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _isLoading ? "Loading..." : (_account?.name ?? "Username"),
                  maxLines: 1,
                  overflow: TextOverflow
                      .ellipsis, // Prevents breaking on small screens
                  style: GoogleFonts.archivo(
                    color: theme.context.of(context).textTheme.bodyLarge?.color,
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    height: 1.40,
                    letterSpacing: 0.07,
                  ),
                ),
                Text(
                  _isLoading
                      ? "Loading..."
                      : (_account?.phoneNumber != null &&
                                _account!.phoneNumber.isNotEmpty
                            ? "+91 ${_account!.phoneNumber}"
                            : "+91- 99988776655"),
                  style: GoogleFonts.archivo(
                    color: theme.context.of(context).textTheme.bodyLarge?.color,
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    height: 1.40,
                    letterSpacing: 0.06,
                  ),
                ),
              ],
            ),
          ),

          /// CLOSE BUTTON (Pinned to the right)
          /// CLOSE BUTTON (Pinned to the right)
          // Padding(
          //   padding: const EdgeInsets.only(left: 8.0),
          //   child: GestureDetector(
          //     onTap: () {
          //       // This is the command that closes the Drawer
          //       Navigator.pop(context);
          //     },
          //     child: SizedBox(
          //       width: 16,
          //       height: 16,
          //       child: Image.asset(cross_icon, fit: BoxFit.contain),
          //     ),
          //   ),
          // ),
          Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: GestureDetector(
              onTap: () {
                Navigator.pop(context);
              },
              child: SizedBox(
                width: 16,
                height: 16,
                child: Image.asset(cross_icon, fit: BoxFit.contain),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// MENU ITEM
  Widget _buildMenuItem(
    BuildContext context,
    String iconPath,
    String title, {
    bool hasGlow = false,
    String? route,
  }) {
    return Material(
      color: theme.context.of(context).cardColor, // ✅ background added
      child: InkWell(
        onTap: () {
          Navigator.pop(context);
          if (route != null) context.push(route);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: SizedBox(
            height: 48,
            child: Row(
              children: [
                /// ICON
                Container(
                  width: 24,
                  height: 24,
                  decoration: hasGlow
                      ? BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.amber.withOpacity(0.25),
                              blurRadius: 8,
                            ),
                          ],
                        )
                      : null,
                  child: Image.asset(iconPath),
                ),

                SizedBox(width: 12),

                /// TITLE
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 14,
                      height: 1.43,
                      letterSpacing: 0.14,
                    ),
                  ),
                ),

                /// ARROW
                SizedBox(
                  width: 20,
                  height: 20,
                  child: Image.asset(
                    right_icon, // ✅ Pass your new image path here
                    fit: BoxFit.contain, // Ensures the image isn't stretched
                    // color: Colors.white38, // Optional: Colorize the image to match the old icon
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      // Match Figma: width 270 (if responsive width allows) and padding 12
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: theme.context.of(context).cardColor),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// LOGOUT SECTION
          /// LOGOUT
          InkWell(
            onTap: () => _showLogoutDialog(context), // Trigger the dialog here
            child: Row(
              children: [
                Image.asset(logout_icon, width: 24, height: 24),
                SizedBox(width: 12),
                Text(
                  "Logout",
                  style: GoogleFonts.inter(
                    color: theme.context.of(context).colorScheme.error,
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    height: 1.43,
                    letterSpacing: 0.14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: theme.context
              .of(context)
              .cardColor, // Matches your drawer color
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: Text("Logout", style: GoogleFonts.inter(color: Colors.white)),
          content: Text(
            "Are you sure you want to logout?",
            style: GoogleFonts.inter(color: Colors.white70),
          ),
          actions: [
            /// CANCEL BUTTON
            TextButton(
              onPressed: () => Navigator.pop(context), // Closes the dialog
              child: const Text(
                "Cancel",
                style: TextStyle(color: Colors.white54, fontSize: 14),
              ),
            ),

            /// LOGOUT BUTTON
            TextButton(
              onPressed: () async {
                final preferences = getIt<PreferencesRepository>();
                await preferences.removePreference(Constants.store.AUTH_TOKEN);
                await preferences.removePreference(Constants.store.USER_ID);

                if (context.mounted) {
                  Navigator.pop(context); // Close dialog
                  context.go('/onboarding');
                }
              },
              child: Text(
                "Logout",
                style: GoogleFonts.inter(
                  color: theme.context
                      .of(context)
                      .colorScheme
                      .error /* container-error */,
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  height: 1.43,
                  letterSpacing: 0.14,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
