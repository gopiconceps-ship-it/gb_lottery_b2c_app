import 'package:equatable/equatable.dart';

class GameModel extends Equatable {
  final String id;
  final String state;
  final String price;
  final String hours;
  final String minutes;
  final String seconds;
  final String image;
  final int cutoffTime; 
  final String type;
  final List<String> days;
  final List<String> drawTimes;
  final String drawDate;
  final String series;
  final String drawName;
  final List<dynamic> rawGames;
  final DateTime? targetDrawTime;

  const GameModel({
    this.id = '',
    required this.state,
    required this.price,
    required this.hours,
    required this.minutes,
    required this.seconds,
    required this.image,
    this.cutoffTime = 0,
    this.type = '',
    this.days = const [],
    this.drawTimes = const [],
    this.drawDate = '',
    this.series = '',
    this.drawName = '',
    this.rawGames = const [],
    this.targetDrawTime,
  });

  GameModel copyWith({
    String? id,
    String? state,
    String? price,
    String? hours,
    String? minutes,
    String? seconds,
    String? image,
    int? cutoffTime,
    String? type,
    List<String>? days,
    List<String>? drawTimes,
    String? drawDate,
    String? series,
    String? drawName,
    List<dynamic>? rawGames,
  }) {
    return GameModel(
      id: id ?? this.id,
      state: state ?? this.state,
      price: price ?? this.price,
      hours: hours ?? this.hours,
      minutes: minutes ?? this.minutes,
      seconds: seconds ?? this.seconds,
      image: image ?? this.image,
      cutoffTime: cutoffTime ?? this.cutoffTime,
      type: type ?? this.type,
      days: days ?? this.days,
      drawTimes: drawTimes ?? this.drawTimes,
      drawDate: drawDate ?? this.drawDate,
      series: series ?? this.series,
      drawName: drawName ?? this.drawName,
      rawGames: rawGames ?? this.rawGames,
    );
  }

  factory GameModel.fromJson(Map<String, dynamic> json) {
    return GameModel(
      id: json['id']?.toString() ?? '',
      state: json['state'] ?? '',
      price: json['price'] ?? '',
      hours: json['hours'] ?? '',
      minutes: json['minutes'] ?? '',
      seconds: json['seconds'] ?? '',
      image: json['image'] ?? '',
      cutoffTime: (json['cutoffTime'] as num?)?.toInt() ?? 0,
      type: json['type'] ?? '',
      days:
          (json['days'] as List?)?.map((e) => e.toString()).toList() ??
          const [],
      drawTimes:
          (json['drawTimes'] as List?)?.map((e) => e.toString()).toList() ??
          const [],
      drawDate: json['drawDate']?.toString() ?? '',
      series: json['series']?.toString() ?? '',
    );
  }

  factory GameModel.fromLotteryJson(Map<String, dynamic> json) {
    final String stateName = json['stateName'] ?? '';
    final String drawName = json['drawName'] ?? '';
    final int cutoffTime = (json['cutoffTime'] as num?)?.toInt() ?? 0;
    final String type = json['type'] ?? '';
    final List<String> days =
        (json['days'] as List?)?.map((e) => e.toString()).toList() ?? const [];
    final List<String> drawTimes = (json['drawTimes'] as List?)?.map((e) {
          if (e is Map) return e['time']?.toString() ?? '';
          return e.toString();
        }).where((time) => time.isNotEmpty).toList() ??
        const [];
    final String drawDate = json['drawDate']?.toString() ?? '';

    String hours = '00h';
    String minutes = '00m';
    String seconds = '00s';
    DateTime? nextDraw;

    if (drawTimes.isNotEmpty) {
      final now = DateTime.now();

      for (var timeStr in drawTimes) {
        final parts = timeStr.split(':');
        if (parts.length >= 2) {
          final drawHour = int.parse(parts[0]);
          final drawMin = int.parse(parts[1]);
          final drawTimeToday = DateTime(
            now.year,
            now.month,
            now.day,
            drawHour,
            drawMin,
          );

          if (drawTimeToday.isAfter(now)) {
            nextDraw = drawTimeToday;
            break;
          }
        }
      }

      // If all draws today are passed, take the first one tomorrow
      if (nextDraw == null) {
        final parts = drawTimes.first.split(':');
        final drawHour = int.parse(parts[0]);
        final drawMin = int.parse(parts[1]);
        nextDraw = DateTime(
          now.year,
          now.month,
          now.day + 1,
          drawHour,
          drawMin,
        );
      }

      final diff = nextDraw.difference(now);
      if (!diff.isNegative) {
        hours = '${diff.inHours.toString().padLeft(2, '0')}h';
        minutes = '${(diff.inMinutes % 60).toString().padLeft(2, '0')}m';
        seconds = '${(diff.inSeconds % 60).toString().padLeft(2, '0')}s';
      }
    }

    return GameModel(
      id: (json['_id'] ?? json['id'])?.toString() ?? '',
      state: stateName,
      price: json['price'] ?? '₹40,000', // Default price if not provided
      hours: hours,
      minutes: minutes,
      seconds: seconds,
      image: _lotteryImageForState(stateName),
      cutoffTime: cutoffTime,
      type: type,
      days: days,
      drawTimes: drawTimes,
      drawDate: drawDate,
      series: json['series']?.toString() ?? '',
      drawName: drawName,
      rawGames: json['games'] as List<dynamic>? ?? const [],
      targetDrawTime: nextDraw,
    );
  }

