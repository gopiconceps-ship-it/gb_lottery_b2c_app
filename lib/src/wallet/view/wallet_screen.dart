import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/common/services/services_locator.dart';
import 'package:gb_lottery/src/common/widgets/default_top_navigation_bar.dart';
import 'package:gb_lottery/src/wallet/bloc/wallet_bloc.dart';
import 'package:go_router/go_router.dart' show GoRouterHelper;
import 'package:gb_lottery/src/common/models/wallet_model.dart';
import 'package:gb_lottery/src/app/app_theme.dart';
import '../../drawer_menu/view/drawer_menu.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  
  static const platform = MethodChannel('secure_screen');

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      enableSecure();
    });
  }

  Future<void> enableSecure() async {
    try {
      await platform.invokeMethod('enableSecure');
    } catch (e) {
      debugPrint("Enable secure failed: $e");
    }
  }

  Future<void> disableSecure() async {
    try {
      await platform.invokeMethod('disableSecure');
    } catch (e) {
      debugPrint("Disable secure failed: $e");
    }
  }

  @override
  void dispose() {
    disableSecure();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<WalletBloc>()..add(const FetchWalletDetails()),
      child: PopScope(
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
          backgroundColor: theme.context.of(context).scaffoldBackgroundColor,
          drawer: const DrawerMenu(),
          appBar: DefaultTopNavigationBar(
            title: 'My Wallet',
            showwallet: true,
            onBackTap: () => context.pop(),
            isWalletTouchable: false,
            actions: [],
          ),
          body: BlocBuilder<WalletBloc, WalletState>(
            builder: (context, state) {
              if (state.status == WalletStatus.loading) {
                return Center(
                  child: CircularProgressIndicator(color: theme.context.of(context).primaryColor),
                );
              }

              final wallet = state.wallet;
              final passbookIcon = "assets/images/myAccount/passbook_icon.png";
              final kycVerifyIcon = "assets/images/myAccount/leadingIcon.png";

              return SafeArea(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _walletSection(context, wallet),
                      const SizedBox(height: 16),
                      _menuCard(context, passbookIcon, "Passbook", "/passbook"),
                      const SizedBox(height: 8),
                      _menuCard(
                        context,
                        kycVerifyIcon,
                        "KYC Verification",
                        "/kyc_verify",
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  // WALLET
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
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "TOTAL WALLET BALANCE",
                  style: TextStyle(
                    color: theme.context.of(context).textTheme.bodySmall?.color,
                    fontSize: 14,
                    letterSpacing: 1.12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "₹${balance.toStringAsFixed(2)}",
                  style: TextStyle(
                    color: theme.context.of(context).textTheme.bodyLarge?.color,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                  _walletRow(
                    context,
                    "DEPOSIT BALANCE",
                    "₹${deposit.toStringAsFixed(2)}",
                    "Add Money",
                    true,
                    "/AddMoneyPage",
                  ),
                const SizedBox(height: 20),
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
                        color: theme.context.of(context).textTheme.bodySmall?.color,
                        fontSize: 12,
                        letterSpacing: 0.96,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      amount,
                      style: TextStyle(
                        color: theme.context.of(context).textTheme.bodyLarge?.color,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 112,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: fill
                      ? LinearGradient(
                          colors: [
                            theme.context.of(context).primaryColor,
                            theme.context.of(context).primaryColor.withOpacity(0.8),
                          ],
                        )
                      : null,
                  borderRadius: BorderRadius.circular(8),
                  border: fill
                      ? null
                      : Border.all(color: theme.context.of(context).primaryColor, width: 1.5),
                ),
                child: Text(
                  button,
                  style: TextStyle(
                    color: fill
                        ? Colors.white
                        : theme.context.of(context).primaryColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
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
    final rightArrowIcon = "assets/images/myAccount/right_arrow_icon.png";
    return InkWell(
      onTap: () {
        context.push(route);
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        color: theme.context.of(context).cardColor,
        child: Row(
          children: [
            Image.asset(iconPath, width: 22, height: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(color: theme.context.of(context).textTheme.bodyLarge?.color, fontSize: 14),
              ),
            ),
            Image.asset(rightArrowIcon, width: 16, height: 16),
          ],
        ),
      ),
    );
  }
}