import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/common/models/lottery_game_model.dart';
import 'package:gb_lottery/src/lottery_games/repo/lottery_game_repository.dart';
import 'package:logger/logger.dart';

part 'lottery_games_event.dart';
part 'lottery_games_state.dart';

class LotteryGamesBloc extends Bloc<LotteryGamesEvent, LotteryGamesState> {
  final LotteryGameRepository _lotteryRepository;
  final _log = Logger();

  LotteryGamesBloc({required LotteryGameRepository repository})
    : _lotteryRepository = repository,
      super(LotteryGamesState.initial) {
    on<FetchLotteryGames>(_onFetchLotteryGames);
  }

  Future<void> _onFetchLotteryGames(
    FetchLotteryGames event,
    Emitter<LotteryGamesState> emit,
  ) async {
    if (state.status == LotteryGamesStatus.loading) return;

    _log.d(
      'LotteryGamesBloc::_onFetchLotteryGames::Fetching games for ${event.lotteryId}',
    );
    try {
      emit(state.copyWith(status: () => LotteryGamesStatus.loading));

      final lotteries = await _lotteryRepository.getLotteryGames(
        event.lotteryId,
      );

      emit(
        state.copyWith(
          status: () => LotteryGamesStatus.success,
          lotteries: () => lotteries,
        ),
      );
    } catch (e) {
      _log.e('LotteryGamesBloc::_onFetchLotteryGames::Error: $e');
      emit(
        state.copyWith(
          status: () => LotteryGamesStatus.failure,
          message: () => e.toString(),
        ),
      );
    }
  }
}
