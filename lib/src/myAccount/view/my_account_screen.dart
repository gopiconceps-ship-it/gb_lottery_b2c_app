import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/app/route_names.dart';
import 'package:gb_lottery/src/common/services/services_locator.dart';
import 'package:gb_lottery/src/myAccount/bloc/my_account_bloc.dart';
import 'package:gb_lottery/src/wallet/bloc/wallet_bloc.dart';
import 'package:gb_lottery/src/myAccount/view/widget/bottom_change_avatar.dart';
import 'package:gb_lottery/src/myAccount/view/widget/bottom_edit_username.dart';
import 'package:gb_lottery/src/common/models/my_account_model.dart';
import 'package:gb_lottery/src/common/models/wallet_model.dart';
import 'package:gb_lottery/src/app/text_styles.dart';
import 'package:gb_lottery/src/app/app_theme.dart';
import 'package:gb_lottery/src/common/common.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../common/widgets/custom_success_snackbar.dart';
import '../../drawer_menu/view/drawer_menu.dart';

class MyAccountScreen extends StatelessWidget {
  final bool useScaffold;

  const MyAccountScreen({super.key, this.useScaffold = true});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) =>
              getIt<MyAccountBloc>()..add(const FetchAccountDetails()),
        ),
        BlocProvider.value(
          value: getIt<WalletBloc>()..add(const FetchWalletDetails()),
        ),
      ],
      child: BlocListener<MyAccountBloc, MyAccountState>(
        listener: (context, state) {
          // Only show snackbar if the status is explicitly 'updated'
          // AND we are not just initializing the app.
          if (state.status == MyAccountStatus.updated) {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                behavior: SnackBarBehavior.floating,
                content: CustomSuccessSnackbar(
                  message: "Username updated",
                  type: MessageType.success,
                ),
              ),
            );
          }
          if (state.status == MyAccountStatus.failure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                backgroundColor: Colors.red,
                behavior: SnackBarBehavior.floating,
                content: Text(
                  state.message,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            );
          }
        },
        child: BlocBuilder<MyAccountBloc, MyAccountState>(
          builder: (context, accountState) {
            return BlocBuilder<WalletBloc, WalletState>(
              builder: (context, walletState) {
                final body = _buildBody(context, accountState, walletState);

                if (!useScaffold) {
                  return body;
                }

                return PopScope(
                  canPop: false,
                  onPopInvokedWithResult: (didPop, result) {
                    if (didPop) return;
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/home');
                    }
                  },
                  child: Scaffold(
                    backgroundColor: theme.context
                        .of(context)
                        .scaffoldBackgroundColor,
                    drawer: const DrawerMenu(),
                    appBar: AppBar(
                      backgroundColor: theme.context
                          .of(context)
                          .scaffoldBackgroundColor,
                      elevation: 0,
                      leading: IconButton(
                        icon: Icon(
                          Icons.arrow_back,
                          color: theme.context
                              .of(context)
                              .textTheme
                              .bodyLarge
                              ?.color,
                        ),
                        onPressed: () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go('/home');
                          }
                        },
                      ),
                      title: Text(
                        "My Account",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontFamily: GoogleFonts.inter()
                              .fontFamily, // Fixed Font Family
                          fontWeight: FontWeight.w400,
                          height: 1.44, // Fixed Height
                          letterSpacing: -0.18, // Fixed Spacing
                        ),
                      ),
                    ),
                    body: body,
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    MyAccountState accountState,
    WalletState walletState,
  ) {
    final isLoading =
        accountState.status == MyAccountStatus.loading ||
        walletState.status == WalletStatus.loading;

    final content = SingleChildScrollView(
      child: Column(
        children: [
          _profileSection(context, accountState.account),
          SizedBox(height: 16),
          _walletSection(context, walletState.wallet),
          SizedBox(height: 16),
          _menuCard(
            context,
            "assets/images/myAccount/passbook_icon.png",
            "Passbook",
            "/passbook",
          ),
          SizedBox(height: 8),
          _menuCard(
            context,
            "assets/images/myAccount/leadingIcon.png",
            "KYC Verification",
            "/kyc_verify",
          ),
          SizedBox(height: 8),
          _customerCare(context),
          SizedBox(height: 8),
          _logout(context),
          SizedBox(height: 30),
        ],
      ),
    );

    return Stack(
      children: [
        useScaffold ? SafeArea(child: content) : content,
        if (isLoading)
          Container(
            color: Colors.black.withValues(alpha: 0.6),
            child: Center(
              child: CircularProgressIndicator(
                color: theme.context.of(context).primaryColor,
              ),
            ),
          ),
      ],
    );
  }

  Widget _profileSection(BuildContext context, MyAccountModel? account) {
    final username = account?.name ?? "JohnDoe";
    final phone = account?.phoneNumber ?? "+91 0000000000";
    final personImage =
        account?.avatarPath ?? "assets/images/myAccount/avatar_icons/a1.webp";

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      color: theme.context.of(context).cardColor,
      child: Row(
        children: [
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: theme.context
                    .of(context)
                    .dividerColor
                    .withOpacity(0.5),
                child: ClipOval(
                  child: Image.asset(
                    personImage,
                    width: 64,
                    height: 64,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Positioned(
                bottom: -8,
                child: GestureDetector(
                  onTap: () async {
                    await showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (_) => const BottomChangeAvatar(),
                    );
                    // TODO: Dispatch update event to Bloc
                  },
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: theme.context
                          .of(context)
                          .colorScheme
                          .tertiaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.edit,
                      size: 14,
                      color: theme.context
                          .of(context)
                          .textTheme
                          .bodyLarge
                          ?.color,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: theme.context.of(context).canvasColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          username,
                          style: TextStyle(
                            color: Color(0xFFFEFEFE),
                            fontSize: 14,
                            fontFamily: GoogleFonts.inter()
                                .fontFamily, // Matched to Profile Figma
                            fontWeight: FontWeight.w400,
                            height: 1.40,
                            letterSpacing: 0.07,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () async {
                          final newName = await showModalBottomSheet<String>(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (_) =>
                                BottomEditUsername(currentName: username),
                          );

                          if (newName != null && newName.isNotEmpty) {
                            if (context.mounted) {
                              context.read<MyAccountBloc>().add(
                                UpdateUsername(newName),
                              );
                            }
                          }
                        },
                        child: Container(
                          height: 28,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                theme.context.of(context).primaryColor,
                                theme.context
                                    .of(context)
                                    .primaryColor
                                    .withOpacity(0.8),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            "Edit",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontFamily:
                                  GoogleFonts.inter().fontFamily, // Fixed Font
                              fontWeight: FontWeight.w600,
                              height: 1.43, // Fixed Line Height
                              letterSpacing: 0.12, // Fixed Spacing
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  "+91 $phone",
                  style: TextStyle(
                    color: Color(0xFFFEFEFE),
                    fontSize: 12,
                    fontFamily: GoogleFonts.inter()
                        .fontFamily, // Matched to Profile Figma
                    fontWeight: FontWeight.w400,
                    height: 1.40,
                    letterSpacing: 0.06,
                  ),
                ),

                SizedBox(height: 8),

                Container(
                  height: 30,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: theme.context.of(context).canvasColor,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          "Referral Code: ${account?.referralCode ?? 'N/A'}",
                          style: TextStyle(
                            color: const Color(0xFFFEFEFE),
                            fontSize: 12,
                            fontFamily: GoogleFonts.inter().fontFamily,
                            fontWeight: FontWeight.w400,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),

                      const SizedBox(width: 6),

                      GestureDetector(
                        onTap: () async {
                          final code = account?.referralCode ?? '';
                          await Clipboard.setData(ClipboardData(text: code));

                          CustomSuccessSnackbar.show(
                            context,
                            "Referral code copied",
                            MessageType.success,
                          );
                        },
                        child: Icon(
                          Icons.copy_all,
                          size: 16,
                          color: theme.context.of(context).primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _walletSection(BuildContext context, WalletModel? wallet) {
    final balance = wallet?.totalBalance ?? 0.0;
    final deposit = wallet?.depositBalance ?? 0.0;
    final winnings = wallet?.winnings ?? 0.0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      color: theme.context.of(context).cardColor,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset(
            "assets/images/myAccount/wallet_image.webp",
            width: 64,
            height: 64,
          ),
          SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "TOTAL WALLET BALANCE",
                  style: TextStyles.dmSans14.copyWith(
                    color: theme.context.of(context).textTheme.bodySmall?.color,
                    letterSpacing: 1.12,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  "₹${balance.toStringAsFixed(2)}",
                  style: TextStyles.dmSans16SemiBold,
                ),
                SizedBox(height: 16),
                _walletRow(
                  context,
                  "DEPOSIT BALANCE",
                  "₹${deposit.toStringAsFixed(2)}",
                  "Add Money",
                  true,
                  "/AddMoneyPage",
                ),
                SizedBox(height: 20),
                _walletRow(
                  context,
                  "WINNINGS",
                  "₹${winnings.toStringAsFixed(2)}",
                  "Withdraw",
                  false,
                  "/withdrawPage",
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _walletRow(
    BuildContext context,
    String label,
    String amount,
    String button,
    bool fill,
    String route,
  ) {
    return InkWell(
      onTap: () {
        context.push(route);
      },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: theme.context
                        .of(context)
                        .textTheme
                        .bodySmall
                        ?.color, // Figma label-secondary
                    fontSize: 12,
                    fontFamily:
                        GoogleFonts.dmSans().fontFamily, // Labels use Inter
                    fontWeight: FontWeight.w400,
                    height: 1.40,
                    letterSpacing: 0.06,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  amount,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontFamily: GoogleFonts.dmSans().fontFamily,
                    fontWeight: FontWeight.w600,
                    height: 1.43,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () {
              if (button == "Withdraw") {
                context.pushNamed(RouteName.withdrawPage);
              } else if (button == "Add Money") {
                context.pushNamed(RouteName.AddMoneyPage);
              }
            },
            child: Container(
              width: 112,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: fill
                    ? LinearGradient(
                        colors: [
                          theme.context.of(context).primaryColor,
                          theme.context
                              .of(context)
                              .primaryColor
                              .withOpacity(0.8),
                        ],
                      )
                    : null,
                borderRadius: BorderRadius.circular(8),
                color: fill ? null : Colors.transparent,
                border: fill
                    ? null
                    : Border.all(
                        color: theme.context.of(context).primaryColor,
                        width: 1.5,
                      ),
              ),
              child: Text(
                button,
                style: TextStyles.dmSans14SemiBold.copyWith(
                  color: fill
                      ? Colors.white
                      : theme.context.of(context).primaryColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _menuCard(
    BuildContext context,
    String iconPath,
    String title,
    String route,
  ) {
    return InkWell(
      onTap: () => context.push(route),
      child: Container(
        width: double.infinity, // Adjust to 360 if you want a fixed width
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: theme.context.of(context).cardColor,
        ), // Figma Color
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image.asset(iconPath, width: 24, height: 24), // Figma Size
            SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontFamily: GoogleFonts.inter().fontFamily,
                  fontWeight: FontWeight.w400,
                  height: 1.43, // Fixed Line Height
                  letterSpacing: 0.14,
                ),
              ),
            ),
            Image.asset(
              "assets/images/myAccount/right_arrow_icon.png",
              width: 20, // Figma Size
              height: 20,
            ),
          ],
        ),
      ), 
    );
  }

  Widget _customerCare(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: theme.context.of(context).cardColor),
      child: Row(
        children: [
          Image.asset(
            "assets/images/myAccount/customer_care_icon.png",
            width: 24,
            height: 24,
          ),
          SizedBox(width: 12),

          Expanded(
            child: Text(
              "Customer Care",
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontFamily: GoogleFonts.inter().fontFamily,
                fontWeight: FontWeight.w400,
                height: 1.43,
                letterSpacing: 0.14,
              ),
            ),
          ),

          GestureDetector(onTap: _openSMS, child: _smallButton("Message")),

          SizedBox(width: 8),

          GestureDetector(onTap: _openCall, child: _smallButton("Call Us")),
        ],
      ),
    );
  }

  Widget _logout(BuildContext context) {
    return InkWell(
      onTap: () => _showLogoutDialog(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(color: theme.context.of(context).cardColor),
        child: Row(
          children: [
            Image.asset(
              "assets/images/myAccount/logout_Icon.png",
              width: 24,
              height: 24,
            ),
            SizedBox(width: 12),

            Expanded(
              child: Text(
                'Logout',
                style: TextStyle(
                  color: theme.context.of(context).colorScheme.error,
                  fontSize: 14,
                  fontFamily: GoogleFonts.inter().fontFamily,
                  fontWeight: FontWeight.w400,
                  height: 1.43,
                  letterSpacing: 0.14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: theme.context.of(context).cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: Text(
            "Logout",
            style: TextStyle(
              color: Colors.white,
              fontFamily: GoogleFonts.inter().fontFamily,
            ),
          ),
          content: Text(
            "Are you sure you want to logout?",
            style: TextStyle(
              color: Colors.white70,
              fontFamily: GoogleFonts.inter().fontFamily,
            ),
          ),
          actions: [
            /// CANCEL
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel", style: TextStyle(color: Colors.white54)),
            ),

            /// LOGOUT
            TextButton(
              onPressed: () async {
                final preferences = getIt<PreferencesRepository>();
                await preferences.removePreference(Constants.store.AUTH_TOKEN);
                await preferences.removePreference(Constants.store.USER_ID);

                if (context.mounted) {
                  Navigator.pop(context); // close dialog
                  context.go('/onboarding');
                }
              },
              child: Text(
                "Logout",
                style: TextStyle(
                  color: theme.context.of(context).colorScheme.error,
                  fontFamily: GoogleFonts.inter().fontFamily,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _smallButton(String text) {
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: AppTheme.theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      alignment: Alignment.center,
      child: Text(
        text,
        style: TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontFamily: GoogleFonts.inter().fontFamily,
          fontWeight: FontWeight.w600, // SemiBold feel
          height: 1.43,
          letterSpacing: 0.14,
        ),
      ),
    );
  }

  void _openSMS() async {
    final Uri smsUri = Uri(
      scheme: 'sms',
      path: '1234567890',
      queryParameters: {'body': 'Hello Support'},
    );

    if (await canLaunchUrl(smsUri)) {
      await launchUrl(smsUri);
    }
  }

  void _openCall() async {
    final Uri callUri = Uri(scheme: 'tel', path: '1234567890');

    if (await canLaunchUrl(callUri)) {
      await launchUrl(callUri);
    }
  }
}
