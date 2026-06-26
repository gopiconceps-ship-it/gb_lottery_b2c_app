import 'package:equatable/equatable.dart';

class MyAccountModel extends Equatable {
  final String id;
  final String name;
  final String email;
  final String phoneNumber;
  final String avatarPath;
  final String uid;
  final String referralCode; // 👈 add this

  const MyAccountModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phoneNumber,
    required this.avatarPath,
    required this.uid,
    required this.referralCode,
  });

  MyAccountModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phoneNumber,
    String? avatarPath,
    String? uid,
    String? referralCode,
  }) {
    return MyAccountModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      avatarPath: avatarPath ?? this.avatarPath,
      uid: uid ?? this.uid,
      referralCode: referralCode ?? this.referralCode,
    );
  }

  factory MyAccountModel.fromJson(Map<String, dynamic> json) {
    return MyAccountModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phoneNumber: json['mobile'] ?? '',
      avatarPath: 'assets/images/myAccount/avatar_icons/a1.webp',
      uid: json['uid'] ?? '',
      referralCode: json['referralCode'] ?? '', 
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "email": email,
    "phoneNumber": phoneNumber,
    "avatarPath": avatarPath,
    "uid": uid,
    "referralCode": referralCode, 
  };

  factory MyAccountModel.empty() {
    return const MyAccountModel(
      id: '',
      name: '',
      email: '',
      phoneNumber: '',
      avatarPath: '',
      uid: '',
      referralCode: '', 
    );
  }

  @override
  List<Object?> get props =>
      [id, name, email, phoneNumber, avatarPath, uid, referralCode];
}