  static String _lotteryImageForState(String stateName) {
    const stateImages = {
      'Kerala': 'assets/images/icons/state_lottery.webp',
      'Goa': 'assets/images/icons/state_lottery_02.webp',
      'Assam': 'assets/images/icons/state_lottery.webp',
      'Arunachal': 'assets/images/icons/state_lottery_02.webp',
      'Madhya Pradesh': 'assets/images/icons/state_lottery.webp',
    };
    return stateImages[stateName] ?? 'assets/images/icons/state_lottery.webp';
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "state": state,
    "price": price,
    "hours": hours,
    "minutes": minutes,
    "seconds": seconds,
    "image": image,
    "cutoffTime": cutoffTime,
    "type": type,
    "days": days,
    "drawTimes": drawTimes,
    "drawDate": drawDate,
    "series": series,
  };

  factory GameModel.empty() {
    return const GameModel(
      state: '',
      price: '',
      hours: '',
      minutes: '',
      seconds: '',
      image: '',
    );
  }

  @override
  List<Object> get props => [
    id,
    state,
    price,
    hours,
    minutes,
    seconds,
    image,
    cutoffTime,
    type,
    days,
    drawTimes,
    drawDate,
    series,
    drawName,
  ];
}

class LotteryHistoryModel extends Equatable {
  final String state;
  final String date;
  final String time;
  final String a;
  final String b;
  final String c;

  const LotteryHistoryModel({
    required this.state,
    required this.date,
    required this.time,
    required this.a,
    required this.b,
    required this.c,
  });

  LotteryHistoryModel copyWith({
    String? state,
    String? date,
    String? time,
    String? a,
    String? b,
    String? c,
  }) {
    return LotteryHistoryModel(
      state: state ?? this.state,
      date: date ?? this.date,
      time: time ?? this.time,
      a: a ?? this.a,
      b: b ?? this.b,
      c: c ?? this.c,
    );
  }

  factory LotteryHistoryModel.fromJson(Map<String, dynamic> json) {
    return LotteryHistoryModel(
      state: json['state'] ?? '',
      date: json['date'] ?? '',
      time: json['time'] ?? '',
      a: json['a'] ?? '',
      b: json['b'] ?? '',
      c: json['c'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    "state": state,
    "date": date,
    "time": time,
    "a": a,
    "b": b,
    "c": c,
  };

  factory LotteryHistoryModel.empty() {
    return const LotteryHistoryModel(
      state: '',
      date: '',
      time: '',
      a: '',
      b: '',
      c: '',
    );
  }

  @override
  List<Object> get props => [state, date, time, a, b, c];
}

class LotteryWinnerModel extends Equatable {
  final String playerId;
  final String location;
  final String prize;
  final String avatarPath;

  const LotteryWinnerModel({
    required this.playerId,
    required this.location,
    required this.prize,
    required this.avatarPath,
  });

  LotteryWinnerModel copyWith({
    String? playerId,
    String? location,
    String? prize,
    String? avatarPath,
  }) {
    return LotteryWinnerModel(
      playerId: playerId ?? this.playerId,
      location: location ?? this.location,
      prize: prize ?? this.prize,
      avatarPath: avatarPath ?? this.avatarPath,
    );
  }

  factory LotteryWinnerModel.fromJson(Map<String, dynamic> json) {
    return LotteryWinnerModel(
      playerId: json['playerId'] ?? '',
      location: json['location'] ?? '',
      prize: json['prize'] ?? '',
      avatarPath: json['avatarPath'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'playerId': playerId,
    'location': location,
    'prize': prize,
    'avatarPath': avatarPath,
  };

  factory LotteryWinnerModel.empty() {
    return const LotteryWinnerModel(
      playerId: '',
      location: '',
      prize: '',
      avatarPath: '',
    );
  }

  @override
  List<Object> get props => [playerId, location, prize, avatarPath];
}

class LotteryQuickActionModel extends Equatable {
  final String title;
  final String subtitle;
  final String iconPath;

  const LotteryQuickActionModel({
    required this.title,
    required this.subtitle,
    required this.iconPath,
  });

  LotteryQuickActionModel copyWith({
    String? title,
    String? subtitle,
    String? iconPath,
  }) {
    return LotteryQuickActionModel(
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      iconPath: iconPath ?? this.iconPath,
    );
  }

  factory LotteryQuickActionModel.fromJson(Map<String, dynamic> json) {
    return LotteryQuickActionModel(
      title: json['title'] ?? '',
      subtitle: json['subtitle'] ?? '',
      iconPath: json['iconPath'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'subtitle': subtitle,
    'iconPath': iconPath,
  };

  factory LotteryQuickActionModel.empty() {
    return const LotteryQuickActionModel(title: '', subtitle: '', iconPath: '');
  }

  @override
  List<Object> get props => [title, subtitle, iconPath];
}

class LotteryFeatureModel extends Equatable {
  final String label;
  final String imagePath;

  const LotteryFeatureModel({required this.label, required this.imagePath});

  LotteryFeatureModel copyWith({String? label, String? imagePath}) {
    return LotteryFeatureModel(
      label: label ?? this.label,
      imagePath: imagePath ?? this.imagePath,
    );
  }

  factory LotteryFeatureModel.fromJson(Map<String, dynamic> json) {
    return LotteryFeatureModel(
      label: json['label'] ?? '',
      imagePath: json['imagePath'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {'label': label, 'imagePath': imagePath};

  factory LotteryFeatureModel.empty() {
    return const LotteryFeatureModel(label: '', imagePath: '');
  }

  @override
  List<Object> get props => [label, imagePath];
}
