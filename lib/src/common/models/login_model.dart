import 'package:equatable/equatable.dart';

class LoginModel extends Equatable {
  final String token;
  final String userId;

  const LoginModel({required this.token, required this.userId});

  LoginModel copyWith({String? token, String? userId}) {
    return LoginModel(
      token: token ?? this.token,
      userId: userId ?? this.userId,
    );
  }

  factory LoginModel.fromJson(Map<String, dynamic> json) {
    return LoginModel(token: json['token'] ?? '', userId: json['userId'] ?? '');
  }

  Map<String, dynamic> toJson() => {"token": token, "userId": userId};

  factory LoginModel.empty() {
    return const LoginModel(token: '', userId: '');
  }

  @override
  List<Object?> get props => [token, userId];
}
