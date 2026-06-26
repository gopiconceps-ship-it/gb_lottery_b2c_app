import 'dart:convert';
import 'dart:math';

import 'package:gb_lottery/src/app/flavor_config.dart';
import 'package:gb_lottery/src/common/constants/constansts.dart';
import 'package:gb_lottery/src/common/repos/api_repository.dart';
import 'package:gb_lottery/src/myCart_Screen/model/cart_request.dart';
import 'package:gb_lottery/src/myCart_Screen/model/lottery_cart_item_model.dart';
import 'package:logger/logger.dart';

import '../../common/repos/preferences_repository.dart';

class LotteryCartRepository {
  final ApiRepository _apiRepository;
  final PreferencesRepository _prefs;
  final Logger _log = Logger();

  LotteryCartRepository(this._apiRepository, this._prefs);

  /// Helper to safely format and append +91 to mobile numbers if missing
  String _formatMobile(String? mobile) {
    if (mobile == null || mobile.trim().isEmpty) return "";
    final trimmed = mobile.trim();
    if (trimmed.startsWith("+91")) return trimmed;
    if (trimmed.startsWith("91") && trimmed.length == 12) return "+$trimmed";
    return "+91$trimmed";
  }

  /// Submits the cart for checkout using the bulk ordering API.
  Future<Map<String, dynamic>> checkout({
    required String userType,
    required String loginUserId,

    required List<SelectedLotteryNumber> items,
  }) async {
    try {
      if (items.isEmpty) {
        throw Exception("Cart is empty");
      }

      // Group items by (lotteryId, drawId, drawDate, drawTime)
      // Since different lotteries or draws require separate order objects in bulk
      final Map<String, List<SelectedLotteryNumber>> ordersGrouped = {};

      for (final item in items) {
        final key =
            "${item.lotteryId}_${item.drawId}_${item.drawDate}_${item.drawTime}";
        ordersGrouped.putIfAbsent(key, () => []).add(item);
      }

      final List<Map<String, dynamic>> ordersPayload = [];
      int orderCounter = 1;

      for (final entry in ordersGrouped.entries) {
        final groupItems = entry.value;
        final first = groupItems.first;

        // Group tickets within this order by gameId
        final Map<String, List<Map<String, dynamic>>> ticketsByGame = {};
        for (final item in groupItems) {
          ticketsByGame.putIfAbsent(item.gameId, () => []).add({
            "label": item.label,
            "quantity": item.quantity,
          });
        }

        final List<Map<String, dynamic>> itemsPayload = ticketsByGame.entries
            .map((e) {
              return {"gameId": e.key, "tickets": e.value};
            })
            .toList();

        final String orderId = _generateOrderId(orderCounter);
        final String actorUserId = loginUserId;
        final String userName =
            _prefs.getPreference(Constants.store.USER_NAME)?.toString() ?? "";

        String drawDateFormatted = first.drawDate;
        if (drawDateFormatted.contains('T')) {
          drawDateFormatted = drawDateFormatted.split('T').first;
        }

        if (drawDateFormatted.toLowerCase().contains("upcoming") ||
            drawDateFormatted.isEmpty) {
          final drawId = first.drawId;
          if (drawId != null && drawId.length >= 8) {
            final prefix8 = drawId.substring(0, 8);
            if (RegExp(r'^\d{8}$').hasMatch(prefix8)) {
              final yyyy = prefix8.substring(0, 4);
              final mm = prefix8.substring(4, 6);
              final dd = prefix8.substring(6, 8);
              drawDateFormatted = "$yyyy-$mm-$dd";
            }
          }
          if (drawDateFormatted.toLowerCase().contains("upcoming") ||
              drawDateFormatted.isEmpty) {
            final now = DateTime.now();
            drawDateFormatted =
                "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
          }
        }

        final Map<String, dynamic> orderObj = {
          "requestName": "Order $orderCounter",
          "orderId": orderId,
          "drawId": first.drawId ?? "",
          "userId": actorUserId,
          "customerId": (first.userType.toLowerCase() == "customer")
              ? (first.customerId ?? "")
              : "",
          "lotteryId": first.lotteryId,

          "drawDate": drawDateFormatted,
          "drawTime": first.drawTime,
          "currency": "INR",
          "timestamp": DateTime.now().toUtc().toIso8601String(),
          "items": itemsPayload,
          "meta": {
            "user": {
              "name": userName,
              "mobile": first.customerMobile != null
                  ? _formatMobile(first.customerMobile)
                  : "",
              "id": (first.userType.toLowerCase() == "customer")
                  ? (first.customerId ?? "")
                  : (loginUserId),
            },
            "dealer": {"id": loginUserId},
          },
        };

        ordersPayload.add(orderObj);
        orderCounter++;
      }

      final Map<String, dynamic> payload = {"orders": ordersPayload};
      print("========== CHECKOUT API REQUEST ==========");
      print("URL : ${FlavorConfig.instance.secondaryBaseUrl}/order/bulk");

      print("PAYLOAD :");
      print(jsonEncode(payload));

      print("==========================================");
      print("LotteryCartRepository::checkout::BulkPayload: $payload");

      final Map<String, dynamic> headers = {
        "x-actor-type": "DEALER_CLIENT",
        "x-actor-id": loginUserId,
      };

      final response = await _apiRepository.postRequest(
        url: "/order/bulk",
        data: payload,
        isRaw: true,
        baseUrl: FlavorConfig.instance.secondaryBaseUrl,
        headers: headers,
      );
      print("========== CHECKOUT API RESPONSE ==========");
      print(jsonEncode(response));
      print("===========================================");

      if (response['success'] == true) {
        return response;
      } else {
        throw Exception(response['message'] ?? "Checkout failed");
      }
    } catch (e) {
      _log.e("LotteryCartRepository::checkout::Error: $e");
      _log.d("========== CHECKOUT ERROR ==========");
      _log.d(e.toString());
      _log.d("====================================");
      rethrow;
    }
  }

