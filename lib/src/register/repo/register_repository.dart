import 'package:dio/dio.dart';
import 'package:gb_lottery/src/common/common.dart';
import 'package:gb_lottery/src/common/constants/constansts.dart';
import 'package:gb_lottery/src/common/models/register_model.dart';
import 'package:gb_lottery/src/common/repos/api_repository.dart';

class RegisterRepository {
  final ApiRepository _apiRepository;
  final PreferencesRepository _preferencesRepository;

  RegisterRepository(this._apiRepository, this._preferencesRepository) {
    print("PreferencesRepo: $_preferencesRepository");
  }

  Future<RegisterModel> register(String name) async {
    try {
      final userId = _preferencesRepository.getPreference(
        Constants.store.USER_ID,
      );

      if (userId == null) {
        throw Exception("USER_ID not found");
      }

      print("USER ID: $userId");

      final response = await _apiRepository.patchRequest(
        url: "/user/$userId",
        data: {"name": name},
      );

      print("REGISTER RESPONSE: $response");

      final data = response['data'];

      return RegisterModel(token: data['access_token'] ?? '', userId: userId);
    } catch (e) {
      print("REGISTER ERROR: $e");
      rethrow;
    }
  }
}
