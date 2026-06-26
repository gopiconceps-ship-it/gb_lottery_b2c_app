import 'package:gb_lottery/src/common/constants/constansts.dart';
import 'package:gb_lottery/src/common/models/terms_conditions_model.dart';
import 'package:gb_lottery/src/common/repos/api_repository.dart';

class TermsConditionsRepository {
  final ApiRepository _apiRepository;

  TermsConditionsRepository(this._apiRepository);

  Future<TermsConditionsModel?> getTermsAndConditions() async {
    try {
      await _apiRepository.getRequest(
        Constants.api.getTermsAndConditions,
      );
      return TermsConditionsModel.fromJson({
        'content': 'By using this app you agree to the Terms and Conditions...',
      });
    } catch (e) {
      rethrow;
    }
  }
}
