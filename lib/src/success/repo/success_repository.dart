import 'package:gb_lottery/src/common/constants/constansts.dart';
import 'package:gb_lottery/src/common/models/success_model.dart';
import 'package:gb_lottery/src/common/repos/api_repository.dart';

class SuccessRepository {
  final ApiRepository _apiRepository;

  SuccessRepository(this._apiRepository);

  Future<SuccessModel?> getSuccessMessage() async {
    try {
      await _apiRepository.getRequest(
        Constants.api.getSuccessMessage,
      ); // Using new getRequest method
      return SuccessModel.fromJson({
        'message': 'Action completed successfully!',
      });
    } catch (e) {
      rethrow;
    }
  }
}
