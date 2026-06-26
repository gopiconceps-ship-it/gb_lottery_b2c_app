import 'package:gb_lottery/src/myCart_Screen/model/cart_request.dart';

import '../model/lottery_cart_item_model.dart';

class CartRequestHelper {
  static List<CartRequest> generateGroupedCartRequests({
    required String userId,
    required List<SelectedLotteryNumber> items,
  }) {
    final Map<String, List<SelectedLotteryNumber>> grouped = {};

    for (final item in items) {
      final drawId = item.drawId ?? "";

      if (drawId.isEmpty) continue;

      if (!grouped.containsKey(drawId)) {
        grouped[drawId] = [];
      }

      grouped[drawId]!.add(item);
    }

    return grouped.entries.map((entry) {
      return CartRequest(userId: userId, drawId: entry.key, items: entry.value);
    }).toList();
  }
}
