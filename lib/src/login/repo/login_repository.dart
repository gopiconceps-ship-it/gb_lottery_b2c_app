import 'package:gb_lottery/src/common/common.dart';
import 'package:gb_lottery/src/common/models/login_model.dart';
import 'package:gb_lottery/src/common/repos/api_repository.dart';
import 'package:gb_lottery/src/common/constants/constansts.dart';

class LoginRepository {
  final ApiRepository _apiRepository;
  final PreferencesRepository _preferencesRepository;

  LoginRepository(this._apiRepository, this._preferencesRepository);

  /// Requests an OTP for the given mobile number.
  /// Uses postRawRequest as the authentication service expects a raw mobile payload.
  Future<String> requestOtp({required String mobile}) async {
    try {
      if (mobile.length != 10) {
        throw Exception('Please enter a valid 10-digit mobile number');
      }

      final response = await _apiRepository.postRawRequest(
        url: Constants.api.login,
        data: {"mobile": mobile},
      );

      // Extract OTP from the response (assuming the structure from the previous implementation)
      // Note: In production, OTP is usually sent via SMS, not returned in response.
      final otp = response['data']?['data'] ?? response['data']?['otp'];

      return otp.toString();
    } catch (e) {
      rethrow;
    }
  }

  /// Verifies the OTP and establishes a session.
  Future<LoginModel> loginWithOtp({
    required String mobile,
    required String otp,
  }) async {
    try {
      if (mobile.isEmpty || otp.isEmpty) {
        throw Exception('Mobile and OTP are required');
      }

      final response = await _apiRepository.postRawRequest(
        url: Constants.api.verifyOtp,
        data: {"phone": mobile, "otp": otp},
      );

      if (response['success'] == true) {
        final userData = response['data'] != null
            ? Map<String, dynamic>.from(response['data'])
            : <String, dynamic>{};

        final user = LoginModel.fromJson(userData);

        // Save to Preferences for session management
        if (user.token.isNotEmpty) {
          await _preferencesRepository.setPreference(
            Constants.store.AUTH_TOKEN,
            user.token,
          );
        }
        if (user.userId.isNotEmpty) {
          await _preferencesRepository.setPreference(
            Constants.store.USER_ID,
            user.userId,
          );
        }

        return user;
      } else {
        throw Exception(response['message'] ?? 'Login failed');
      }
    } catch (e) {
      // API common error handling is done in ApiRepository, 
      // but we rethrow for the BLoC to handle specific UI messaging.
      rethrow;
    }
  }

  /// Clears the user session.
  Future<void> logout() async {
    try {
      await _preferencesRepository.removePreference(Constants.store.AUTH_TOKEN);
      await _preferencesRepository.removePreference(Constants.store.USER_ID);
    } catch (e) {
      rethrow;
    }
  }
}