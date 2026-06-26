import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/common/constants/constansts.dart';
import 'package:gb_lottery/src/common/models/game_model.dart';
import 'package:gb_lottery/src/common/models/lottery_model.dart';
import 'package:gb_lottery/src/common/repos/preferences_repository.dart';
import 'package:gb_lottery/src/common/services/services_locator.dart';
import 'package:gb_lottery/src/lottery_games/repo/lottery_game_repository.dart';
import 'package:logger/logger.dart';

part 'lottery_event.dart';
part 'lottery_state.dart';

class LotteryBloc extends Bloc<LotteryEvent, LotteryState> {
  final LotteryGameRepository _lotteryRepository;

  final _log = Logger();

  LotteryBloc(this._lotteryRepository) : super(LotteryState.initial) {
    on<InitializeLottery>(_onInitializeLottery);
    on<FetchLotteries>(_onFetchLotteries);
    on<SelectState>(_onSelectState);
    on<SelectTab>(_onSelectTab);
    on<LoadGames>(_onLoadGames);
    on<LoadHistory>(_onLoadHistory);
    on<ResetLotteryMessage>(_onReset);
  }

  Future<void> _onInitializeLottery(
    InitializeLottery event,
    Emitter<LotteryState> emit,
  ) async {
    _log.d("LotteryBloc::_onInitializeLottery");
    final features = await _lotteryRepository.getFeatures();

    add(FetchLotteries());
    emit(state.copyWith(features: () => features));
  }

  Future<void> _onFetchLotteries(
    FetchLotteries event,
    Emitter<LotteryState> emit,
  ) async {
    if (state.status == LotteryStatus.loading) return;

    try {
      _log.d("LotteryBloc::_onFetchLotteries::Fetching lotteries");

      emit(state.copyWith(status: () => LotteryStatus.loading));

      final lotteries = await _lotteryRepository.getLotteries();

      _log.d(
        "LotteryBloc::_onFetchLotteries::Total lotteries=${lotteries.length}",
      );

      List<String> dealerLotteryIds = [];

      try {
        final userId = getIt<PreferencesRepository>().getPreference(
          Constants.store.USER_ID,
        );

        _log.d("LotteryBloc::_onFetchLotteries::USER_ID=$userId");

        if (userId != null && userId.isNotEmpty) {
          final dealerLotteryList = await _lotteryRepository.getDealerLotteries(
            userId,
          );

          dealerLotteryIds = dealerLotteryList
              .map((e) => e['lotteryId']?.toString() ?? '')
              .where((id) => id.isNotEmpty)
              .toList();

          _log.d(
            "LotteryBloc::_onFetchLotteries::Dealer IDs=$dealerLotteryIds",
          );
        }
      } catch (e) {
        _log.e("LotteryBloc::_onFetchLotteries::Dealer Lottery Error=$e");
      }

      /// AVAILABLE STATES
      final availableStates = lotteries
          .map((e) => e.stateName ?? '')
          .where((e) => e.isNotEmpty)
          .toSet()
          .toList();

      availableStates.insert(0, 'All');

      _log.d(
        "LotteryBloc::_onFetchLotteries::availableStates=$availableStates",
      );

      emit(
        state.copyWith(
          status: () => LotteryStatus.success,

          lotteries: () => lotteries,

          dealerLotteryIds: () => dealerLotteryIds,

          availableStates: () => availableStates,

          selectedState: () => 'All',

          message: () => '',
        ),
      );

      _log.d(
        "LotteryBloc::_onFetchLotteries::selectedState=${state.selectedState}",
      );

      _log.d("LotteryBloc::_onFetchLotteries::Success");
    } catch (e) {
      _log.e("LotteryBloc::_onFetchLotteries::Error=$e");

      emit(
        state.copyWith(
          status: () => LotteryStatus.failure,
          message: () => e.toString(),
        ),
      );
    }
  }

  Future<void> _onSelectState(
    SelectState event,
    Emitter<LotteryState> emit,
  ) async {
    _log.d("LotteryBloc::_onSelectState::Selected=${event.state}");

    emit(
      state.copyWith(
        selectedState: () => event.state,
        isStateLoading: () => true,
      ),
    );

    _log.d("LotteryBloc::_onSelectState::Updated selectedState=${event.state}");

    emit(state.copyWith(isStateLoading: () => false));
  }

  void _onSelectTab(SelectTab event, Emitter<LotteryState> emit) {
    _log.d("LotteryBloc::_onSelectTab::Tab=${event.tabIndex}");

    emit(state.copyWith(currentTabIndex: () => event.tabIndex));
  }

  Future<void> _onLoadGames(LoadGames event, Emitter<LotteryState> emit) async {
    try {
      _log.d("LotteryBloc::_onLoadGames");

      emit(state.copyWith(status: () => LotteryStatus.loading));

      emit(state.copyWith(status: () => LotteryStatus.success));
    } catch (e) {
      _log.e("LotteryBloc::_onLoadGames::Error=$e");

      emit(
        state.copyWith(
          status: () => LotteryStatus.failure,
          message: () => e.toString(),
        ),
      );
    }
  }

  Future<void> _onLoadHistory(
    LoadHistory event,
    Emitter<LotteryState> emit,
  ) async {
    try {
      _log.d("LotteryBloc::_onLoadHistory");

      emit(state.copyWith(status: () => LotteryStatus.loading));

      final history = await _lotteryRepository.getHistory(
        stateFilter: state.selectedState,
      );

      _log.d(
        "LotteryBloc::_onLoadHistory::Loaded history count=${history.length}",
      );
      emit(
        state.copyWith(
          status: () => LotteryStatus.success,
          history: () => history,
        ),
      );
    } catch (e) {
      _log.e("LotteryBloc::_onLoadHistory::Error=$e");

      emit(
        state.copyWith(
          status: () => LotteryStatus.failure,
          message: () => e.toString(),
        ),
      );
    }
  }

  void _onReset(ResetLotteryMessage event, Emitter<LotteryState> emit) {
    _log.d("LotteryBloc::_onReset");

    emit(state.copyWith(message: () => ''));
  }
}
