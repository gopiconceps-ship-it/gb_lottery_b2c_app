import 'package:gb_lottery/src/app/flavor_config.dart';
import 'package:gb_lottery/src/common/common.dart';
import 'package:gb_lottery/src/common/models/game_history_model.dart';
import 'package:logger/logger.dart';

class OrderRepository {
  final ApiRepository apiRepository;

  /// 🔥 Logger
  final Logger _log = Logger();

  OrderRepository(this.apiRepository);

  Future<OrderResponse> getOrders() async {
    try {
      final url = '/order?page=1&limit=20';

      _log.d("OrderRepository::getOrders::URL => $url");
      _log.d("OrderRepository::getOrders::BASE URL => ${FlavorConfig.instance.secondaryBaseUrl}");

      final response = await apiRepository.getRequest(
        url,
        baseUrl: FlavorConfig.instance.secondaryBaseUrl,
      );

      _log.d("OrderRepository::getOrders::RESPONSE => $response");

      /// ✅ FIXED (no .data)
      return OrderResponse.fromJson(response);
    } catch (e) {
      _log.e("OrderRepository::getOrders::ERROR => $e");
      rethrow;
    }
  }
}