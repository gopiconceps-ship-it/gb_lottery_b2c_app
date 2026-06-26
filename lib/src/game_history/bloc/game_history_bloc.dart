import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/common/models/game_history_model.dart';
import 'package:gb_lottery/src/game_history/repo/game_repo.dart';
import 'package:logger/logger.dart';

part 'game_history_event.dart';
part 'game_history_state.dart';

class OrderBloc extends Bloc<OrderEvent, OrderState> {
  OrderBloc({required OrderRepository repository})
      : _repository = repository,
        super(OrderState.initial()) {
    on<FetchOrders>(_onFetchOrders);
  }

  final OrderRepository _repository;
  final Logger _log = Logger();

  Future<void> _onFetchOrders(
    FetchOrders event,
    Emitter<OrderState> emit,
  ) async {
    try {
      emit(state.copyWith(status: () => OrderStatus.loading));

      final response = await _repository.getOrders();

      emit(
        state.copyWith(
          status: () => OrderStatus.success,
          orders: () => response.orders,
        ),
      );
    } catch (e) {
      _log.e('OrderBloc::_onFetchOrders::Error: $e');

      emit(
        state.copyWith(
          status: () => OrderStatus.failure,
          message: () => e.toString(),
        ),
      );
    }
  }
}