part of 'game_history_bloc.dart';

enum OrderStatus { initial, loading, success, failure }

class OrderState extends Equatable {
  final OrderStatus status;
  final List<Order> orders;
  final String message;

  const OrderState({
    required this.status,
    required this.orders,
    required this.message,
  });

  factory OrderState.initial() {
    return const OrderState(
      status: OrderStatus.initial,
      orders: [],
      message: '',
    );
  }

  OrderState copyWith({
    OrderStatus Function()? status,
    List<Order> Function()? orders,
    String Function()? message,
  }) {
    return OrderState(
      status: status != null ? status() : this.status,
      orders: orders != null ? orders() : this.orders,
      message: message != null ? message() : this.message,
    );
  }

  @override
  List<Object?> get props => [status, orders, message];
}