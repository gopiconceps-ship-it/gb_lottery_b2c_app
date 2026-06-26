import 'package:equatable/equatable.dart';

class LotteryGameModel extends Equatable {
  final String id;
  final String name;
  final int digits;
  final double price;
  final double? discountPrize;
  final double priceAmount;
  final String series;
  final Map<String, dynamic>? serialPrefix;

  const LotteryGameModel({
    required this.id,
    required this.name,
    required this.digits,
    required this.price,
    this.discountPrize,
    required this.priceAmount,
    required this.series,
    this.serialPrefix,
  });

  factory LotteryGameModel.fromJson(Map<String, dynamic> json) {
    return LotteryGameModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      digits: json['digits'] ?? 0,
      price: (json['price'] ?? 0).toDouble(),
      discountPrize: json['discountPrize'] != null
          ? (json['discountPrize']).toDouble()
          : null,
      priceAmount: (json['priceAmount'] ?? 0).toDouble(),
      series: json['series']?.toString() ?? '',
      serialPrefix: json['serialPrefix'] is Map<String, dynamic>
          ? json['serialPrefix']
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'digits': digits,
      'price': price,
      'discountPrize': discountPrize,
      'priceAmount': priceAmount,
      'series': series,
      'serialPrefix': serialPrefix,
    };
  }

  @override
  List<Object?> get props => [
    id,
    name,
    digits,
    price,
    discountPrize,
    priceAmount,
    series,
    serialPrefix,
  ];

  bool get isABC => digits <= 3;
  bool get isYZABC => digits >= 4;
}

class LotteryWithGamesModel extends Equatable {
  final String lotteryId;
  final String drawName;
  final List<LotteryGameModel> games;

  const LotteryWithGamesModel({
    required this.lotteryId,
    required this.drawName,
    required this.games,
  });

  factory LotteryWithGamesModel.fromJson(Map<String, dynamic> json) {
    return LotteryWithGamesModel(
      lotteryId: json['lotteryId']?.toString() ?? '',
      drawName: json['drawName']?.toString() ?? '',
      games: (json['games'] as List? ?? [])
          .map((game) => LotteryGameModel.fromJson(game))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'lotteryId': lotteryId,
      'drawName': drawName,
      'games': games.map((game) => game.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => [lotteryId, drawName, games];
}
