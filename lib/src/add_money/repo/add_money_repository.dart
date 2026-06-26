import 'package:dio/dio.dart';
import 'package:gb_lottery/src/common/constants/constansts.dart';
import 'package:gb_lottery/src/common/models/add_money_model.dart';
import 'package:gb_lottery/src/common/repos/api_repository.dart';

class AddMoneyRepository {
  final ApiRepository _apiRepository;

  AddMoneyRepository(this._apiRepository);

  Future<List<PromoModel>> getPromos() async {
    try {
      final response = await _apiRepository.getRequest(Constants.api.getPromos);
      return [
        PromoModel.fromJson({
          'code': 'JEETBONUS',
          'description': 'Get 100% Cashback upto ₹5000 in Bonus wallet.',
          'minDeposit': '₹5000',
          'validity': '2 times per user.',
        }),
      ];
    } catch (e) {
      rethrow;
    }
  }

  // Future<void> proceedToPay({required String amount, String? promoCode}) async {
  //   final value = double.tryParse(amount);
  //   if (value == null || value <= 0) {
  //     throw Exception('Enter a valid amount');
  //   }
  //   if (value < 10) {
  //     throw Exception('Minimum add amount is ₹10');
  //   }

  //   try {
  //     final response = await _apiRepository.postRequest(
  //       url: Constants.api.proceedToPay,
  //       data: {'amount': amount, if (promoCode != null) 'promoCode': promoCode},
  //     );
  //   } catch (e) {
  //     rethrow;
  //   }
  // }

  Future<AddMoneyResponse> proceedToPay({
    required String amount,
    String? promoCode,
  }) async {
    final value = double.tryParse(amount);

    if (value == null || value <= 0) {
      throw Exception('Enter a valid amount');
    }

    final response = await _apiRepository.postRequest(
      url: Constants.api.proceedToPay,
      isRaw: true,
      data: {"amount": value, "description": "Wallet top-up"},
    );

    return AddMoneyResponse.fromJson(response['data']);
  }
}
