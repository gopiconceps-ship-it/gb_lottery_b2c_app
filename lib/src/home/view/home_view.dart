import 'package:animate_do/animate_do.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/common/common.dart';
import 'package:gb_lottery/src/common/services/wallet_service.dart';
import 'package:gb_lottery/src/common/widgets/default_top_navigation_bar.dart';
import 'package:gb_lottery/src/common/services/services_locator.dart';
import 'package:gb_lottery/src/drawer_menu/view/drawer_menu.dart';
import 'package:gb_lottery/src/game/view/game_screen.dart';
import 'package:gb_lottery/src/home/bloc/home_bloc.dart';
import 'package:gb_lottery/src/home/repo/home_repo.dart';
import 'package:gb_lottery/src/home/view/widgets/enter_world_gamerz_bank_section.dart';
import 'package:gb_lottery/src/home/view/widgets/sections.dart';
import 'package:gb_lottery/src/leader_board/bloc/leaderboard_bloc.dart';
import 'package:gb_lottery/src/leader_board/bloc/leaderboard_event.dart';
import 'package:gb_lottery/src/leader_board/repo/leaderboard_repository.dart';
import 'package:gb_lottery/src/leader_board/view/leaderboard_multigame_page.dart';
import 'package:gb_lottery/src/home/view/widgets/home_bottom_nav.dart';
import 'package:gb_lottery/src/common/services/update_service.dart';
import 'package:gb_lottery/src/common/widgets/update_dialog.dart';
import 'package:gb_lottery/src/myAccount/bloc/my_account_bloc.dart';
import 'package:gb_lottery/src/myAccount/view/my_account_screen.dart';

class HomeView extends StatefulWidget {
  final bool showSuccessPopup;
  final List<String>? successImages;
  const HomeView({
    super.key,
    this.showSuccessPopup = false,
    this.successImages,
  });

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int _selectedIndex = 0;
  late final ScrollController _homeScrollController;
  bool _isHomeScrolled = false;

  // Real-time Update Listener
  StreamSubscription? _updateSubscription;