  /// Adds or updates an item in the server-side cart.
  Future<void> addToCartServer(
    List<SelectedLotteryNumber> processedItems,
    String userId,
  ) async {
    try {
      if (processedItems.isEmpty) return;

      final Map<String, List<SelectedLotteryNumber>> grouped = {};

      for (final item in processedItems) {
        final drawId = item.drawId ?? "";

        if (drawId.isEmpty) continue;

        grouped.putIfAbsent(drawId, () => []);

        grouped[drawId]!.add(item);
      }

      final payloads = grouped.entries.map((entry) {
        return CartRequest(
          userId: userId,
          drawId: entry.key,
          items: entry.value,
        );
      }).toList();

      final headers = {"x-actor-type": "DEALER_CLIENT", "x-actor-id": userId};

      await _apiRepository.postListRequest(
        url: Constants.api.addToCart,
        data: payloads.map((e) => e.toJson()).toList(),
        isRaw: true,
        baseUrl: FlavorConfig.instance.secondaryBaseUrl,
        headers: headers,
      );
    } catch (e) {
      _log.e("LotteryCartRepository::addToCartServer::Error: $e");
      rethrow;
    }
  }

  /// Updates an item in the server-side cart.
  Future<void> updateCartServer(
    SelectedLotteryNumber item,
    String userId,
  ) async {
    try {
      final payload = item.toJson();
      payload['userId'] = userId;

      final Map<String, dynamic> headers = {
        "x-actor-type": "DEALER_CLIENT",
        "x-actor-id": userId,
      };

      await _apiRepository.postRequest(
        url: Constants.api.updateCart,
        data: payload,
        isRaw: true,
        baseUrl: FlavorConfig.instance.secondaryBaseUrl,
        headers: headers,
      );
    } catch (e) {
      _log.e("LotteryCartRepository::updateCartServer::Error: $e");
      rethrow;
    }
  }

