import 'package:gb_lottery/src/common/constants/constansts.dart';
import 'package:gb_lottery/src/common/models/responsible_gamings_model.dart';
import 'package:gb_lottery/src/common/repos/api_repository.dart';

class ResponsibleGamingsRepository {
  final ApiRepository _apiRepository;

  ResponsibleGamingsRepository(this._apiRepository);

  Future<ResponsibleGamingsModel?> getGamingsInfo() async {
    try {
      await _apiRepository.getRequest(Constants.api.getGamingsInfo); // Using new getRequest method
      return ResponsibleGamingsModel.fromJson({
        'content': 'Please play responsibly. Know your limits.',
      });
    } catch (e) {
      rethrow;
    }
  }
}
