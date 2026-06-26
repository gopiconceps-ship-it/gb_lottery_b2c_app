import 'package:gb_lottery/src/common/constants/constansts.dart';
import 'package:gb_lottery/src/common/models/game_model.dart';
import 'package:gb_lottery/src/common/repos/api_repository.dart';
import 'package:gb_lottery/src/home/data/home_mock_data.dart';

class GameRepository {
  final ApiRepository _apiRepository;
  static const String _base = 'assets/images/home';

  GameRepository(this._apiRepository);

  // Future<List<GameModel>> getGames() async {
  //   try {
  //     await _apiRepository.getRequest(Constants.api.getGames); // Using new getRequest method
  //     return HomeMockData.pureLuckGames.map((game) {
  
  //       return GameModel(
  //         state: game.title,
  //         price: '₹100', // Dummy price
  //         hours: '01',
  //         minutes: '00',
  //         seconds: '00',
  //         image: game.imagePath,
  //       );
  //     }).toList();
  //   } catch (e) {
  //     rethrow;
  //   }
  // }
  Future<List<GameModel>> getGames() async {
    return [
      GameModel(
        state: 'MORE SLOTS',
        price: '₹100',
        hours: '01',
        minutes: '00',
        seconds: '00',
        image: '$_base/home_lobby_slots.webp',
      ),
      GameModel(
        state: 'E-GAMING',
        price: '₹100',
        hours: '01',
        minutes: '00',
        seconds: '00',
        image: '$_base/home_lobby_ezg.webp',
      ),
      GameModel(
        state: 'MARBLES LOBBY',
        price: '₹100',
        hours: '01',
        minutes: '00',
        seconds: '00',
        image: '$_base/home_lobby_asg.webp',
      ),
      GameModel(
        state: 'WINFINITY',
        price: '₹100',
        hours: '01',
        minutes: '00',
        seconds: '00',
        image: '$_base/home_lobby_win_live.webp',
      ),
    ];
  }
}
