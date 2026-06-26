import 'package:gb_lottery/src/common/common.dart';
import 'package:gb_lottery/src/common/models/transactions_model.dart';

class TransactionRepository {
  final ApiRepository _apiRepository;

  TransactionRepository({required ApiRepository apiRepository})
      : _apiRepository = apiRepository;

  Future<List<TransactionModel>> fetchTransactions() async {
    try {
      final response = await _apiRepository.getRequest(Constants.api.getTransactions);
      List list = response['data'];
      return list.map((e) => TransactionModel.fromJson(e)).toList();
    } catch (e) {
      rethrow;
    }
  }
}