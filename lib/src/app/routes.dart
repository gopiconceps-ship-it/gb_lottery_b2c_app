import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/add_money/view/add_money_page.dart';
import 'package:gb_lottery/src/category/view/category_view.dart';
import 'package:gb_lottery/src/common/models/lottery_game_model.dart';
import 'package:gb_lottery/src/common/models/lottery_model.dart';
import 'package:gb_lottery/src/common/services/network_navigator_observe.dart';
import 'package:gb_lottery/src/game_history/view/game_history_screen.dart';
import 'package:gb_lottery/src/kyc_verification/view/kyc_verification.dart';
import 'package:gb_lottery/src/leader_board/bloc/leaderboard_bloc.dart';
import 'package:gb_lottery/src/leader_board/bloc/leaderboard_event.dart';
import 'package:gb_lottery/src/leader_board/repo/leaderboard_repository.dart';
import 'package:gb_lottery/src/leader_board/view/leaderboard_multigame_page.dart';
import 'package:gb_lottery/src/lottery/bloc/lottery_bloc.dart';
import 'package:gb_lottery/src/lottery_games/bloc/games/lottery_games_bloc.dart';
import 'package:gb_lottery/src/lottery_games/bloc/selection/lottery_selection_bloc.dart';
import 'package:gb_lottery/src/lottery_games/view/lottery_games_page.dart';
import 'package:gb_lottery/src/myCart_Screen/model/lottery_cart_item_model.dart';
import 'package:gb_lottery/src/myCart_Screen/view/myCart_screen.dart';
import 'package:gb_lottery/src/notification/view/notification_page.dart';
import 'package:gb_lottery/src/passbook/view/passbook_screen.dart';
import 'package:gb_lottery/src/payement_mode/view/payment_mode_page.dart';
import 'package:gb_lottery/src/app/route_names.dart';
import 'package:gb_lottery/src/common/widgets/splashscreen.dart';
import 'package:gb_lottery/src/home/view/home_view.dart';
import 'package:gb_lottery/src/myAccount/view/my_account_screen.dart';
import 'package:gb_lottery/src/lottery/view/lottery_home.dart';
import 'package:gb_lottery/src/onboarding/view/onboarding_view.dart';
import 'package:gb_lottery/src/premium_membership/view/premium_membership_screen.dart';
import 'package:gb_lottery/src/privacy/view/privacy_screen.dart';
import 'package:gb_lottery/src/refer_earn_screen/view/refer_earn_screen.dart';
import 'package:gb_lottery/src/responsible_gamings/view/responsible_gamings.dart';
import 'package:gb_lottery/src/terms_conditions/view/terms_conditions_screen.dart';
import 'package:gb_lottery/src/wallet_link/view/transaction_status_page.dart';
import 'package:gb_lottery/src/wallet_link/view/wallet_linking_otp_page.dart';
import 'package:gb_lottery/src/wallet_link/view/wallet_linking_page.dart';
import 'package:gb_lottery/src/register/view/register_screen.dart';
import 'package:gb_lottery/src/success/view/success_screen.dart';
import 'package:gb_lottery/src/suggestion/view/suggestion_box_screen.dart';
import 'package:gb_lottery/src/suggestion/view/suggestion_success_screen.dart';
import 'package:gb_lottery/src/supportchat/view/support_chat_screen.dart';
import 'package:gb_lottery/src/wallet/view/wallet_screen.dart';
import 'package:gb_lottery/src/withdraw/view/withdraw_page.dart';
import 'package:gb_lottery/src/withdraw/view/widgets/withdraw_successful_page.dart';
import 'package:go_router/go_router.dart';
import 'package:gb_lottery/src/common/common.dart';
import 'package:gb_lottery/src/common/services/services_locator.dart';
import '../login/view/login_screen.dart';
import '../otp/view/otp_screen.dart';

class Routes {
  // Singleton instance
  static final Routes _instance = Routes._internal();
  factory Routes() => _instance;
  Routes._internal();

  // Single observer — covers all routes
  static final NetworkNavigatorObserver? _networkObserver =
      kIsWeb ? null : NetworkNavigatorObserver();

  static void restoreInternet(BuildContext context) {
    if (kIsWeb) return;
    _networkObserver?.onInternetRestored(context);
  }

