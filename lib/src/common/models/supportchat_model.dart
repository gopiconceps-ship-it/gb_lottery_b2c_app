import 'package:equatable/equatable.dart';

class SupportchatModel extends Equatable {
  final String id;
  final String text;
  final bool isMe;
  final String time;

  const SupportchatModel({
    required this.id,
    required this.text,
    required this.isMe,
    required this.time,
  });

  SupportchatModel copyWith({
    String? id,
    String? text,
    bool? isMe,
    String? time,
  }) {
    return SupportchatModel(
      id: id ?? this.id,
      text: text ?? this.text,
      isMe: isMe ?? this.isMe,
      time: time ?? this.time,
    );
  }

  factory SupportchatModel.fromJson(Map<String, dynamic> json) {
    return SupportchatModel(
      id: json['id'] ?? '',
      text: json['text'] ?? '',
      isMe: json['isMe'] ?? false,
      time: json['time'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "text": text,
    "isMe": isMe,
    "time": time,
  };

  factory SupportchatModel.empty() {
    return const SupportchatModel(
      id: '',
      text: '',
      isMe: false,
      time: '',
    );
  }

  @override
  List<Object?> get props => [id, text, isMe, time];
}
