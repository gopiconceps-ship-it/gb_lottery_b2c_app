part of 'lottery_games_bloc.dart';

abstract class LotteryGamesEvent extends Equatable {
  const LotteryGamesEvent();

  @override
  List<Object?> get props => [];
}

class FetchLotteryGames extends LotteryGamesEvent {
  final String lotteryId;

  const FetchLotteryGames({required this.lotteryId});

  @override
  List<Object?> get props => [lotteryId];
}
