import 'package:equatable/equatable.dart';

class SuccessModel extends Equatable {
  final String message;

  const SuccessModel({required this.message});

  SuccessModel copyWith({String? message}) {
    return SuccessModel(message: message ?? this.message);
  }

  factory SuccessModel.fromJson(Map<String, dynamic> json) {
    return SuccessModel(message: json['message'] ?? '');
  }

  Map<String, dynamic> toJson() => {"message": message};

  factory SuccessModel.empty() {
    return const SuccessModel(message: '');
  }

  @override
  List<Object?> get props => [message];
}
