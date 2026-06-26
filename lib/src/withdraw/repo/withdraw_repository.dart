import 'package:gb_lottery/src/common/constants/constansts.dart';
import 'package:gb_lottery/src/common/repos/api_repository.dart';

class WithdrawRepository {
  final ApiRepository _apiRepository;

  WithdrawRepository(this._apiRepository);

  /// Simulates a withdraw call.
  Future<void> withdraw({
    required String method,
    required String amount,
  }) async {
    try {
      final value = double.tryParse(amount);
      if (value == null || value <= 0) {
        throw Exception('Enter a valid amount');
      }
      if (value < 100) {
        throw Exception('Minimum withdraw amount is ₹100');
      }

      await _apiRepository.postRequest(
        url: Constants.api.withdraw,
        data: {'method': method, 'amount': amount},
      ); // Using new postRequest method
    } catch (e) {
      rethrow;
    }
  }
}

