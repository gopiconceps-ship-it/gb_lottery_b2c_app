// leaderboard_state.dart

import 'package:equatable/equatable.dart';
import 'package:gb_lottery/src/common/models/leaderboard_model.dart';

enum LeaderboardStatus {
  initial,
  loading,
  success,
  failure,
}

class LeaderboardState extends Equatable {
  final LeaderboardStatus status;
  final List<LeaderboardModel> leaderboard;
  final String message;

  const LeaderboardState({
    this.status = LeaderboardStatus.initial,
    this.leaderboard = const [],
    this.message = "",
  });

  LeaderboardState copyWith({
    LeaderboardStatus? status,
    List<LeaderboardModel>? leaderboard,
    String? message,
  }) {
    return LeaderboardState(
      status: status ?? this.status,
      leaderboard: leaderboard ?? this.leaderboard,
      message: message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [
        status,
        leaderboard,
        message,
      ];
}