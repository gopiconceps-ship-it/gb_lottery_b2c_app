import 'package:equatable/equatable.dart';

class SuggestionModel extends Equatable {
  final String id;
  final String text;

  const SuggestionModel({required this.id, required this.text});

  SuggestionModel copyWith({String? id, String? text}) {
    return SuggestionModel(id: id ?? this.id, text: text ?? this.text);
  }

  factory SuggestionModel.fromJson(Map<String, dynamic> json) {
    return SuggestionModel(id: json['id'] ?? '', text: json['text'] ?? '');
  }

  Map<String, dynamic> toJson() => {"id": id, "text": text};

  factory SuggestionModel.empty() {
    return const SuggestionModel(id: '', text: '');
  }

  @override
  List<Object?> get props => [id, text];
}
