import 'package:gb_lottery/src/common/constants/constansts.dart';
import 'package:gb_lottery/src/common/models/category_model.dart';
import 'package:gb_lottery/src/common/models/game_model.dart';
import 'package:gb_lottery/src/common/repos/api_repository.dart';
import 'package:gb_lottery/src/home/data/home_mock_data.dart';
import 'package:gb_lottery/src/app/flavor_config.dart';

class HomeRepo {
  final ApiRepository _apiRepository;

  HomeRepo(this._apiRepository);

  static const Map<String, String> _categoryImages = {
    'Lottery': 'assets/images/home/home_lottery.webp',
    'Poker': 'assets/images/home/home_card.webp',
    'Horse Racing': 'assets/images/home/home_horse.webp',
    'Cricket Betting': 'assets/images/home/home_sport.webp',
  };

  Future<List<CategoryModel>> getCategories() async {
  try {

    final response = await _apiRepository.getRequest(
      Constants.api.getCategories,
       baseUrl: FlavorConfig.instance.secondaryBaseUrl,
    );

    if (response['success'] == true) {
      List<dynamic> categoriesJson = response['data']['categories'];

      final categories = categoriesJson.map((json) {
        print("Category Item: $json"); // 🔍 each item log (optional)

        return CategoryModel(
          id: json['id'].toString(),
          name: json['name'],
          imagePath: _categoryImages[json['name']] ?? '',
        );
      }).toList();

      return categories;
    } else {
      print("⚠️ API returned success=false");
      throw Exception('Failed to fetch categories');
    }
  } catch (e, stackTrace) {

    // 🔹 Fallback log
    print("⚠️ Using mock categories");

    return HomeMockData.gameCategories.map((item) {
      return CategoryModel(
        id: item.label.toLowerCase(),
        name: item.label,
        imagePath: item.imagePath,
      );
    }).toList();
  }
}

  Future<List<GameModel>> getGames() async {
    try {
      print('HomeRepo::getGames::Fetching live data from ${FlavorConfig.instance.secondaryBaseUrl}');
      var response = await _apiRepository.getRequest(
        Constants.api.getLotteries,
        baseUrl: FlavorConfig.instance.secondaryBaseUrl,
      );

      print('HomeRepo::getGames::Response received: ${response['success']}');

      if (response['success'] == true) {
        List<dynamic> lotteriesJson = response['data'];
        print('HomeRepo::getGames::Found ${lotteriesJson.length} lotteries');
        return lotteriesJson
            .map((json) => GameModel.fromLotteryJson(json))
            .toList();
      } else {
        throw Exception('Failed to fetch lotteries');
      }
    } catch (e) {
      print('HomeRepo::getGames::Error: $e');
      print('HomeRepo::getGames::Falling back to dummy data');
      // If game API fails, do not break the home screen display.
      return [
        const GameModel(
          state: 'Kerala',
          price: '₹40,000',
          hours: '01h',
          minutes: '05m',
          seconds: '20s',
          image: 'assets/images/home/home_lottery.webp',
        ),
        const GameModel(
          state: 'Goa',
          price: '₹40,000',
          hours: '02h',
          minutes: '10m',
          seconds: '30s',
          image: 'assets/images/home/home_lottery.webp',
        ),
      ];
    }
  }
}
