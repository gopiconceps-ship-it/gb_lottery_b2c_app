import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/common/models/category_model.dart';
import 'package:logger/logger.dart';
import 'package:gb_lottery/src/category/repo/category_repository.dart';

part 'category_event.dart';
part 'category_state.dart';

class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
  CategoryBloc({required CategoryRepository repository})
    : _repository = repository,
      super(CategoryState.initial) {
    on<LoadCategories>(_onLoadCategories);
    on<LoadCategoryDetail>(_onLoadCategoryDetail);
  }

  final CategoryRepository _repository;
  final _log = Logger();

  Future<void> _onLoadCategories(
    LoadCategories event,
    Emitter<CategoryState> emit,
  ) async {
    try {
      emit(state.copyWith(status: () => CategoryStatus.loading));
      final categories = await _repository.getCategories();
      emit(
        state.copyWith(
          status: () => CategoryStatus.loaded,
          categories: () => categories,
        ),
      );
    } catch (e) {
      _log.e('CategoryBloc::_onLoadCategories::Error: $e');
      emit(
        state.copyWith(
          status: () => CategoryStatus.failure,
          message: () => e.toString(),
        ),
      );
    }
  }

  Future<void> _onLoadCategoryDetail(
    LoadCategoryDetail event,
    Emitter<CategoryState> emit,
  ) async {
    try {
      emit(state.copyWith(status: () => CategoryStatus.loading));
      final category = await _repository.getCategoryDetail(event.categoryId);
      emit(
        state.copyWith(
          status: () => CategoryStatus.loaded,
          selectedCategory: () => category,
        ),
      );
    } catch (e) {
      _log.e('CategoryBloc::_onLoadCategoryDetail::Error: $e');
      emit(
        state.copyWith(
          status: () => CategoryStatus.failure,
          message: () => e.toString(),
        ),
      );
    }
  }
}

