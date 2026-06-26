import 'package:equatable/equatable.dart';

class RegisterModel extends Equatable {
  final String token;
  final String userId;

  const RegisterModel({required this.token, required this.userId});

  RegisterModel copyWith({String? token, String? userId}) {
    return RegisterModel(
      token: token ?? this.token,
      userId: userId ?? this.userId,
    );
  }

  factory RegisterModel.fromJson(Map<String, dynamic> json) {
    return RegisterModel(
      token: json['token'] ?? '',
      userId: json['userId'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {"token": token, "userId": userId};

  factory RegisterModel.empty() {
    return const RegisterModel(token: '', userId: '');
  }

  @override
  List<Object?> get props => [token, userId];
}
