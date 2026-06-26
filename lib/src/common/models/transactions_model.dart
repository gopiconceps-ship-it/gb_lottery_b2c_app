import 'package:equatable/equatable.dart';

class TransactionModel extends Equatable {
  final String id;
  final String type;
  final String category;
  final String amount;
  final String status;
  final String description;
  final DateTime createdAt;

  const TransactionModel({
    required this.id,
    required this.type,
    required this.category,
    required this.amount,
    required this.status,
    required this.description,
    required this.createdAt,
  });

  TransactionModel copyWith({
    String? id,
    String? type,
    String? category,
    String? amount,
    String? status,
    String? description,
    DateTime? createdAt,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      type: type ?? this.type,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      status: status ?? this.status,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] ?? '',
      type: json['type'] ?? '',
      category: json['category'] ?? '',
      amount: json['amount'] ?? '',
      status: json['status'] ?? '',
      description: json['description'] ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "type": type,
      "category": category,
      "amount": amount,
      "status": status,
      "description": description,
      "createdAt": createdAt.toIso8601String(),
    };
  }

  factory TransactionModel.empty() {
    return TransactionModel(
      id: '',
      type: '',
      category: '',
      amount: '',
      status: '',
      description: '',
      createdAt: DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [
        id,
        type,
        category,
        amount,
        status,
        description,
        createdAt,
      ];
}