import 'package:equatable/equatable.dart';
import 'package:gb_lottery/src/common/models/lottery_game_model.dart';

class LotteryModel extends Equatable {
  final String id;
  final String drawName;
  final int cutoffTime;
  final String type;
  final String stateName;
  final List<String> days;
  final List<String> drawTimes;
  final String? drawDate;
  final List<LotteryGameModel> games;

  const LotteryModel({
    required this.id,
    required this.drawName,
    required this.cutoffTime,
    required this.type,
    required this.stateName,
    required this.days,
    required this.drawTimes,
    this.drawDate,
    required this.games,
  });

  factory LotteryModel.fromJson(Map<String, dynamic> json) {
    // Robust parsing for days (handles strings, lists, and maps)
    List<String> parsedDays = [];
    final rawDays = json['days'];
    if (rawDays is String) {
      parsedDays = [rawDays.toUpperCase().trim()];
    } else if (rawDays is List) {
      parsedDays = rawDays.map<String>((e) {
        if (e is Map) {
          return (e['day'] ?? e['name'] ?? e.toString())
              .toString()
              .toUpperCase()
              .trim();
        }
        return e.toString().toUpperCase().trim();
      }).toList();
    }

    // Robust parsing for drawTimes (handles strings, lists, and maps)
    List<String> parsedTimes = [];
    final rawTimes = json['drawTimes'];
    if (rawTimes is List) {
      parsedTimes = rawTimes.map<String>((e) {
        if (e is Map) {
          // Prioritize 'time' then 'drawTime' to match latest response
          return (e['time'] ?? e['drawTime'] ?? e['drawTimes'] ?? e.toString())
              .toString();
        }
        return e.toString();
      }).toList();
    }

    return LotteryModel(
      id: json['id']?.toString() ?? '',
      drawName: json['drawName']?.toString() ?? '',
      cutoffTime: json['cutoffTime'] ?? 0,
      type: json['type']?.toString() ?? '',
      stateName: json['stateName']?.toString() ?? '',
      days: parsedDays,
      drawTimes: parsedTimes,
      drawDate: json['drawDate']?.toString(),
      games: (json['games'] as List? ?? [])
          .map((g) => LotteryGameModel.fromJson(g))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'drawName': drawName,
      'cutoffTime': cutoffTime,
      'type': type,
      'stateName': stateName,
      'days': days,
      'drawTimes': drawTimes,
      'drawDate': drawDate,
      'games': games.map((g) => g.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => [
    id,
    drawName,
    cutoffTime,
    type,
    stateName,
    days,
    drawTimes,
    drawDate,
    games,
  ];

  bool get hasABC => games.any((g) => g.isABC);
  bool get hasYZABC => games.any((g) => g.isYZABC);
  bool get hasSpecialSeries => games.any((g) => g.series == 'SPECIAL_SERIES');

  bool isDayAvailable(DateTime date) {
    if (days.isEmpty) return true;

    final weekdayMap = {
      DateTime.monday: ['MON', 'MONDAY', '1'],
      DateTime.tuesday: ['TUE', 'TUESDAY', '2'],
      DateTime.wednesday: ['WED', 'WEDNESDAY', '3'],
      DateTime.thursday: ['THU', 'THURSDAY', '4'],
      DateTime.friday: ['FRI', 'FRIDAY', '5'],
      DateTime.saturday: ['SAT', 'SATURDAY', '6'],
      DateTime.sunday: ['SUN', 'SUNDAY', '7'],
    };

    final currentDayNames = weekdayMap[date.weekday] ?? [];

    return days.any((d) {
      final normalized = d.toUpperCase().trim();

      if (normalized == 'DAILY' ||
          normalized == 'EVERYDAY' ||
          normalized == 'EVERY DAY' ||
          normalized == 'ALL') {
        return true;
      }

      if (normalized == 'TODAY' || normalized == 'TOD') {
        final now = DateTime.now();
        return date.year == now.year &&
            date.month == now.month &&
            date.day == now.day;
      }

      if (normalized.contains(',')) {
        final split = normalized.split(',').map((e) => e.trim());
        return split.any(
          (s) => currentDayNames.any(
            (name) => s.contains(name) || name.contains(s),
          ),
        );
      }

      return currentDayNames.any(
        (name) => normalized.contains(name) || name.contains(normalized),
      );
    });
  }

  DateTime getNextAvailableDate(DateTime startDate) {
    DateTime date = startDate;
    for (int i = 0; i < 14; i++) {
      if (isDayAvailable(date)) return date;
      date = date.add(const Duration(days: 1));
    }
    return startDate;
  }
}
