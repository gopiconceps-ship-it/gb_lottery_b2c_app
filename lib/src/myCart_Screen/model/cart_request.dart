import 'dart:convert';
import 'package:equatable/equatable.dart';
import 'package:gb_lottery/src/myCart_Screen/model/lottery_cart_item_model.dart';

class CartRequest extends Equatable {
  final String userId;
  final String drawId;
  final List<SelectedLotteryNumber> items;

  const CartRequest({
    required this.userId,
    required this.drawId,
    required this.items,
  });

  factory CartRequest.fromRawJson(String str) =>
      CartRequest.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory CartRequest.fromJson(Map<String, dynamic> json) {
    return CartRequest(
      userId: json["userId"] ?? '',
      drawId: json["drawId"] ?? '',
      items: json["items"] == null
          ? []
          : List<SelectedLotteryNumber>.from(
              json["items"].map((x) => SelectedLotteryNumber.fromJson(x)),
            ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "userId": userId,
      "drawId": drawId,
      "items": items.map((x) => x.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => [userId, drawId, items];
}
