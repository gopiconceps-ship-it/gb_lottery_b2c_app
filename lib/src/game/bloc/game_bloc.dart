import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/common/models/game_model.dart';
import 'package:logger/logger.dart';
import 'package:gb_lottery/src/game/repo/game_repository.dart';

part 'game_event.dart';
part 'game_state.dart';

class GameBloc extends Bloc<GameEvent, GameState> {
  GameBloc({required GameRepository repository})
    : _repository = repository,
      super(GameState.initial) {
    on<LoadGames>(_onLoadGames);
  }

  final GameRepository _repository;
  final _log = Logger();

  Future<void> _onLoadGames(LoadGames event, Emitter<GameState> emit) async {
    try {
      emit(state.copyWith(status: () => GameStatus.loading));
      final games = await _repository.getGames();
      emit(state.copyWith(status: () => GameStatus.loaded, games: () => games));
    } catch (e) {
      _log.e('GameBloc::_onLoadGames::Error: $e');
      emit(
        state.copyWith(
          status: () => GameStatus.failure,
          message: () => e.toString(),
        ),
      );
    }
  }
}
