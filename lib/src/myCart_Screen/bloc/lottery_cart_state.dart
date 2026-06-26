part of 'lottery_cart_bloc.dart';

enum LotteryCartStatus {
  initial,
  loading,
  success, // Generic success
  addSuccess,
  updateSuccess,
  checkoutSuccess,
  failure
}

class LotteryCartState extends Equatable {
  final List<SelectedLotteryNumber> items;
  final bool isCartVisible;
  final double totalPrice;
  final int totalCount;
  final LotteryCartStatus status;
  final String message;

  const LotteryCartState({
    required this.items,
    required this.isCartVisible,
    required this.totalPrice,
    required this.totalCount,
    required this.status,
    required this.message,
  });

  static const LotteryCartState initial = LotteryCartState(
    items: [],
    isCartVisible: false,
    totalPrice: 0.0,
    totalCount: 0,
    status: LotteryCartStatus.initial,
    message: "",
  );

  LotteryCartState copyWith({
    List<SelectedLotteryNumber> Function()? items,
    bool Function()? isCartVisible,
    double Function()? totalPrice,
    int Function()? totalCount,
    LotteryCartStatus Function()? status,
    String Function()? message,
  }) {
    return LotteryCartState(
      items: items != null ? items() : this.items,
      isCartVisible: isCartVisible != null ? isCartVisible() : this.isCartVisible,
      totalPrice: totalPrice != null ? totalPrice() : this.totalPrice,
      totalCount: totalCount != null ? totalCount() : this.totalCount,
      status: status != null ? status() : this.status,
      message: message != null ? message() : this.message,
    );
  }

  @override
  List<Object?> get props => [items, isCartVisible, totalPrice, totalCount, status, message];
}
