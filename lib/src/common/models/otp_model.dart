import 'package:equatable/equatable.dart';

class OtpModel extends Equatable {
  final String token;
  final bool verified;
  final String userId;
  final String mobile;
  final String name;
  final bool isNewUser;

  const OtpModel({
    required this.token,
    required this.verified,
    required this.userId,
    required this.mobile,
    this.name = '',
    this.isNewUser = false,
  });

  OtpModel copyWith({
    String? token,
    bool? verified,
    String? userId,
    String? mobile,
    String? name,
    bool? isNewUser,
  }) {
    return OtpModel(
      token: token ?? this.token,
      verified: verified ?? this.verified,
      userId: userId ?? this.userId,
      mobile: mobile ?? this.mobile,
      name: name ?? this.name,
      isNewUser: isNewUser ?? this.isNewUser,
    );
  }

  factory OtpModel.fromJson(Map<String, dynamic> json) {
    final user = json['user'] ?? {};

    return OtpModel(
      token: json['access_token'] ?? '',
      verified: true,
      userId: user['id'] ?? '',
      mobile: user['mobile'] ?? '',
      name: user['name'] ?? '',
      isNewUser: (user['name'] == null || user['name'].toString().isEmpty),
    );
  }

  factory OtpModel.empty() {
    return const OtpModel(
      token: '',
      verified: false,
      userId: '',
      mobile: '',
    );
  }

  @override
  List<Object?> get props => [token, verified, userId, mobile, name, isNewUser];
}