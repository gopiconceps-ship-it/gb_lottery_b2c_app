import 'package:equatable/equatable.dart';

class PrivacyModel extends Equatable {
  final String content;
  final String lastUpdated;

  const PrivacyModel({required this.content, required this.lastUpdated});

  PrivacyModel copyWith({String? content, String? lastUpdated}) {
    return PrivacyModel(
      content: content ?? this.content,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  factory PrivacyModel.fromJson(Map<String, dynamic> json) {
    return PrivacyModel(
      content: json['content'] ?? '',
      lastUpdated: json['lastUpdated'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    "content": content,
    "lastUpdated": lastUpdated,
  };

  factory PrivacyModel.empty() {
    return const PrivacyModel(content: '', lastUpdated: '');
  }

  @override
  List<Object?> get props => [content, lastUpdated];
}
