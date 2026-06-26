import 'package:gb_lottery/src/common/constants/constansts.dart';
import 'package:gb_lottery/src/common/models/wallet_model.dart';
import 'package:gb_lottery/src/common/repos/api_repository.dart';
import 'package:logger/logger.dart';

class WalletRepository {
  final ApiRepository _apiRepository;
  final _log = Logger();

  WalletRepository(this._apiRepository);

  Future<WalletModel?> getWalletDetails() async {
    try {
      final response = await _apiRepository.getRequest(
        Constants.api.getWalletDetails,
      );

      final data = response['data'];
      print("response data: $data");

      return WalletModel(
        totalBalance:
            _parseDouble(data['depositBalance']) +
            _parseDouble(data['winningsBalance']),
        depositBalance: _parseDouble(data['depositBalance']),
        winnings: _parseDouble(data['winningsBalance']),
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<WalletModel> getWallet({int page = 1, int limit = 10}) async {
    try {
      _log.d("WalletRepository::getWallet::Fetching wallet data");

      String url;
      url = Constants.api.getWalletDetails;

      final response = await _apiRepository.getRequest(
        "$url?page=$page&limit=$limit",
      );

      _log.d("WalletRepository::getWallet::Full Response: $response");

      if (response['success'] == true && response['data'] != null) {
        final data = response['data'];

        // Handle case where data might be a direct balance number or a Map
        if (data is Map<String, dynamic>) {
          // If the agent API returns { "wallet": { ... } }
          if (data.containsKey('wallet') &&
              data['wallet'] is Map<String, dynamic>) {
            return WalletModel.fromJson(data['wallet']);
          }
          return WalletModel.fromJson(data);
        } else if (data is num) {
          return WalletModel.empty().copyWith(totalBalance: data.toDouble());
        }

        return WalletModel.fromJson(data);
      } else {
        final errorMsg = response['message'] ?? 'Failed to fetch wallet';
        _log.w("WalletRepository::getWallet::Backend Error: $errorMsg");
        throw Exception(errorMsg);
      }
    } catch (e) {
      _log.e("WalletRepository::getWallet::Exception: $e");
      rethrow;
    }
  }

  double _parseDouble(dynamic value) {
    return double.tryParse(value.toString()) ?? 0.0;
  }
}
