import 'package:gb_lottery/src/common/constants/constansts.dart';
import 'package:gb_lottery/src/common/models/privacy_model.dart';
import 'package:gb_lottery/src/common/repos/api_repository.dart';

class PrivacyRepository {
  final ApiRepository _apiRepository;

  PrivacyRepository(this._apiRepository);

  Future<PrivacyModel?> getPrivacyPolicy() async {
    try {
      await _apiRepository.getRequest(Constants.api.getPrivacyPolicy); // Using new getRequest method
      return PrivacyModel.fromJson({
        'content': 'This is the privacy policy content.',
        'lastUpdated': '2026-03-18',
      });
    } catch (e) {
      rethrow;
    }
  }
}