  @override
  void initState() {
    super.initState();
    getIt<WalletService>().refreshBalance();
    _homeScrollController = ScrollController()..addListener(_onHomeScroll);
    if (widget.showSuccessPopup) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showSuccessPopup();
      });
    }

    // Fetch live balance on launch
    getIt<WalletService>().refreshBalance();

    // Initial and Real-time background update checks
    _listenForUpdates();
  }

  void _listenForUpdates() async {
    final updateService = getIt<UpdateService>();

    // Initial check on launch
    _checkForUpdates();

    // Listen for Real-time push updates in the background
    _updateSubscription = updateService.onUpdateAvailable.listen((updateInfo) {
      if (updateInfo != null && mounted) {
        _showUpdateDialog(updateInfo);
      }
    });
  }

  void _checkForUpdates() async {
    final updateService = getIt<UpdateService>();
    final updateInfo = await updateService.checkForUpdate();
    if (updateInfo != null && mounted) {
      _showUpdateDialog(updateInfo);
    }
  }

  void _showUpdateDialog(UpdateInfo updateInfo) {
    showDialog(
      context: context,
      barrierDismissible: !updateInfo.isMandatory,
      builder: (context) => UpdateDialog(updateInfo: updateInfo),
    );
  }

  void _onHomeScroll() {
    if (_homeScrollController.offset > 50 && !_isHomeScrolled) {
      setState(() => _isHomeScrolled = true);
    } else if (_homeScrollController.offset <= 50 && _isHomeScrolled) {
      setState(() => _isHomeScrolled = false);
    }
  }

  @override
  void dispose() {
    _homeScrollController.dispose();
    super.dispose();
  }

  void _showSuccessPopup() {
    final List<String> images =
        (widget.successImages != null && widget.successImages!.isNotEmpty)
        ? widget.successImages!
        : ['assets/images/notification/in_app_01.webp'];

    final bool hasMultiple = images.length > 1;

    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.7),
      builder: (context) => Center(
        child: ZoomIn(
          duration: const Duration(milliseconds: 600),
          child: Material(
            color: Colors.transparent,
            child: Padding(
              padding: const EdgeInsets.all(
                15.0,
              ), // Padding for the "floating" close button area
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment:
                    CrossAxisAlignment.end, // Aligns close button to the right
                children: [
                  // --- CLOSE BUTTON ---
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      margin: const EdgeInsets.only(
                        bottom: 5,
                      ), // Space between button and image
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                  // --- IMAGE CONTENT ---
                  SizedBox(
                    width: hasMultiple ? 340 : 310,
                    child: hasMultiple
                        ? SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: images
                                  .map(
                                    (img) => _buildRewardItem(img, width: 280),
                                  )
                                  .toList(),
                            ),
                          )
                        : _buildRewardItem(
                            images.first,
                            width: double.infinity,
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRewardItem(String path, {double width = 100}) {
    return Container(
      width: width,
      constraints: const BoxConstraints(maxHeight: 450), // Prevent over-scaling
      child: Image.asset(
        path,
        fit: BoxFit.contain, // Show full image without cropping
        errorBuilder: (context, error, stackTrace) {
          return Container(
            height: 200,
            width: width,
            color: Colors.white10,
            child: const Center(
              child: Icon(
                Icons.image_not_supported_rounded,
                color: Colors.white24,
                size: 50,
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // ... inside _HomeViewState build method
    return MultiBlocProvider(
      providers: [
        BlocProvider<HomeBloc>(
          create: (_) =>
              HomeBloc(repository: getIt<HomeRepo>())
                ..add(const FetchGamesEvent()),
        ),
        BlocProvider<MyAccountBloc>(
          create: (_) =>
              getIt<MyAccountBloc>()..add(const FetchAccountDetails()),
        ),
      ],
      child: Builder(
        builder: (context) {
          final List<Widget> pages = [
            _buildHomeContent(context),
            _buildInternalPage(context, title: 'Games', child: GameScreen()),
            _buildInternalPage(
              context,
              title: 'Leaderboard',
              child: BlocProvider(
                create: (_) => LeaderboardBloc(
                  LeaderboardRepository(getIt<ApiRepository>()),
                )..add(const LoadLeaderboardEvent()),
                child: const LeaderboardMultigame(useScaffold: false),
              ),
            ),
            _buildInternalPage(
              context,
              title: 'My Account',
              child: const MyAccountScreen(useScaffold: false),
            ),
          ];

          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, result) {
              if (didPop) return;
              if (_selectedIndex != 0) {
                setState(() => _selectedIndex = 0);
              } else {
                SystemNavigator.pop();
              }
            },
            child: Scaffold(
              drawer: const DrawerMenu(),
              extendBody: true,
              backgroundColor: Colors.transparent,
              body: DecoratedBox(
                decoration: BoxDecoration(
                  image: _selectedIndex == 0
                      ? const DecorationImage(
                          image: AssetImage(
                            'assets/images/home/body_backround.webp',
                          ),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: SafeArea(
                  top: false,
                  bottom: false,
                  child: IndexedStack(index: _selectedIndex, children: pages),
                ),
              ),
              bottomNavigationBar: FadeInUp(
                duration: const Duration(milliseconds: 500),
                child: Container(
                  color: Colors.transparent,
                  child: HomeBottomNav(
                    selectedIndex: _selectedIndex,
                    onTap: (index) => setState(() => _selectedIndex = index),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInternalPage(
    BuildContext context, {
    required String title,
    required Widget child,
  }) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverAppBar(
          pinned: true,
          floating: false,
          elevation: 0,
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          shadowColor: Colors.transparent,
          scrolledUnderElevation: 0,
          automaticallyImplyLeading: false,
          titleSpacing: 0,
          // Calling your component here
          title: DefaultTopNavigationBar(
            title: title,
            showBackButton: false,
            showDrawerButton: true,
            onBackTap: () {
              setState(() => _selectedIndex = 0); // Go back to Home tab
            },
            showwallet: true,
            notificationCount: 5,
          ),
        ),
        SliverFillRemaining(hasScrollBody: true, child: child),
      ],
    );
  }

  Widget _buildHomeContent(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final scale = w / 440;
    double s(double v) => v * scale;

    return RefreshIndicator(
      onRefresh: () async {
        context.read<HomeBloc>().add(const FetchGamesEvent());
        getIt<WalletService>().refreshBalance();
        // Give it a small delay for better UX
        await Future.delayed(const Duration(seconds: 1));
      },
      child: CustomScrollView(
        controller: _homeScrollController,
        slivers: [
          SliverAppBar(
            pinned: true,
            backgroundColor: Colors.transparent,
            elevation: 0,
            toolbarHeight: s(85),
            flexibleSpace: FlexibleSpaceBar(
              background: BlocBuilder<MyAccountBloc, MyAccountState>(
                builder: (context, state) {
                  return DefaultTopNavigationBar1(
                    title: '',
                    account: state.account,
                    showBackButton: false,
                    showDrawerButton: true,
                    showwallet: true,
                    notificationCount: 5,
                    isScrolled: _isHomeScrolled,
                    backgroundColor: const Color(0xFF1C1B20),
                  );
                },
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              width: w,
              // REPLACES STACK: Background image as decoration
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage("assets/images/home/body_backround.webp"),
                  alignment: Alignment.topCenter,
                  fit: BoxFit.fitWidth,
                ),
              ),
              child: Padding(
                padding: EdgeInsets.only(
                  left: s(16),
                  right: s(16),
                  bottom: s(50),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const WelcomeSection(),
                    SizedBox(height: s(5)),
                    const GameCategoriesSection(),
                    const IplBannerSection(),
                    SizedBox(height: s(27.97)),
                    Center(
                      child: Image.asset(
                        "assets/images/home/all_images/tittle.webp",
                        width: s(150),
                        height: s(95),
                        fit: BoxFit.fill,
                      ),
                    ),
                    SizedBox(height: s(30)),
                    const EnterWorldGamerzBankBanner(),
                    SizedBox(height: s(45)),
                    Center(
                      child: Image.asset(
                        "assets/images/home/all_images/fantasy.webp",
                        height: s(58),
                        fit: BoxFit.fill,
                      ),
                    ),
                    SizedBox(height: s(38.5)),
                    const FantasySportsSection(),
                    SizedBox(height: s(45)),
                    Center(
                      child: Image.asset(
                        "assets/images/home/all_images/game_center.webp",
                        width: s(320),
                        height: s(46),
                        fit: BoxFit.fill,
                      ),
                    ),
                    SizedBox(height: s(24)),
                    const GameCenterSection(),
                    SizedBox(height: s(24)),
                    const PromoSection(),
                    SizedBox(height: s(39)),
                    const PureLuckSection(),
                    SizedBox(height: s(105)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGamesPlaceholder() => const Center(
    child: Text(
      'Coming Soon',
      style: TextStyle(color: Colors.white, fontSize: 16),
    ),
  );
}
