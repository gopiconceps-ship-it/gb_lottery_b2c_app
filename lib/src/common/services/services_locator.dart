import 'package:dio/dio.dart';
import 'package:gb_lottery/src/common/services/wallet_service.dart';
import 'package:gb_lottery/src/game_history/bloc/game_history_bloc.dart';
import 'package:gb_lottery/src/game_history/repo/game_repo.dart';
import 'package:gb_lottery/src/lottery_games/bloc/selection/lottery_selection_bloc.dart';
import 'package:gb_lottery/src/lottery_games/repo/lottery_game_repository.dart'; // Ensure this is imported
import 'package:gb_lottery/src/leader_board/repo/leaderboard_repository.dart';
import 'package:gb_lottery/src/passbook/bloc/transaction_bloc.dart';
import 'package:gb_lottery/src/passbook/repo/transaction_repository.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:gb_lottery/src/common/repos/api_repository.dart';
import 'package:gb_lottery/src/common/repos/preferences_repository.dart';
import 'package:gb_lottery/src/add_money/repo/add_money_repository.dart';
import 'package:gb_lottery/src/category/repo/category_repository.dart';
import 'package:gb_lottery/src/game/repo/game_repository.dart';
import 'package:gb_lottery/src/kyc_verification/repo/kyc_repository.dart';
import 'package:gb_lottery/src/login/repo/login_repository.dart';
import 'package:gb_lottery/src/myAccount/repo/my_account_repository.dart';
import 'package:gb_lottery/src/otp/repo/otp_repository.dart';
import 'package:gb_lottery/src/privacy/repo/privacy_repository.dart';
import 'package:gb_lottery/src/register/repo/register_repository.dart';
import 'package:gb_lottery/src/responsible_gamings/repo/responsible_gamings_repository.dart';
import 'package:gb_lottery/src/success/repo/success_repository.dart';
import 'package:gb_lottery/src/suggestion/repo/suggestion_repository.dart';
import 'package:gb_lottery/src/supportchat/repo/supportchat_repository.dart';
import 'package:gb_lottery/src/terms_conditions/repo/terms_conditions_repository.dart';
import 'package:gb_lottery/src/wallet/repo/wallet_repository.dart';
import 'package:gb_lottery/src/home/repo/home_repo.dart';
import 'package:gb_lottery/src/common/services/update_service.dart';
import 'package:gb_lottery/src/withdraw/repo/withdraw_repository.dart';
import 'package:gb_lottery/src/add_money/bloc/add_money_bloc.dart';
import 'package:gb_lottery/src/category/bloc/category_bloc.dart';
import 'package:gb_lottery/src/game/bloc/game_bloc.dart';
import 'package:gb_lottery/src/kyc_verification/bloc/kyc_bloc.dart';
import 'package:gb_lottery/src/login/bloc/login_bloc.dart';
import 'package:gb_lottery/src/lottery/bloc/lottery_bloc.dart';
import 'package:gb_lottery/src/myAccount/bloc/my_account_bloc.dart';
import 'package:gb_lottery/src/otp/bloc/otp_bloc.dart';
import 'package:gb_lottery/src/privacy/bloc/privacy_bloc.dart';
import 'package:gb_lottery/src/register/bloc/register_bloc.dart';
import 'package:gb_lottery/src/responsible_gamings/bloc/responsible_gamings_bloc.dart';
import 'package:gb_lottery/src/success/bloc/success_bloc.dart';
import 'package:gb_lottery/src/suggestion/bloc/suggestion_bloc.dart';
import 'package:gb_lottery/src/supportchat/bloc/supportchat_bloc.dart';
import 'package:gb_lottery/src/terms_conditions/bloc/terms_conditions_bloc.dart';
import 'package:gb_lottery/src/wallet/bloc/wallet_bloc.dart';
import 'package:gb_lottery/src/home/bloc/home_bloc.dart';
import 'package:gb_lottery/src/withdraw/bloc/withdraw_bloc.dart';
import 'package:gb_lottery/src/app/flavor_config.dart';
import 'package:gb_lottery/src/myCart_Screen/bloc/lottery_cart_bloc.dart';
import 'package:gb_lottery/src/lottery_games/bloc/games/lottery_games_bloc.dart';
import 'package:gb_lottery/src/myCart_Screen/repo/lottery_cart_repository.dart';

final GetIt getIt = GetIt.instance;