  late final GoRouter router = GoRouter(
    observers: [
      if (_networkObserver != null) _networkObserver!,
    ],
    initialLocation: "/",
    redirect: (context, state) {
      final prefRepo = getIt<PreferencesRepository>();
      final token =
          prefRepo.getPreference(Constants.store.AUTH_TOKEN) as String?;
      final bool isLoggedIn = token != null && token.isNotEmpty;

      final publicRoutes = ['/', '/login', '/register', '/otp', '/onboarding'];
      final bool isGoingToPublicRoute =
          publicRoutes.contains(state.matchedLocation);

      if (!isLoggedIn && !isGoingToPublicRoute) {
        return '/onboarding';
      }

      if (isLoggedIn &&
          (state.matchedLocation == '/login' ||
              state.matchedLocation == '/onboarding')) {
        return '/home';
      }

      return null;
    },
    routes: [
      /// Splash
      GoRoute(
        name: RouteName.splashscreen,
        path: "/",
        builder: (context, state) => const SplashScreen(),
      ),

      /// OnBoarding
      GoRoute(
        name: RouteName.onboarding,
        path: "/onboarding",
        builder: (context, state) => const OnboardingView(),
      ),

      /// Login
      GoRoute(
        name: RouteName.login,
        path: "/login",
        builder: (context, state) => const LoginScreen(),
      ),

      /// OTP
      GoRoute(
        name: RouteName.otp,
        path: "/otp",
        builder: (context, state) => const OtpScreen(mobile: ''),
      ),

      /// Register
      GoRoute(
        name: RouteName.register,
        path: "/register",
        builder: (context, state) => const RegisterScreen(),
      ),

      /// Login Success
      GoRoute(
        name: RouteName.success,
        path: "/success",
        builder: (context, state) => const SuccessScreen(),
      ),

      /// Home
      GoRoute(
        name: RouteName.home,
        path: "/home",
        builder: (context, state) {
          final extra = state.extra;
          bool showPopup = false;
          List<String>? images;

          if (extra is bool) {
            showPopup = extra;
          } else if (extra is Map<String, dynamic>) {
            showPopup = extra['showPopup'] as bool? ?? false;
            images = (extra['images'] as List?)
                ?.map((e) => e.toString())
                .toList();
          }
          return HomeView(showSuccessPopup: showPopup, successImages: images);
        },
      ),

      /// My Account
      GoRoute(
        name: RouteName.myAccount,
        path: "/myAccount",
        builder: (context, state) => MyAccountScreen(),
      ),

      /// Wallet
      GoRoute(
        name: RouteName.wallet,
        path: "/wallet",
        builder: (context, state) => WalletScreen(),
      ),

      /// My Cart
      GoRoute(
        name: RouteName.mycart,
        path: "/myCart",
        builder: (context, state) => MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => getIt<LotterySelectionBloc>()),
          ],
          child: const MycartScreen(),
        ),
      ),

      /// KYC Verification
      GoRoute(
        name: RouteName.kyc_verify,
        path: "/kyc_verify",
        builder: (context, state) => KycVerification(),
      ),

      /// Support Chat
      GoRoute(
        name: RouteName.chat,
        path: "/chat",
        builder: (context, state) => SupportChatScreen(),
      ),

      /// Suggestion Box
      GoRoute(
        name: RouteName.suggestion,
        path: "/suggestion",
        builder: (context, state) => SuggestionBoxScreen(),
      ),

      /// Suggestion Box Success
      GoRoute(
        name: RouteName.suggestion_success,
        path: "/suggestion_success",
        builder: (context, state) => SuggestionSuccessScreen(),
      ),

      /// Lottery Home
      GoRoute(
        name: RouteName.lotteryhome,
        path: "/lotteryhome",
        builder: (context, state) => LotteryHome(),
      ),

      /// Lottery Game
      GoRoute(
        name: RouteName.lotterygame,
        path: "/lotterygame",
        builder: (context, state) {
          LotteryModel? initialLottery;
          String? categoryFilter;
          String? initialGameId;
          SelectedLotteryNumber? editingItem;
          int? editingIndex;

          if (state.extra is LotteryModel) {
            initialLottery = state.extra as LotteryModel;
          } else if (state.extra is Map<String, dynamic>) {
            final map = state.extra as Map<String, dynamic>;

            final rawLottery = map['lottery'];
            if (rawLottery is LotteryModel) {
              initialLottery = rawLottery;
            } else if (rawLottery is Map<String, dynamic>) {
              initialLottery = LotteryModel.fromJson(rawLottery);
            }

            categoryFilter = map['categoryFilter']?.toString();

            final selectedGame = map['game'] ?? map['selectedGame'];
            if (selectedGame is LotteryGameModel) {
              initialGameId = selectedGame.id;
            } else if (selectedGame is Map<String, dynamic>) {
              initialGameId = selectedGame['id']?.toString();
            } else if (selectedGame is String) {
              initialGameId = selectedGame;
            }

            editingItem = map['editingItem'] as SelectedLotteryNumber?;
            editingIndex = map['editingIndex'] as int?;
          }

          return MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (context) =>
                    getIt<LotteryBloc>()..add(FetchLotteries()),
              ),
              BlocProvider(create: (context) => getIt<LotteryGamesBloc>()),
              BlocProvider(
                create: (context) {
                  final bloc = getIt<LotterySelectionBloc>();
                  if (editingItem != null &&
                      editingIndex != null &&
                      initialLottery != null) {
                    bloc.add(LoadSelectionFromCart(
                      item: editingItem!,
                      index: editingIndex!,
                      lottery: initialLottery!,
                    ));
                  }
                  return bloc;
                },
              ),
            ],
            child: LotteryGamesPage(
              initialLottery: initialLottery,
              categoryFilter: categoryFilter,
              initialGameId: initialGameId,
              editingItem: editingItem,
              editingIndex: editingIndex,
            ),
          );
        },
      ),

      /// Withdraw
      GoRoute(
        name: RouteName.withdrawPage,
        path: "/withdrawPage",
        builder: (context, state) => WithdrawPage(),
      ),

      /// Withdraw Successful
      GoRoute(
        name: RouteName.withdrawSuccessful,
        path: "/withdrawSuccessful",
        builder: (context, state) => const WithdrawSuccessfulPage(),
      ),

      /// Add Money
      GoRoute(
        name: RouteName.AddMoneyPage,
        path: "/AddMoneyPage",
        builder: (context, state) => AddMoneyPage(),
      ),

      /// Payment Mode
      GoRoute(
        name: RouteName.paymentModePage,
        path: '/paymentModePage',
        builder: (context, state) {
          final isWalletLinked = state.extra as bool? ?? false;
          return PaymentModePage(isWalletLinked: isWalletLinked);
        },
      ),

      /// Wallet Linking
      GoRoute(
        name: RouteName.walletLinkingPage,
        path: "/walletLinkingPage",
        builder: (context, state) => WalletLinkingPage(),
      ),

      /// Wallet OTP
      GoRoute(
        name: RouteName.walletOtpSent,
        path: "/walletOtpSent",
        builder: (context, state) => const WalletLinkingOtpPage(),
      ),

      /// Game History
      GoRoute(
        name: RouteName.gameHistory,
        path: "/gameHistory",
        builder: (context, state) => const GameHistoryScreen(),
      ),

      /// Terms & Conditions
      GoRoute(
        name: RouteName.termsConditions,
        path: "/terms_conditions",
        builder: (context, state) => const TermsConditionsScreen(),
      ),

      /// Privacy Policy
      GoRoute(
        name: RouteName.privacyPolicy,
        path: "/privacy_policy",
        builder: (context, state) => const PrivacyScreen(),
      ),

      /// Responsible Gaming
      GoRoute(
        name: RouteName.responsibleGamings,
        path: "/responsible_gamings",
        builder: (context, state) => const ResponsibleGamings(),
      ),

      /// Premium Membership
      GoRoute(
        name: RouteName.premium_membership,
        path: "/premium_membership",
        builder: (context, state) => const PremiumMembershipScreen(),
      ),

      /// Transaction Processing
      GoRoute(
        name: RouteName.walletLinkingProcessing,
        path: "/walletLinkingProcessing",
        builder: (context, state) => const TransactionStatusPage(
          title: 'Payment Transaction in Progress',
          subtitle: 'Do not Press back or refresh',
          assetGif: 'assets/gifs/blue_loader.gif',
          isPending: false,
        ),
      ),

      /// Transaction Success
      GoRoute(
        name: RouteName.walletLinkingSuccess,
        path: "/walletLinkingSuccess",
        builder: (context, state) => const TransactionStatusPage(
          title: 'Payment Transaction Successful',
          subtitle: 'will redirect back automatically in 5 secs...',
          assetGif: 'assets/gifs/success_check.gif',
          isPending: false,
        ),
      ),

      /// Transaction Pending
      GoRoute(
        name: RouteName.walletLinkingPending,
        path: "/walletLinkingPending",
        builder: (context, state) => const TransactionStatusPage(
          title: "Transaction Pending. Don't worry",
          subtitle: 'Your money will be refunded in 2-3 working days',
          assetGif: 'assets/gifs/pending_alert.gif',
          isPending: true,
        ),
      ),

      /// KYC File Upload Success
      GoRoute(
        name: RouteName.kycFileUpdateSuccess,
        path: "/kycFileUpdateSuccess",
        builder: (context, state) => const TransactionStatusPage(
          title: 'KYC Verified Successful',
          subtitle: 'will redirect back automatically in 5 secs...',
          assetGif: 'assets/gifs/success_check.gif',
          isPending: false,
        ),
      ),

      /// Leaderboard
      GoRoute(
        name: RouteName.leaderboard,
        path: "/leaderboard",
        builder: (context, state) {
          return BlocProvider(
            create: (context) => LeaderboardBloc(
              LeaderboardRepository(getIt<ApiRepository>()),
            )..add(const LoadLeaderboardEvent()),
            child: const LeaderboardMultigame(),
          );
        },
      ),

      /// Refer & Earn
      GoRoute(
        name: RouteName.referAndEarn,
        path: "/referAndEarn",
        builder: (context, state) => const ReferEarnScreen(),
      ),

      /// Category Detail
      GoRoute(
        name: RouteName.categoryDetail,
        path: '/category/:categoryId',
        builder: (context, state) {
          final categoryId =
              state.pathParameters['categoryId'] ?? 'cricket';
          return CategoryDetailView(categoryId: categoryId);
        },
      ),

      /// Passbook
      GoRoute(
        name: RouteName.passbook,
        path: '/passbook',
        builder: (context, state) => const PassbookScreen(),
      ),

      /// Notifications
      GoRoute(
        name: RouteName.notifications,
        path: '/notifications',
        builder: (context, state) => const NotificationScreen(),
      ),
    ],
  );
}