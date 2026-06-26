import 'package:equatable/equatable.dart';

class TermsConditionsModel extends Equatable {
  final String content;

  const TermsConditionsModel({required this.content});

  TermsConditionsModel copyWith({String? content}) {
    return TermsConditionsModel(content: content ?? this.content);
  }

  factory TermsConditionsModel.fromJson(Map<String, dynamic> json) {
    return TermsConditionsModel(content: json['content'] ?? '');
  }

  Map<String, dynamic> toJson() => {"content": content};

  factory TermsConditionsModel.empty() {
    return const TermsConditionsModel(content: '');
  }

  @override
  List<Object?> get props => [content];
}
