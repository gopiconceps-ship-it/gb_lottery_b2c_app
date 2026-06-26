part of 'lottery_bloc.dart';

sealed class LotteryEvent extends Equatable {
  const LotteryEvent();

  @override
  List<Object> get props => [];
}

/// Initialize Lottery
class InitializeLottery extends LotteryEvent {
  const InitializeLottery();
}

/// Fetch All Lotteries
class FetchLotteries extends LotteryEvent {
  const FetchLotteries();
}

/// Select State
class SelectState extends LotteryEvent {
  final String state;

  const SelectState({required this.state});

  @override
  List<Object> get props => [state];
}

/// Bottom Navigation Tab Selection
class SelectTab extends LotteryEvent {
  final int tabIndex;

  const SelectTab({required this.tabIndex});

  @override
  List<Object> get props => [tabIndex];
}

/// Load Games
class LoadGames extends LotteryEvent {
  const LoadGames();
}

/// Load History
class LoadHistory extends LotteryEvent {
  const LoadHistory();
}

/// Reset Error / Success Message
class ResetLotteryMessage extends LotteryEvent {
  const ResetLotteryMessage();
}
