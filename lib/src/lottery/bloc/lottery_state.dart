part of 'lottery_bloc.dart';

enum LotteryStatus { initial, loading, success, failure }

class LotteryState extends Equatable {
  final LotteryStatus status;

  /// Lottery API Data
  final List<LotteryModel> lotteries;

  /// Filtered Lotteries
  final List<LotteryModel> filteredLotteries;

  final List<String> dealerLotteryIds;

  /// Balance
  final String balance;

  /// Selected State
  final String selectedState;

  /// Bottom Nav Index
  final int currentTabIndex;

  /// State Loading
  final bool isStateLoading;

  /// Games
  final List<GameModel> games;
  final List<GameModel> yzabcGames;

  /// History
  final List<LotteryHistoryModel> history;

  /// Winners
  final List<LotteryWinnerModel> winners;

  /// Quick Actions
  final List<LotteryQuickActionModel> quickActions;

  /// Features
  final List<LotteryFeatureModel> features;

  /// Available States
  final List<String> availableStates;

  /// Message
  final String message;

  const LotteryState({
    required this.status,
    required this.lotteries,
    required this.filteredLotteries,
    required this.dealerLotteryIds,
    required this.balance,
    required this.selectedState,
    required this.currentTabIndex,
    required this.isStateLoading,
    required this.games,
    required this.yzabcGames,
    required this.history,
    required this.winners,
    required this.quickActions,
    required this.features,
    required this.availableStates,
    required this.message,
  });

  static const LotteryState initial = LotteryState(
    status: LotteryStatus.initial,

    lotteries: [],

    filteredLotteries: [],

    dealerLotteryIds: [],

    balance: '0.00',

    selectedState: 'All',

    currentTabIndex: 0,

    isStateLoading: false,

    games: [],
    yzabcGames: [],

    history: [],

    winners: [],

    quickActions: [],

    features: [],

    availableStates: [],

    message: '',
  );

  LotteryState copyWith({
    LotteryStatus Function()? status,

    List<LotteryModel> Function()? lotteries,

    List<LotteryModel> Function()? filteredLotteries,

    List<String> Function()? dealerLotteryIds,

    String Function()? balance,

    String Function()? selectedState,

    int Function()? currentTabIndex,

    bool Function()? isStateLoading,

    List<GameModel> Function()? games,

    List<GameModel> Function()? yzabcGames,

    List<LotteryHistoryModel> Function()? history,

    List<LotteryWinnerModel> Function()? winners,

    List<LotteryQuickActionModel> Function()? quickActions,

    List<LotteryFeatureModel> Function()? features,

    List<String> Function()? availableStates,

    String Function()? message,
  }) {
    return LotteryState(
      status: status != null ? status() : this.status,

      lotteries: lotteries != null ? lotteries() : this.lotteries,

      filteredLotteries: filteredLotteries != null
          ? filteredLotteries()
          : this.filteredLotteries,

      dealerLotteryIds: dealerLotteryIds != null
          ? dealerLotteryIds()
          : this.dealerLotteryIds,

      balance: balance != null ? balance() : this.balance,

      selectedState: selectedState != null
          ? selectedState()
          : this.selectedState,

      currentTabIndex: currentTabIndex != null
          ? currentTabIndex()
          : this.currentTabIndex,

      isStateLoading: isStateLoading != null
          ? isStateLoading()
          : this.isStateLoading,

      games: games != null ? games() : this.games,

      yzabcGames: yzabcGames != null ? yzabcGames() : this.yzabcGames,

      history: history != null ? history() : this.history,

      winners: winners != null ? winners() : this.winners,

      quickActions: quickActions != null ? quickActions() : this.quickActions,

      features: features != null ? features() : this.features,

      availableStates: availableStates != null
          ? availableStates()
          : this.availableStates,

      message: message != null ? message() : this.message,
    );
  }

  @override
  List<Object> get props => [
    status,

    lotteries,

    filteredLotteries,

    dealerLotteryIds,

    balance,

    selectedState,

    currentTabIndex,

    isStateLoading,

    games,

    yzabcGames,

    history,

    winners,

    quickActions,

    features,

    availableStates,

    message,
  ];
}
