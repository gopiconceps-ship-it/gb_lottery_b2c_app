import 'package:equatable/equatable.dart';

class ResponsibleGamingsModel extends Equatable {
  final String content;

  const ResponsibleGamingsModel({required this.content});

  ResponsibleGamingsModel copyWith({String? content}) {
    return ResponsibleGamingsModel(content: content ?? this.content);
  }

  factory ResponsibleGamingsModel.fromJson(Map<String, dynamic> json) {
    return ResponsibleGamingsModel(content: json['content'] ?? '');
  }

  Map<String, dynamic> toJson() => {"content": content};

  factory ResponsibleGamingsModel.empty() {
    return const ResponsibleGamingsModel(content: '');
  }

  @override
  List<Object?> get props => [content];
}
