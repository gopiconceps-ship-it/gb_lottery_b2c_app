import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:gb_lottery/src/app/routes.dart';
import 'package:gb_lottery/src/app/flavor_config.dart';
import 'package:gb_lottery/src/common/common.dart';
import 'package:gb_lottery/src/common/services/network_service.dart';
import 'package:gb_lottery/src/common/services/no_internet_screen.dart';

import 'package:responsive_framework/responsive_framework.dart';
import 'package:gb_lottery/src/app/app_theme.dart';
import 'package:upgrader/upgrader.dart';
import 'package:gb_lottery/src/common/services/services_locator.dart';
import 'package:gb_lottery/src/common/services/update_service.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final Upgrader _upgrader;

  @override
  void initState() {
    super.initState();

    _upgrader = Upgrader();

    _initInAppUpdate();

    // Listen internet changes
    NetworkService().addListener(_onNetworkChange);
  }

  @override
  void dispose() {
    NetworkService().removeListener(_onNetworkChange);
    super.dispose();
  }

  Future<void> _initInAppUpdate() async {
    final updateService = getIt<UpdateService>();
    await updateService.performAndroidInAppUpdate();
  }

  void _onNetworkChange() {
    if (NetworkService().isConnected) {
      final context = Routes().router.routerDelegate.navigatorKey.currentContext;

      if (context != null) {
        Routes.restoreInternet(context);
      }
    }
  }

   @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      routerConfig: Routes().router,
      builder: (context, child) {
        if (child == null) return const SizedBox.shrink();

        final flavorConfig = FlavorConfig.instance;

        final appContent = UpgradeAlert(
          upgrader: _upgrader,
          dialogStyle: UpgradeDialogStyle.cupertino,
          showIgnore: true,
          showLater: true,
          child: child,
        );

        return MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.noScaling),
          child: Container(
            color: AppTheme.theme.scaffoldBackgroundColor,
            child: ResponsiveBreakpoints.builder(
              child: Stack(
                children: [
                  flavorConfig.showBanner
                      ? Banner(
                          location: BannerLocation.topEnd,
                          message:
                              flavorConfig.flavor.name.toUpperCase(),
                          color: Colors.red.withOpacity(0.6),
                          textStyle: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12.0,
                            letterSpacing: 1.0,
                          ),
                          child: appContent,
                        )
                      : appContent,

                  // Show internet dialog only on Android/iOS
                  if (!kIsWeb)
                    const NoInternetScreen(),
                ],
              ),
              breakpoints: const [
                Breakpoint(start: 375, end: 450, name: MOBILE),
                Breakpoint(start: 451, end: 800, name: TABLET),
                Breakpoint(start: 801, end: 1920, name: DESKTOP),
                Breakpoint(start: 1921, end: double.infinity, name: '4K'),
              ],
            ),
          ),
        );
      },
    );
  }
}

