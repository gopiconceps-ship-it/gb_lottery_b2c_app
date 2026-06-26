import 'package:equatable/equatable.dart';

class KycModel extends Equatable {
  final String id;
  final String status;

  const KycModel({required this.id, required this.status});

  KycModel copyWith({String? id, String? status}) {
    return KycModel(id: id ?? this.id, status: status ?? this.status);
  }

  factory KycModel.fromJson(Map<String, dynamic> json) {
    return KycModel(id: json['id'] ?? '', status: json['status'] ?? '');
  }

  Map<String, dynamic> toJson() => {"id": id, "status": status};

  factory KycModel.empty() {
    return const KycModel(id: '', status: '');
  }

  @override
  List<Object?> get props => [id, status];
}