  /// Removes an item from the server-side cart.
  Future<void> removeFromCartServer(
    SelectedLotteryNumber item,
    String userId,
  ) async {
    try {
      if (userId.isEmpty || (item.drawId ?? "").isEmpty) {
        throw Exception("drawId or userId is empty");
      }

      final headers = {"x-actor-type": "DEALER_CLIENT", "x-actor-id": userId};

      final url = Uri(
        path: "/cart",
        queryParameters: {"drawId": item.drawId, "userId": userId},
      ).toString();
      _log.d("========== REMOVE ITEM REQUEST ==========");
      _log.d("USER ID : $userId");
      _log.d("DRAW ID : ${item.drawId}");
      _log.d("LABEL   : ${item.label}");
      _log.d("GAME ID : ${item.gameId}");
      _log.d("FULL ITEM:");
      _log.d(jsonEncode(item.toJson()));
      _log.d("=========================================");
      final response = await _apiRepository.deleteRequest(
        url: url,
        baseUrl: FlavorConfig.instance.secondaryBaseUrl,
        headers: headers,
      );
      _log.d("========== REMOVE ITEM RESPONSE ==========");
      _log.d(jsonEncode(response));
      _log.d("==========================================");
      _log.i("REMOVE CART RESPONSE: $response");
    } catch (e) {
      _log.e("removeFromCartServer Error: $e");
      rethrow;
    }
  }

 Future<void> clearCartServer(String userId) async {
  try {
    final headers = {"x-actor-type": "DEALER_CLIENT", "x-actor-id": userId};

    final response = await _apiRepository.deleteRequest(
      url: "/cart/clear/$userId",
      baseUrl: FlavorConfig.instance.secondaryBaseUrl,
      headers: headers,
    );

    // Parse response: {"success": true, "data": {"deletedCount": 0}}
    if (response != null && response['success'] == true) {
      final deletedCount = response['data']?['deletedCount'] ?? 0;
      _log.i("clearCartServer: cleared $deletedCount carts for $userId");
    } else {
      throw Exception(response?['message'] ?? "Failed to clear cart");
    }
  } catch (e) {
    _log.e("clearCartServer Error: $e");
    rethrow;
  }
}

  /// Fetches all cart items for a specific user from the server.
  Future<List<SelectedLotteryNumber>> getCartServer(String userId) async {
    try {
      final headers = {"x-actor-type": "DEALER_CLIENT", "x-actor-id": userId};

      final response = await _apiRepository.getRequest(
        "${Constants.api.getCartItems}/$userId",
        baseUrl: FlavorConfig.instance.secondaryBaseUrl,
        headers: headers,
      );
      _log.d("=========== SERVER RAW RESPONSE ===========");
      _log.d(jsonEncode(response));
      _log.d("===========================================");
      final List<SelectedLotteryNumber> items = [];

      final data = response is Map ? response['data'] : response;

      if (data is List) {
        for (final cart in data) {
          final itemList = cart['items'];
          if (itemList is List) {
            for (final item in itemList) {
              final model = SelectedLotteryNumber.fromJson(item);
              if (model.label.isNotEmpty && model.gameId.isNotEmpty) {
                items.add(model);
              }
            }
          }
        }
      }

      return items;
    } catch (e) {
      _log.e("getCartServer Error: $e");
      return [];
    }
  }

  /// Fetches cart items for a specific draw and user from the server.
  Future<List<SelectedLotteryNumber>> getCartByDrawServer(
    String userId,
    String drawId,
  ) async {
    try {
      final Map<String, dynamic> headers = {
        "x-actor-type": "DEALER_CLIENT",
        "x-actor-id": userId,
      };

      final response = await _apiRepository.getRequest(
        Constants.api.getCartItems,
        queryParameters: {'drawId': drawId, 'userId': userId},
        baseUrl: FlavorConfig.instance.secondaryBaseUrl,
        headers: headers,
      );

      if (response != null && response['data'] is List) {
        final List list = response['data'];
        return list.map((e) => SelectedLotteryNumber.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      _log.e("LotteryCartRepository::getCartByDrawServer::Error: $e");
      return [];
    }
  }

  String _generateOrderId(int index) {
    String yy = (DateTime.now().year % 100).toString().padLeft(2, '0');
    String mm = DateTime.now().month.toString().padLeft(2, '0');
    String dd = DateTime.now().day.toString().padLeft(2, '0');
    String xxxx = Random().nextInt(10000).toString().padLeft(4, '0');
    return "$yy$mm$dd$xxxx-$index";
  }
}
