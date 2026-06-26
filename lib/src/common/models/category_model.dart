import 'package:equatable/equatable.dart';

class CategoryModel extends Equatable {
  final String id;
  final String name;
  final String imagePath;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.imagePath,
  });

  CategoryModel copyWith({String? id, String? name, String? imagePath}) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      imagePath: imagePath ?? this.imagePath,
    );
  }

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      imagePath: json['imagePath'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "imagePath": imagePath,
  };

  factory CategoryModel.empty() {
    return const CategoryModel(id: '', name: '', imagePath: '');
  }

  @override
  List<Object?> get props => [id, name, imagePath];
}
