import 'package:gb_lottery/src/common/constants/constansts.dart';
import 'package:gb_lottery/src/common/models/suggestion_model.dart';
import 'package:gb_lottery/src/common/repos/api_repository.dart';

class SuggestionRepository {
  final ApiRepository _apiRepository;

  SuggestionRepository(this._apiRepository);

  Future<SuggestionModel?> submitSuggestion(String suggestion) async {
    try {
      await _apiRepository.postRequest(
        url: Constants.api.submitSuggestion,
        data: {'suggestion': suggestion},
      ); // Using new postRequest method
      return SuggestionModel(id: 'sugg_123', text: suggestion);
    } catch (e) {
      rethrow;
    }
  }
}

