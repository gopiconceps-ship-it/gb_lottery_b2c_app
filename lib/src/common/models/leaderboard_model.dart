import 'package:equatable/equatable.dart';

class LeaderboardModel extends Equatable {
  final int rank;
  final String userId;
  final String uid;
  final String name;
  final String mobile;
  final int totalWinnings;
  final int highestWin;

  const LeaderboardModel({
    required this.rank,
    required this.userId,
    required this.uid,
    required this.name,
    required this.mobile,
    required this.totalWinnings,
    required this.highestWin,
  });

  LeaderboardModel copyWith({
    int? rank,
    String? userId,
    String? uid,
    String? name,
    String? mobile,
    int? totalWinnings,
    int? highestWin,
  }) {
    return LeaderboardModel(
      rank: rank ?? this.rank,
      userId: userId ?? this.userId,
      uid: uid ?? this.uid,
      name: name ?? this.name,
      mobile: mobile ?? this.mobile,
      totalWinnings: totalWinnings ?? this.totalWinnings,
      highestWin: highestWin ?? this.highestWin,
    );
  }

  factory LeaderboardModel.fromJson(Map<String, dynamic> json) {
    return LeaderboardModel(
      rank: json['rank'] ?? 0,
      userId: json['userId'] ?? '',
      uid: json['uid'] ?? '',
      name: json['name'] ?? '',
      mobile: json['mobile'] ?? '',
      totalWinnings: json['totalWinnings'] ?? 0,
      highestWin: json['highestWin'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        "rank": rank,
        "userId": userId,
        "uid": uid,
        "name": name,
        "mobile": mobile,
        "totalWinnings": totalWinnings,
        "highestWin": highestWin,
      };

  factory LeaderboardModel.empty() {
    return const LeaderboardModel(
      rank: 0,
      userId: '',
      uid: '',
      name: '',
      mobile: '',
      totalWinnings: 0,
      highestWin: 0,
    );
  }

  @override
  List<Object?> get props => [
        rank,
        userId,
        uid,
        name,
        mobile,
        totalWinnings,
        highestWin,
      ];
}