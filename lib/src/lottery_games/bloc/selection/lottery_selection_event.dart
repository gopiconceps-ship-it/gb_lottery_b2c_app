part of 'lottery_selection_bloc.dart';

abstract class LotterySelectionEvent extends Equatable {
  const LotterySelectionEvent();

  @override
  List<Object?> get props => [];
}

class InitializeSelection extends LotterySelectionEvent {}

class SelectLottery extends LotterySelectionEvent {
  final LotteryModel lottery;
  const SelectLottery(this.lottery);

  @override
  List<Object?> get props => [lottery];
}

class SelectTimeSlot extends LotterySelectionEvent {
  final String time;
  const SelectTimeSlot(this.time);

  @override
  List<Object?> get props => [time];
}

class SelectUserType extends LotterySelectionEvent {
  final String userType;
  const SelectUserType(this.userType);

  @override
  List<Object?> get props => [userType];
}



class FetchRounds extends LotterySelectionEvent {
  final String lotteryId;
  final String? date;
  const FetchRounds({required this.lotteryId, this.date});

  @override
  List<Object?> get props => [lotteryId, date];
}

class ResetSelection extends LotterySelectionEvent {}

class LoadSelectionFromCart extends LotterySelectionEvent {
  final SelectedLotteryNumber item;
  final int index;
  final LotteryModel lottery;

  const LoadSelectionFromCart({
    required this.item,
    required this.index,
    required this.lottery,
  });

  @override
  List<Object?> get props => [item, index, lottery];
}
