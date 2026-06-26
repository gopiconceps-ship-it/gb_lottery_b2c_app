import 'package:gb_lottery/src/common/constants/constansts.dart';
import 'package:gb_lottery/src/common/models/my_account_model.dart';
import 'package:gb_lottery/src/common/repos/api_repository.dart';
import 'package:gb_lottery/src/common/repos/preferences_repository.dart';

class MyAccountRepository {
  final ApiRepository _apiRepository;
  final PreferencesRepository _preferencesRepository;

  MyAccountRepository(this._apiRepository, this._preferencesRepository);

  // Future<MyAccountModel?> getAccountDetails() async {
  //   try {
  //     await _apiRepository.getRequest(
  //       Constants.api.getAccountDetails,
  //     ); // Using new getRequest method
  //     return const MyAccountModel(
  //       id: 'user780',
  //       name: 'John Doe',
  //       email: 'johndoe@example.com',
  //       phoneNumber: '+91 7802013615',
  //       avatarPath: 'assets/images/myAccount/avatar_icons/a1.webp',
  //     );
  //   } catch (e) {
  //     rethrow;
  //   }
  // }
 Future<MyAccountModel?> getAccountDetails() async {
  try {
     final userId = _preferencesRepository.getPreference(
        Constants.store.USER_ID,
      );

print("userrrr: $userId");
    final url = "${Constants.api.getAccountDetails}/$userId";

    final response = await _apiRepository.getRequest(url);

    final data = response['data'];
    print("dataaaaaa: $data");

    return MyAccountModel.fromJson(data);
  } catch (e) {
    rethrow;
  }
}
Future<MyAccountModel?> updateUsername(String name) async {
  try {
    final userId = _preferencesRepository.getPreference(
      Constants.store.USER_ID,
    );

    final response = await _apiRepository.patchRequest(
      url: "/user/$userId",
      data: {"name": name},
    );

    final data = response['data'];
    print("updated name: $data");

    return MyAccountModel.fromJson(data);
  } catch (e) {
    rethrow;
  }
}
}
