import 'package:gb_lottery/src/common/constants/constansts.dart';
import 'package:gb_lottery/src/common/models/kyc_model.dart';
import 'package:gb_lottery/src/common/repos/api_repository.dart';

class KycRepository {
  final ApiRepository _apiRepository;

  KycRepository(this._apiRepository);

  Future<KycModel?> getKycStatus() async {
    try {
      await _apiRepository.getRequest(Constants.api.getKycStatus); // Using new getRequest method
      return const KycModel(id: 'kyc_123', status: 'Pending');
    } catch (e) {
      rethrow;
    }
  }

  Future<KycModel?> submitKyc(String filePath) async {
    try {
      await _apiRepository.postRequest(
        url: Constants.api.submitKyc,
        data: {'filePath': filePath},
      ); // Using new postRequest method
      return const KycModel(id: 'kyc_123', status: 'Submitted');
    } catch (e) {
      rethrow;
    }
  }
}

