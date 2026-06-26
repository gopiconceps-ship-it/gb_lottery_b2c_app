import 'package:equatable/equatable.dart';

class WalletModel extends Equatable {
  final double totalBalance;
  final double depositBalance;
  final double winnings;

  const WalletModel({
    required this.totalBalance,
    required this.depositBalance,
    required this.winnings,
  });

  WalletModel copyWith({
    double? totalBalance,
    double? depositBalance,
    double? winnings,
  }) {
    return WalletModel(
      totalBalance: totalBalance ?? this.totalBalance,
      depositBalance: depositBalance ?? this.depositBalance,
      winnings: winnings ?? this.winnings,
    );
  }

  factory WalletModel.fromJson(Map<String, dynamic> json) {
    return WalletModel(
      totalBalance: (json['totalBalance'] as num?)?.toDouble() ?? 0.0,
      depositBalance: (json['depositBalance'] as num?)?.toDouble() ?? 0.0,
      winnings: (json['winnings'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
    "totalBalance": totalBalance,
    "depositBalance": depositBalance,
    "winnings": winnings,
  };

  factory WalletModel.empty() {
    return const WalletModel(
      totalBalance: 0.0,
      depositBalance: 0.0,
      winnings: 0.0,
    );
  }

  @override
  List<Object?> get props => [totalBalance, depositBalance, winnings];
}