Future<void> setupLocator(FlavorConfig config) async {
  getIt.registerSingleton<FlavorConfig>(config);
  final sharedPreferences = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(sharedPreferences);

  // --- Core ---
  getIt.registerLazySingleton<Dio>(() => Dio());
  getIt.registerLazySingleton<PreferencesRepository>(
    () => PreferencesRepository(getIt<SharedPreferences>()),
  );
  getIt.registerLazySingleton<ApiRepository>(
    () => ApiRepository(getIt<Dio>(), getIt<PreferencesRepository>()),
  );
  getIt.registerLazySingleton<UpdateService>(() => UpdateService());
  getIt.registerLazySingleton<WalletService>(() => WalletService(getIt()));

  // --- Repositories ---
  getIt.registerLazySingleton<AddMoneyRepository>(
    () => AddMoneyRepository(getIt<ApiRepository>()),
  );
  getIt.registerLazySingleton<CategoryRepository>(
    () => CategoryRepository(getIt<ApiRepository>()),
  );
  getIt.registerLazySingleton<GameRepository>(
    () => GameRepository(getIt<ApiRepository>()),
  );
  getIt.registerLazySingleton<KycRepository>(
    () => KycRepository(getIt<ApiRepository>()),
  );
  getIt.registerLazySingleton<LoginRepository>(
    () =>
        LoginRepository(getIt<ApiRepository>(), getIt<PreferencesRepository>()),
  );

  // FIXED: Added missing Repository registration
  getIt.registerLazySingleton<LotteryGameRepository>(
    () => LotteryGameRepository(getIt<ApiRepository>()),
  );

  // Update this registration in your setupLocator function
  getIt.registerLazySingleton<LotteryCartRepository>(
    () => LotteryCartRepository(
      getIt<ApiRepository>(),
      getIt<PreferencesRepository>(), // Add the second argument here
    ),
  );
  getIt.registerLazySingleton<MyAccountRepository>(
    () => MyAccountRepository(
      getIt<ApiRepository>(),
      getIt<PreferencesRepository>(),
    ),
  );
  getIt.registerLazySingleton<OtpRepository>(
    () => OtpRepository(getIt<ApiRepository>()),
  );
  getIt.registerLazySingleton<PrivacyRepository>(
    () => PrivacyRepository(getIt<ApiRepository>()),
  );
  getIt.registerLazySingleton<RegisterRepository>(
    () => RegisterRepository(
      getIt<ApiRepository>(),
      getIt<PreferencesRepository>(),
    ),
  );
  getIt.registerLazySingleton<OrderRepository>(
    () => OrderRepository(getIt<ApiRepository>()),
  );
  getIt.registerLazySingleton<ResponsibleGamingsRepository>(
    () => ResponsibleGamingsRepository(getIt<ApiRepository>()),
  );
  getIt.registerLazySingleton<SuccessRepository>(
    () => SuccessRepository(getIt<ApiRepository>()),
  );
  getIt.registerLazySingleton<SuggestionRepository>(
    () => SuggestionRepository(getIt<ApiRepository>()),
  );
  getIt.registerLazySingleton<SupportchatRepository>(
    () => SupportchatRepository(getIt<ApiRepository>()),
  );
  getIt.registerLazySingleton<TermsConditionsRepository>(
    () => TermsConditionsRepository(getIt<ApiRepository>()),
  );
  getIt.registerLazySingleton<WalletRepository>(
    () => WalletRepository(getIt<ApiRepository>()),
  );
  getIt.registerLazySingleton<HomeRepo>(() => HomeRepo(getIt<ApiRepository>()));
  getIt.registerLazySingleton<WithdrawRepository>(
    () => WithdrawRepository(getIt<ApiRepository>()),
  );
  getIt.registerLazySingleton<TransactionRepository>(
    () => TransactionRepository(apiRepository: getIt<ApiRepository>()),
  );

getIt.registerLazySingleton<LeaderboardRepository>(
  () => LeaderboardRepository(
    getIt<ApiRepository>(),
  ),
);

  // --- Blocs ---
  getIt.registerFactory<LotteryCartBloc>(
    () => LotteryCartBloc(
      cartRepository: getIt<LotteryCartRepository>(),
      preferences: getIt<PreferencesRepository>(),
    ),
  );

  getIt.registerFactory<LotterySelectionBloc>(
    () =>
        LotterySelectionBloc(lotteryRepository: getIt<LotteryGameRepository>()),
  );
  getIt.registerFactory<OrderBloc>(
    () => OrderBloc(repository: getIt<OrderRepository>()),
  );
  getIt.registerFactory<TransactionBloc>(
    () => TransactionBloc(repository: getIt<TransactionRepository>()),
  );
  getIt.registerFactory<AddMoneyBloc>(
    () => AddMoneyBloc(repository: getIt<AddMoneyRepository>()),
  );
  getIt.registerFactory(
    () => CategoryBloc(repository: getIt<CategoryRepository>()),
  );
  getIt.registerFactory(() => GameBloc(repository: getIt<GameRepository>()));
  getIt.registerFactory(() => KycBloc(repository: getIt<KycRepository>()));
  getIt.registerFactory(() => LoginBloc(repository: getIt<LoginRepository>()));
  getIt.registerFactory(
    () => MyAccountBloc(
      repository: getIt<MyAccountRepository>(),
      prefs: getIt<PreferencesRepository>(),
    ),
  );
  getIt.registerFactory(
    () => OtpBloc(
      repository: getIt<OtpRepository>(),
      preferencesRepository: getIt<PreferencesRepository>(),
    ),
  );
  getIt.registerFactory(
    () => PrivacyBloc(repository: getIt<PrivacyRepository>()),
  );
  getIt.registerFactory(
    () => RegisterBloc(repository: getIt<RegisterRepository>()),
  );
  getIt.registerFactory(
    () => ResponsibleGamingsBloc(
      repository: getIt<ResponsibleGamingsRepository>(),
    ),
  );
  getIt.registerFactory(() => SuccessBloc());
  getIt.registerFactory(
    () => SuggestionBloc(repository: getIt<SuggestionRepository>()),
  );
  getIt.registerFactory(
    () => SupportchatBloc(repository: getIt<SupportchatRepository>()),
  );
  getIt.registerFactory(
    () => TermsConditionsBloc(repository: getIt<TermsConditionsRepository>()),
  );
  getIt.registerFactory<LotteryBloc>(
    () => LotteryBloc(getIt<LotteryGameRepository>()),
  );
  getIt.registerFactory<LotteryGamesBloc>(
    () => LotteryGamesBloc(repository: getIt<LotteryGameRepository>()),
  );
  getIt.registerFactory(
    () => WalletBloc(
      repository: getIt<WalletRepository>(),
      walletService: getIt<WalletService>(),
    ),
  );
  getIt.registerFactory(
    () => WithdrawBloc(repository: getIt<WithdrawRepository>()),
  );
  getIt.registerFactory(() => HomeBloc(repository: getIt<HomeRepo>()));
}
