import 'package:equatable/equatable.dart';

class SelectedLotteryNumber extends Equatable {
  final String label;
  final String price;
  final int quantity;
  final String lotteryId;
  final String gameId;
  final String drawTime;
  final String? drawId;
  final double unitPrice;
  final int digits;
  final String drawDate;
  final String lotteryName; // "Dear Lottery"
  final String stateName; // "Sikkim"

  // Customer Context
  final String? customerId;
  final String? customerName;
  final String? customerMobile;
  final String userType; // "myself" or "customer"

  const SelectedLotteryNumber({
    required this.label,
    required this.price,
    required this.quantity,
    required this.lotteryId,
    required this.gameId,
    required this.drawTime,
    this.drawId,
    required this.unitPrice,
    required this.digits,
    required this.drawDate,
    required this.lotteryName,
    required this.stateName,
    this.customerId,
    this.customerName,
    this.customerMobile,
    required this.userType,
  });

  Map<String, dynamic> toJson() {
    String formattedDate = drawDate;
    if (formattedDate.contains('T')) {
      formattedDate = formattedDate.split('T').first;
    }

    if (formattedDate.toLowerCase().contains("upcoming") ||
        formattedDate.isEmpty) {
      if (drawId != null && drawId!.length >= 8) {
        final prefix8 = drawId!.substring(0, 8);
        if (RegExp(r'^\d{8}$').hasMatch(prefix8)) {
          final yyyy = prefix8.substring(0, 4);
          final mm = prefix8.substring(4, 6);
          final dd = prefix8.substring(6, 8);
          formattedDate = "$yyyy-$mm-$dd";
        }
      }
      if (formattedDate.toLowerCase().contains("upcoming") ||
          formattedDate.isEmpty) {
        final now = DateTime.now();
        formattedDate =
            "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
      }
    }

    return {
      'label': label,
      'price': price,
      'quantity': quantity,
      'lotteryId': lotteryId,
      'gameId': gameId,
      'drawTime': drawTime,
      'drawId': drawId,
      'unitPrice': unitPrice,
      'digits': digits,
      'drawDate': formattedDate,
      'lotteryName': lotteryName,
      'stateName': stateName,
      'customerId': customerId,
      'customerName': customerName,
      'customerMobile': customerMobile,
      'userType': userType,
    };
  }

  factory SelectedLotteryNumber.fromJson(Map<String, dynamic> json) {
    String rawDate = json['drawDate'] ?? '';
    if (rawDate.contains('T')) {
      rawDate = rawDate.split('T').first;
    }
    return SelectedLotteryNumber(
      label: json['label'] ?? '',
      price: json['price'] ?? '',
      quantity: json['quantity'] ?? 1,
      lotteryId: json['lotteryId'] ?? '',
      gameId: json['gameId'] ?? '',
      drawTime: json['drawTime'] ?? '',
      drawId: json['drawId'],
      unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0.0,
      digits: json['digits'] ?? 0,
      drawDate: json['drawDate'] ?? '',
      lotteryName: json['lotteryName'] ?? 'Lottery',
      stateName: json['stateName'] ?? '',
      customerId: json['customerId'],
      customerName: json['customerName'],
      customerMobile: json['customerMobile'],
      userType: (json['userType'] ?? 'customer').toString().toLowerCase(),
    );
  }

  @override
  List<Object?> get props => [
    label,
    price,
    quantity,
    lotteryId,
    gameId,
    drawTime,
    drawDate,
    drawId,
    unitPrice,
    digits,
    customerId,
    customerName,
    customerMobile,
    userType,
  ];
}
