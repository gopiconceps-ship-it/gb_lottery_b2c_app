part of 'lottery_cart_bloc.dart';

abstract class LotteryCartEvent extends Equatable {
  const LotteryCartEvent();
  @override
  List<Object?> get props => [];
}

class AddToCart extends LotteryCartEvent {
  final SelectedLotteryNumber item;
  const AddToCart(this.item);
  @override
  List<Object?> get props => [item];
}

class AddMultipleToCart extends LotteryCartEvent {
  final List<SelectedLotteryNumber> items;
  const AddMultipleToCart(this.items);
  @override
  List<Object?> get props => [items];
}

class RemoveFromCart extends LotteryCartEvent {
  final int index;
  const RemoveFromCart(this.index);
  @override
  List<Object?> get props => [index];
}

class ClearCart extends LotteryCartEvent {}

class ToggleCartVisibility extends LotteryCartEvent {
  final bool? visible;
  const ToggleCartVisibility({this.visible});
  @override
  List<Object?> get props => [visible];
}

class CheckoutCart extends LotteryCartEvent {
  final String lotteryId;
  final String drawId;
  final String timeSlot;
  final String drawDate;
  final String userType;
  final String? customerId;
  final String? customerName;
  final String? customerMobile;

  const CheckoutCart({
    required this.lotteryId,
    required this.drawId,
    required this.timeSlot,
    required this.drawDate,
    required this.userType,
    this.customerId,
    this.customerName,
    this.customerMobile,
  });

  @override
  List<Object?> get props => [
    lotteryId,
    drawId,
    timeSlot,
    drawDate,
    userType,
    customerId,
    customerName,
    customerMobile,
  ];
}

class UpdateCartItem extends LotteryCartEvent {
  final int index;
  final SelectedLotteryNumber item;
  const UpdateCartItem(this.index, this.item);
  @override
  List<Object?> get props => [index, item];
}

class LoadCart extends LotteryCartEvent {}


class HideCart extends LotteryCartEvent {}