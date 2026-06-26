part of 'category_bloc.dart';

abstract class CategoryEvent extends Equatable {
  const CategoryEvent();

  @override
  List<Object?> get props => [];
}

class LoadCategories extends CategoryEvent {
  const LoadCategories();
}

class LoadCategoryDetail extends CategoryEvent {
  final String categoryId;
  const LoadCategoryDetail(this.categoryId);

  @override
  List<Object?> get props => [categoryId];
}

