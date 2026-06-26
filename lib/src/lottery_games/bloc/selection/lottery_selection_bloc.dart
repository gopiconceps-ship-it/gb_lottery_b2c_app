import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/common/common.dart';

import 'package:gb_lottery/src/common/models/lottery_model.dart';
import 'package:gb_lottery/src/common/models/lottery_round_model.dart';
import 'package:gb_lottery/src/common/services/services_locator.dart';
import 'package:gb_lottery/src/lottery_games/repo/lottery_game_repository.dart';
import 'package:gb_lottery/src/myCart_Screen/model/lottery_cart_item_model.dart';
import 'package:logger/logger.dart';

part 'lottery_selection_event.dart';
part 'lottery_selection_state.dart';

class LotterySelectionBloc
    extends Bloc<LotterySelectionEvent, LotterySelectionState> {
  final LotteryGameRepository _lotteryRepository;
  final _log = Logger();

  LotterySelectionBloc({required LotteryGameRepository lotteryRepository})
    : _lotteryRepository = lotteryRepository,
      super(LotterySelectionState.initial) {
   on<InitializeSelection>((event, emit) {
  emit(LotterySelectionState.initial); // full reset, same as ResetSelection
});
on<LoadSelectionFromCart>((event, emit) {
  emit(
    state.copyWith(
      selectedLottery: () => event.lottery,
      selectedTime: () => event.item.drawTime,
      selectedDate: () => event.item.drawDate,
      editingItem: () => event.item,
      editingIndex: () => event.index,
    ),
  );
  add(FetchRounds(lotteryId: event.lottery.id, date: event.item.drawDate));
});
    on<SelectLottery>((event, emit) {
      _log.d(
        'LotterySelectionBloc::SelectLottery -> ${event.lottery.drawName}',
      );
      final upcomingTime = _getUpcomingTimeSlot(event.lottery);

      final effectiveDate = _calculateEffectiveDate(
        event.lottery,
        upcomingTime,
      );

      emit(
        state.copyWith(
          selectedLottery: () => event.lottery,
          selectedTime: () => upcomingTime,
          selectedDate: () => effectiveDate,
          status: () => LotterySelectionStatus.loading,
        ),
      );

      // Fetch rounds for the selected lottery and date
      add(FetchRounds(lotteryId: event.lottery.id, date: effectiveDate));
    });

    on<SelectTimeSlot>((event, emit) {
      final effectiveDate = _calculateEffectiveDate(
        state.selectedLottery,
        event.time,
      );

      LotteryRoundModel? round;
      if (state.rounds.isNotEmpty) {
        try {
          round = state.rounds.firstWhere((r) => r.drawTime == event.time);
        } catch (_) {
          round = state.selectedRound ?? state.rounds.first;
        }
      } else {
        round = state.selectedRound;
      }

      emit(
        state.copyWith(
          selectedTime: () => event.time,
          selectedDate: () => state.selectedDate ?? effectiveDate,
          selectedRound: () => round,
        ),
      );

      // If date changed due to time slot passing, fetch rounds for next day
      if (state.selectedDate != null &&
    effectiveDate != state.selectedDate &&
    state.selectedLottery != null) {
        add(
          FetchRounds(
            lotteryId: state.selectedLottery!.id,
            date: effectiveDate,
          ),
        );
      }
    });

    on<FetchRounds>((event, emit) async {
      emit(state.copyWith(status: () => LotterySelectionStatus.loading));
      try {
        final isSpecial =
            state.selectedLottery?.type.toUpperCase() == "SPECIAL";
        final response = await _lotteryRepository.getRounds(
          event.lotteryId,
          date: isSpecial ? null : event.date,
        );

        // Find matching round for currently selected time
        LotteryRoundModel? matchingRound;
        if (state.selectedTime != null && response.rounds.isNotEmpty) {
          try {
            matchingRound = response.rounds.firstWhere(
              (r) => r.drawTime == state.selectedTime,
            );
          } catch (_) {
            matchingRound = response.rounds.first;
          }
        } else if (response.rounds.isNotEmpty) {
          matchingRound = response.rounds.first;
        }

        emit(
          state.copyWith(
            rounds: () => response.rounds,
            selectedRound: () => matchingRound,
            selectedDate: () => response.date,
            status: () => LotterySelectionStatus.success,
          ),
        );

        // If after fetching rounds, we find that all today's rounds are completed,
        // the API might already return next day's date/rounds if we didn't pass a date.
        // But if we passed a date and all are completed, the UI logic should handle it.
      } catch (e) {
        _log.e("LotterySelectionBloc::FetchRounds::Error: $e");
        emit(state.copyWith(status: () => LotterySelectionStatus.failure));
      }
    });

    // on<ResetSelection>((event, emit) {
    //   emit(state.copyWith(
    //     editingItem: () => null,
    //     editingIndex: () => null,
    //     resetSecret: () => state.resetSecret + 1,
    //   ));
    // });
    on<ResetSelection>((event, emit) {
      emit(LotterySelectionState.initial);
    });

    // on<LoadSelectionFromCart>((event, emit) {
    //   _log.i(
    //     "LotterySelectionBloc::LoadSelectionFromCart -> ${event.item.label}",
    //   );

    //   final String userType = event.item.userType.toUpperCase() == "MYSELF"
    //       ? "Myself"
    //       : "Customer";

    //   emit(
    //     state.copyWith(
    //       selectedLottery: () => event.lottery,

    //       selectedType: () => userType,
    //       selectedTime: () => event.item.drawTime,
    //       selectedDate: () => event.item.drawDate,
    //       editingItem: () => event.item,
    //       editingIndex: () => event.index,
    //       status: () => LotterySelectionStatus.loading,
    //     ),
    //   );

    //   // Fetch rounds for the selected state
    //   add(FetchRounds(lotteryId: event.lottery.id, date: event.item.drawDate));
    // });
  }

  String _calculateEffectiveDate(LotteryModel? lottery, String? timeSlot) {
    if (lottery == null) {
      return DateTime.now().toIso8601String().split('T').first;
    }

    if (lottery.type.toUpperCase() == "SPECIAL") {
      if (lottery.drawDate != null && lottery.drawDate!.isNotEmpty) {
        try {
          final parsed = DateTime.parse(lottery.drawDate!);
          return "${parsed.year}-${parsed.month.toString().padLeft(2, '0')}-${parsed.day.toString().padLeft(2, '0')}";
        } catch (_) {
          return lottery.drawDate!;
        }
      }
    }

    final now = DateTime.now();
    DateTime drawDate =
        (lottery.drawDate != null && lottery.drawDate!.isNotEmpty)
        ? DateTime.parse(lottery.drawDate!)
        : DateTime(now.year, now.month, now.day);

    _log.d(
      "LotterySelectionBloc::_calculateEffectiveDate -> Initial drawDate: $drawDate, Now: $now",
    );

    // 1. Ensure the starting date is an available day for this lottery
    if (!lottery.isDayAvailable(drawDate)) {
      final oldDate = drawDate;
      drawDate = lottery.getNextAvailableDate(
        drawDate.add(const Duration(days: 1)),
      );
      _log.d(
        "LotterySelectionBloc::_calculateEffectiveDate -> Day $oldDate not available. Jumped to $drawDate",
      );
    }

    // 2. If it's today, check if the specific time slot has passed
    if (timeSlot != null) {
      final timeParts = timeSlot.split(':');
      if (timeParts.length >= 2) {
        final hour = int.tryParse(timeParts[0]) ?? 0;
        final minute = int.tryParse(timeParts[1]) ?? 0;

        final drawDateTime = DateTime(
          drawDate.year,
          drawDate.month,
          drawDate.day,
          hour,
          minute,
        );

        // If the draw time (minus cutoff) has passed, move to the NEXT available day
        if (drawDateTime
            .subtract(Duration(minutes: lottery.cutoffTime))
            .isBefore(now)) {
          final oldDate = drawDate;
          drawDate = lottery.getNextAvailableDate(
            drawDate.add(const Duration(days: 1)),
          );
          _log.d(
            "LotterySelectionBloc::_calculateEffectiveDate -> Time $timeSlot on $oldDate has passed. Jumped to $drawDate",
          );
        }
      }
    }

    final result =
        "${drawDate.year}-${drawDate.month.toString().padLeft(2, '0')}-${drawDate.day.toString().padLeft(2, '0')}";
    _log.d(
      "LotterySelectionBloc::_calculateEffectiveDate -> Final Effective Date: $result",
    );
    return result;
  }

  String? _getUpcomingTimeSlot(LotteryModel lottery) {
    if (lottery.drawTimes.isEmpty) return null;

    if (lottery.type.toUpperCase() == "SPECIAL") {
      return lottery.drawTimes.first;
    }

    final now = DateTime.now();
    final cutoffMinutes = lottery.cutoffTime;

    // If today is not an available day, return the first slot (it will be for the next available day)
    if (!lottery.isDayAvailable(now)) {
      _log.d(
        "LotterySelectionBloc::_getUpcomingTimeSlot -> Today not available. Using first slot: ${lottery.drawTimes.first}",
      );
      return lottery.drawTimes.first;
    }

    final upcoming = lottery.drawTimes.where((timeStr) {
      final parts = timeStr.split(':');
      if (parts.length < 2) return false;

      final hour = int.tryParse(parts[0]) ?? 0;
      final minute = int.tryParse(parts[1]) ?? 0;

      final drawTime = DateTime(now.year, now.month, now.day, hour, minute);
      final cutoffTime = drawTime.subtract(Duration(minutes: cutoffMinutes));

      return cutoffTime.isAfter(now);
    }).toList();

    if (upcoming.isEmpty) {
      _log.d(
        "LotterySelectionBloc::_getUpcomingTimeSlot -> All slots for today passed. Using first slot: ${lottery.drawTimes.first}",
      );
      return lottery.drawTimes.first; // Return first slot of next available day
    }

    _log.d(
      "LotterySelectionBloc::_getUpcomingTimeSlot -> Found upcoming slot: ${upcoming.first}",
    );
    return upcoming.first;
  }
}
