part of 'lottery_games_bloc.dart';

enum LotteryGamesStatus { initial, loading, success, failure }

class LotteryGamesState extends Equatable {
  final LotteryGamesStatus status;
  final List<LotteryWithGamesModel> lotteries;
  final String message;

  const LotteryGamesState({
    required this.status,
    required this.lotteries,
    required this.message,
  });

  static final LotteryGamesState initial = LotteryGamesState(
    status: LotteryGamesStatus.initial,
    lotteries: const [],
    message: '',
  );

  LotteryGamesState copyWith({
    LotteryGamesStatus Function()? status,
    List<LotteryWithGamesModel> Function()? lotteries,
    String Function()? message,
  }) {
    return LotteryGamesState(
      status: status != null ? status() : this.status,
      lotteries: lotteries != null ? lotteries() : this.lotteries,
      message: message != null ? message() : this.message,
    );
  }

  @override
  List<Object?> get props => [status, lotteries, message];
}
