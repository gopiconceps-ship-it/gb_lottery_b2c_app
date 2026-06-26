part of 'game_bloc.dart';

enum GameStatus { initial, loading, loaded, failure }

class GameState extends Equatable {
  const GameState({
    this.status = GameStatus.initial,
    this.games = const [],
    this.message = '',
  });

  final GameStatus status;
  final List<GameModel> games;
  final String message;

  static const initial = GameState();

  GameState copyWith({
    GameStatus Function()? status,
    List<GameModel> Function()? games,
    String Function()? message,
  }) {
    return GameState(
      status: status != null ? status() : this.status,
      games: games != null ? games() : this.games,
      message: message != null ? message() : this.message,
    );
  }

  @override
  List<Object?> get props => [status, games, message];
}
