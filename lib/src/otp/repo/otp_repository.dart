import 'package:gb_lottery/src/common/constants/constansts.dart';
import 'package:gb_lottery/src/common/models/otp_model.dart';
import 'package:gb_lottery/src/common/repos/api_repository.dart';

class OtpRepository {
  final ApiRepository _apiRepository;

  OtpRepository(this._apiRepository);

Future<OtpModel?> verifyOtp({
  required String mobile,
  required String otp,
  String? referralCode, 
}) async {
  try {
    final response = await _apiRepository.postRawRequest(
      url: Constants.api.verifyOtp,
      data: {
        "mobile": mobile,
        "otpCode": otp,
        "referralCode": referralCode?.trim().isNotEmpty == true
        ? referralCode
        : null, 
      },
    );

    print("✅ VERIFY OTP RESPONSE: $response");

    // ✅ Check API success
    if (response['success'] != true) {
      final msg = response['message'] ?? "OTP verification failed";
      print("❌ API ERROR: $msg");
      throw Exception(msg);
    }

    final data = response['data'];

    if (data == null) {
      print("❌ DATA NULL");
      throw Exception("Invalid response from server");
    }

    final user = data['user'] ?? {};

    print("✅ TOKEN: ${data['access_token']}");
    print("✅ USER ID: ${user['id']}");
    print("✅ MOBILE: ${user['mobile']}");

    return OtpModel(
      token: data['access_token'] ?? "",
      verified: true,
      userId: user['id'] ?? "",
      mobile: user['mobile'] ?? "",
      name: user['name'] ?? "",
      isNewUser: (user['name'] == null || user['name'].toString().isEmpty),
    );

  } catch (e) {
    print("❌ VERIFY OTP ERROR: $e");
    rethrow;
  }
}
}

