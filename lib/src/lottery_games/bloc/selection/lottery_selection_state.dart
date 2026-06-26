part of 'lottery_selection_bloc.dart';

enum LotterySelectionStatus { initial, loading, success, failure }

class LotterySelectionState extends Equatable {
  final LotteryModel? selectedLottery;
  final String? selectedTime;
  final String? selectedDate;
  final String selectedType;

  final List<LotteryRoundModel> rounds;
  final LotteryRoundModel? selectedRound;
  final SelectedLotteryNumber? editingItem;
  final int? editingIndex;
  final int resetSecret;
  final LotterySelectionStatus status;

  const LotterySelectionState({
    this.selectedLottery,
    this.selectedTime,
    this.selectedDate,
    required this.selectedType,

    this.rounds = const [],
    this.selectedRound,
    this.editingItem,
    this.editingIndex,
    this.resetSecret = 0,
    this.status = LotterySelectionStatus.initial,
  });

  static const String initialType = "Myself";

  static const LotterySelectionState initial = LotterySelectionState(
    selectedType: initialType,
    resetSecret: 0,
  );

  LotterySelectionState copyWith({
    LotteryModel? Function()? selectedLottery,
    String? Function()? selectedTime,
    String? Function()? selectedDate,
    String Function()? selectedType,

    List<LotteryRoundModel> Function()? rounds,
    LotteryRoundModel? Function()? selectedRound,
    SelectedLotteryNumber? Function()? editingItem,
    int? Function()? editingIndex,
    int Function()? resetSecret,
    LotterySelectionStatus Function()? status,
  }) {
    return LotterySelectionState(
      selectedLottery:
          selectedLottery != null ? selectedLottery() : this.selectedLottery,
      selectedTime: selectedTime != null ? selectedTime() : this.selectedTime,
      selectedDate: selectedDate != null ? selectedDate() : this.selectedDate,
      selectedType: selectedType != null ? selectedType() : this.selectedType,
     
      rounds: rounds != null ? rounds() : this.rounds,
      selectedRound:
          selectedRound != null ? selectedRound() : this.selectedRound,
      editingItem: editingItem != null ? editingItem() : this.editingItem,
      editingIndex: editingIndex != null ? editingIndex() : this.editingIndex,
      resetSecret: resetSecret != null ? resetSecret() : this.resetSecret,
      status: status != null ? status() : this.status,
    );
  }

  @override
List<Object?> get props => [
  selectedLottery,
  selectedTime,
  selectedDate,
  selectedType,
  rounds,
  selectedRound,
  editingItem,      // ✅ add this
  editingIndex,     // ✅ add this
  resetSecret,
  status,
];
}
