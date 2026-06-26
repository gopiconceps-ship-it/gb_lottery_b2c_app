import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/common/models/wallet_model.dart';
import 'package:gb_lottery/src/common/services/wallet_service.dart';
import 'package:logger/logger.dart';
import 'package:gb_lottery/src/wallet/repo/wallet_repository.dart';

part 'wallet_event.dart';
part 'wallet_state.dart';

class WalletBloc extends Bloc<WalletEvent, WalletState> {
  WalletBloc({
    required WalletRepository repository,
    required WalletService walletService,
  }) : _repository = repository,
       _walletService = walletService,
       super(WalletState.initial) {
    on<FetchWalletDetails>(_onFetchWalletDetails);
    on<WalletBalanceUpdated>(_onBalanceUpdated); // NEW event
    on<FetchWallet>(_onFetchWallet);
    // WalletService change ஆகும்போது auto-update
    _walletService.addListener(_onWalletServiceChanged);

    add(const FetchWallet());
  }

  final WalletRepository _repository;
  final WalletService _walletService;
  final _log = Logger();

  // WalletService notify ஆகும்போது இந்த event fire ஆகும்
  void _onWalletServiceChanged() {
    add(WalletBalanceUpdated(_walletService.getBalance()));
  }

  Future<void> _onFetchWalletDetails(
    FetchWalletDetails event,
    Emitter<WalletState> emit,
  ) async {
    try {
      emit(state.copyWith(status: () => WalletStatus.loading));
      final details = await _repository.getWalletDetails();
      emit(
        state.copyWith(
          status: () => WalletStatus.loaded,
          wallet: () => details,
        ),
      );
    } catch (e) {
      _log.e('WalletBloc::_onFetchWalletDetails::Error: $e');
      emit(
        state.copyWith(
          status: () => WalletStatus.failure,
          message: () => e.toString(),
        ),
      );
    }
  }

  Future<void> _onFetchWallet(
    FetchWallet event,
    Emitter<WalletState> emit,
  ) async {
    if (state.status == WalletStatus.loading) return;

    _log.d('WalletBloc::_onFetchWallet::Fetching wallet data');
    emit(state.copyWith(status: () => WalletStatus.loading));

    try {
      final wallet = await _repository.getWallet(
        page: event.page,
        limit: event.limit,
      );

      emit(
        state.copyWith(
          status: () => WalletStatus.success,
          wallet: () => wallet,
        ),
      );
    } catch (e) {
      _log.e('WalletBloc::_onFetchWallet::Error: $e');
      emit(
        state.copyWith(
          status: () => WalletStatus.failure,
          message: () => e.toString(),
        ),
      );
    }
  }

  // NEW: WalletService balance மட்டும் UI update — API call இல்லாம
  Future<void> _onBalanceUpdated(
    WalletBalanceUpdated event,
    Emitter<WalletState> emit,
  ) async {
    final currentWallet = state.wallet;
    if (currentWallet == null) return;

    emit(
      state.copyWith(
        status: () => WalletStatus.loaded,
        wallet: () => currentWallet.copyWith(
          depositBalance: event.balance,
          totalBalance: event.balance + currentWallet.winnings,
        ),
      ),
    );
  }

  @override
  Future<void> close() {
    _walletService.removeListener(_onWalletServiceChanged);
    return super.close();
  }
}
