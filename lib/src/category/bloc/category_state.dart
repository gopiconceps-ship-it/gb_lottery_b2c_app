part of 'category_bloc.dart';

enum CategoryStatus { initial, loading, loaded, failure }

class CategoryState extends Equatable {
  const CategoryState({
    this.status = CategoryStatus.initial,
    this.categories = const [],
    this.selectedCategory,
    this.message = '',
  });

  final CategoryStatus status;
  final List<CategoryModel> categories;
  final CategoryModel? selectedCategory;
  final String message;

  static const initial = CategoryState();

  CategoryState copyWith({
    CategoryStatus Function()? status,
    List<CategoryModel> Function()? categories,
    CategoryModel? Function()? selectedCategory,
    String Function()? message,
  }) {
    return CategoryState(
      status: status != null ? status() : this.status,
      categories: categories != null ? categories() : this.categories,
      selectedCategory:
          selectedCategory != null ? selectedCategory() : this.selectedCategory,
      message: message != null ? message() : this.message,
    );
  }

  @override
  List<Object?> get props => [status, categories, selectedCategory, message];
}

