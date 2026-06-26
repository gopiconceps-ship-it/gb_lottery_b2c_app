import 'package:gb_lottery/src/common/constants/constansts.dart';
import 'package:gb_lottery/src/common/models/category_model.dart';
import 'package:gb_lottery/src/common/repos/api_repository.dart';
import 'package:gb_lottery/src/home/data/home_mock_data.dart';

class CategoryRepository {
  final ApiRepository _apiRepository;

  CategoryRepository(this._apiRepository);

  Future<List<CategoryModel>> getCategories() async {
    try {
      await _apiRepository.getRequest(Constants.api.getCategories); 
      return HomeMockData.gameCategories.map((item) {
        return CategoryModel(
          id: item.label.toLowerCase(),
          name: item.label,
          imagePath: item.imagePath,
        );
      }).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<CategoryModel?> getCategoryDetail(String id) async {
    try {
      await _apiRepository.getRequest('${Constants.api.getCategories}/$id'); // Using new getRequest method
      final categories = HomeMockData.gameCategories;
      final match = categories.firstWhere(
        (item) => item.label.toLowerCase() == id.toLowerCase(),
        orElse: () => HomeMockData.gameCategories.first,
      );
      return CategoryModel(
        id: match.label.toLowerCase(),
        name: match.label,
        imagePath: match.imagePath,
      );
    } catch (e) {
      rethrow;
    }
  }
}

