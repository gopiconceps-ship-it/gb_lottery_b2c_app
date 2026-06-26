// leaderboard_bloc.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/leader_board/bloc/leaderboard_event.dart';
import 'package:gb_lottery/src/leader_board/bloc/leaderboard_state.dart';
import 'package:gb_lottery/src/leader_board/repo/leaderboard_repository.dart';

class LeaderboardBloc
    extends Bloc<LeaderboardEvent, LeaderboardState> {
  final LeaderboardRepository repository;

  LeaderboardBloc(this.repository)
      : super(const LeaderboardState()) {
    on<LoadLeaderboardEvent>(_onLoadLeaderboard);
  }

  Future<void> _onLoadLeaderboard( 
    LoadLeaderboardEvent event,
    Emitter<LeaderboardState> emit,
  ) async {
    try {
      emit(state.copyWith(
        status: LeaderboardStatus.loading,
      ));

      final data = await repository.fetchLeaderboard();

      emit(state.copyWith(
        status: LeaderboardStatus.success,
        leaderboard: data,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: LeaderboardStatus.failure,
        message: e.toString(),
      ));
    }
  }
}