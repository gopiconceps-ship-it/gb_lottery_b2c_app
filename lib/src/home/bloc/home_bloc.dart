import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:gb_lottery/src/home/repo/home_repo.dart';
import 'package:gb_lottery/src/common/models/category_model.dart';
import 'package:gb_lottery/src/common/models/game_model.dart';

part "home_event.dart";
part "home_state.dart";

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final HomeRepo repository;

  HomeBloc({required this.repository}) : super(const HomeState()) {
    on<FetchGamesEvent>((event, emit) async {
      emit(state.copyWith(status: HomeStatus.loading));
      try {
        final categories = await repository.getCategories();
        List<GameModel> games = [];
        try {
          games = await repository.getGames();
        } catch (_) {
          // Keep categories loading even if games API fails.
          games = [];
        }

        emit(
          state.copyWith(
            status: HomeStatus.loaded,
            categories: categories,
            games: games,
          ),
        );
      } catch (e) {
        emit(state.copyWith(status: HomeStatus.error, message: e.toString()));
      }
    });
  }
}
