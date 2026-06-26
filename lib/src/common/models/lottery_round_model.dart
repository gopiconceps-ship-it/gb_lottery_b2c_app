class LotteryRoundModel {
  final String id;
  final String drawId;
  final String drawTime;
  final String status;
  final int orderCount;
  final List<dynamic> results;
  final String createdAt;

  LotteryRoundModel({
    required this.id,
    required this.drawId,
    required this.drawTime,
    required this.status,
    required this.orderCount,
    required this.results,
    required this.createdAt,
  });

  factory LotteryRoundModel.fromJson(Map<String, dynamic> json) {
    return LotteryRoundModel(
      id: json['id']?.toString() ?? '',
      drawId: json['drawId']?.toString() ?? '',
      drawTime: json['drawTime']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      orderCount: json['orderCount'] ?? 0,
      results: json['results'] as List? ?? [],
      createdAt: json['createdAt']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'drawId': drawId,
      'drawTime': drawTime,
      'status': status,
      'orderCount': orderCount,
      'results': results,
      'createdAt': createdAt,
    };
  }
}

class LotteryRoundsResponse {
  final String lotteryId;
  final String drawName;
  final String date;
  final List<LotteryRoundModel> rounds;

  LotteryRoundsResponse({
    required this.lotteryId,
    required this.drawName,
    required this.date,
    required this.rounds,
  });

  factory LotteryRoundsResponse.fromJson(Map<String, dynamic> json) {
    return LotteryRoundsResponse(
      lotteryId: json['lotteryId']?.toString() ?? '',
      drawName: json['drawName']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      rounds: (json['rounds'] as List? ?? [])
          .map((e) => LotteryRoundModel.fromJson(e))
          .toList(),
    );
  }
}
