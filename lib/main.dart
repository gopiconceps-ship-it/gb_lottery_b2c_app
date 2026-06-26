import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/app/app.dart';
import 'package:gb_lottery/src/app/app_theme.dart';
import 'package:gb_lottery/src/app/flavor_config.dart';
import 'package:gb_lottery/src/common/services/network_service.dart';
import 'package:gb_lottery/src/common/services/services_locator.dart';
import 'package:gb_lottery/src/lottery/bloc/lottery_bloc.dart';
import 'package:gb_lottery/src/lottery/repo/lottery_repository.dart';
import 'package:gb_lottery/src/myCart_Screen/bloc/lottery_cart_bloc.dart';

import 'package:gb_lottery/src/wallet/bloc/wallet_bloc.dart';
import 'package:logger/logger.dart';

Future<void> startApp(FlavorConfig config) async {
  WidgetsFlutterBinding.ensureInitialized();

  await AppTheme.init();
  await setupLocator(config);
  await NetworkService().initialize(); // ✅ ADD THIS

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (context) => getIt<LotteryRepository>()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) =>
                getIt<LotteryBloc>()..add(const InitializeLottery()),
          ),
          BlocProvider(
            create: (context) =>
                getIt<WalletBloc>()..add(const FetchWalletDetails()),
          ),
          BlocProvider(
            create: (context) => getIt<LotteryCartBloc>(),
          ),
        ],
        child: const App(),
      ),
    ),
  );
}

void main() {
  // Default entry point if run without flavor (optional, or just error out)
  // For safety, let's default to Dev if main is called directly
  startApp(
    FlavorConfig(
      flavor: Flavor.dev,
      appName: "GB Lottery B2C",
      baseUrl: "http://187.127.131.80:3001/api",
      secondaryBaseUrl: "http://187.127.131.80:3000/api",
      useMockApi: false,
      logLevel: Level.debug,
      showBanner: false,
    ),
  );
}
