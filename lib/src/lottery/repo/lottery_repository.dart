import 'package:gb_lottery/src/common/constants/constansts.dart';
import 'package:gb_lottery/src/common/models/game_model.dart';
import 'package:gb_lottery/src/common/services/services_locator.dart';
import 'package:gb_lottery/src/common/services/wallet_service.dart';
import 'package:gb_lottery/src/common/repos/api_repository.dart';
import 'package:gb_lottery/src/app/flavor_config.dart';

class LotteryRepository {
  final ApiRepository _apiRepository;

  LotteryRepository(this._apiRepository);

  // Simple in-memory cache to reduce repeated fetch delay per state.
  final Map<String, List<GameModel>> _gamesCache = {};
  final Map<String, List<LotteryHistoryModel>> _historyCache = {};

  static const List<Map<String, dynamic>> _dummyGamesData = [
    {
      'state': 'Kerala',
      'price': '₹40,000',
      'hours': '01h',
      'minutes': '05m',
      'seconds': '20s',
      'image': 'assets/images/home/home_lottery.webp',
    },
    {
      'state': 'Madhya Pradesh',
      'price': '₹40,000',
      'hours': '02h',
      'minutes': '10m',
      'seconds': '30s',
      'image': 'assets/images/home/home_lottery.webp',
    },
  ];

  static const List<Map<String, dynamic>> _dummyHistoryData = [
    {
      'state': 'Kerala',
      'date': '12/03',
      'time': '3 PM',
      'a': '1',
      'b': '2',
      'c': '3',
    },
    {
      'state': 'Madhya Pradesh',
      'date': '12/03',
      'time': '8 PM',
      'a': '4',
      'b': '5',
      'c': '6',
    },
  ];

  static const List<String> _dummyStatesData = [
    'All',
    'Kerala',
    'Madhya Pradesh',
  ];

  static const List<Map<String, dynamic>> _dummyWinnersData = [
    {
      'playerId': '125****',
      'location': 'Coimbatore',
      'prize': '₹40,000',
      'avatarPath': 'assets/images/icons/state_lottery_01.webp',
    },
    {
      'playerId': '258****',
      'location': 'Mumbai',
      'prize': '₹35,000',
      'avatarPath': 'assets/images/icons/state_lottery_02.webp',
    },
  ];

  static const List<Map<String, dynamic>> _dummyQuickActionsData = [
    {
      'title': 'Add Money',
      'subtitle': 'Top up wallet',
      'iconPath': 'assets/images/icons/add_money.webp',
    },
    {
      'title': 'My Results',
      'subtitle': 'Check past draws',
      'iconPath': 'assets/images/icons/results.webp',
    },
    {
      'title': 'Support',
      'subtitle': 'Help & FAQs',
      'iconPath': 'assets/images/icons/support.webp',
    },
  ];

  static const List<Map<String, dynamic>> _dummyFeaturesData = [
    {'label': 'Card', 'imagePath': 'assets/images/home/home_card.webp'},
    {'label': 'Sports', 'imagePath': 'assets/images/home/home_sport.webp'},
    {'label': 'Lottery', 'imagePath': 'assets/images/home/home_lottery.webp'},
    {'label': 'Casino', 'imagePath': 'assets/images/home/home_casino.webp'},
  ];

  static const List<Map<String, dynamic>> _dummyYzabcGamesData = [
    {
      'state': 'Kerala',
      'price': '₹40,000',
      'hours': '01h',
      'minutes': '00m',
      'seconds': '00s',
      'image': 'assets/images/home/home_lottery.webp',
    },
  ];

  /// Fetches available lottery states derived from live games.
  Future<List<String>> getAvailableStates() async {
    try {
      final games = await getGames();
      final states = games
          .map((g) => g.state)
          .where((s) => s.isNotEmpty)
          .toSet()
          .toList();
      if (states.isEmpty) return _dummyStatesData;
      return ['All', ...states];
    } catch (e) {
      return _dummyStatesData;
    }
  }

  /// Fetches the user's balance.
  /// In a real app, this would call: GET /api/user/balance
  Future<String> getBalance() async {
    await Future.delayed(const Duration(milliseconds: 100));
    final balance = getIt<WalletService>().getBalance();
    return '₹ ${balance.toStringAsFixed(2)}';
  }

  /// Fetches yesterday's winners.
  /// In a real app, this would call: GET /api/winners
  Future<List<LotteryWinnerModel>> getWinners() async {
    await Future.delayed(const Duration(milliseconds: 600));

    // TODO: Replace with API call
    // final response = await _apiClient.get('/winners');
    // return response.data.map((json) => LotteryWinnerModel.fromJson(json)).toList();

    return _dummyWinnersData
        .map((json) => LotteryWinnerModel.fromJson(json))
        .toList();
  }

  /// Fetches quick action items for the home screen.
  /// In a real app, this would call: GET /api/quick-actions
  Future<List<LotteryQuickActionModel>> getQuickActions() async {
    await Future.delayed(const Duration(milliseconds: 600));

    // TODO: Replace with API call
    // final response = await _apiClient.get('/quick-actions');
    // return response.data.map((json) => LotteryQuickActionModel.fromJson(json)).toList();

    return _dummyQuickActionsData
        .map((json) => LotteryQuickActionModel.fromJson(json))
        .toList();
  }

  /// Fetches feature grid items.
  /// In a real app, this would call: GET /api/features
  Future<List<LotteryFeatureModel>> getFeatures() async {
    await Future.delayed(const Duration(milliseconds: 600));

    // TODO: Replace with API call
    // final response = await _apiClient.get('/features');
    // return response.data.map((json) => LotteryFeatureModel.fromJson(json)).toList();

    return _dummyFeaturesData
        .map((json) => LotteryFeatureModel.fromJson(json))
        .toList();
  }

  /// Fetches YZABC game list.
  /// In a real app, this would call: GET /api/yzabc-games
  Future<List<GameModel>> getYzabcGames() async {
    await Future.delayed(const Duration(milliseconds: 800));

    // TODO: Replace with API call
    // final response = await _apiClient.get('/yzabc-games');
    // return response.data.map((json) => GameModel.fromJson(json)).toList();

    return _dummyYzabcGamesData
        .map((json) => GameModel.fromJson(json))
        .toList();
  }

  /// Fetches lottery games with optional filtering.
  /// In a real app, this would call: GET /api/games?state={state}&limit={limit}
  Future<List<GameModel>> getGames({
    String? stateFilter,
    int? limit,
    bool? activeOnly,
  }) async {
    // Fast-return from cache when available.
    final cacheKey = stateFilter ?? 'All';
    if (_gamesCache.containsKey(cacheKey)) {
      return _gamesCache[cacheKey]!;
    }

    try {
      print(
        'LotteryRepository::getGames::Fetching live data from ${FlavorConfig.instance.secondaryBaseUrl}',
      );
      final response = await _apiRepository.getRequest(
        Constants.api.getLotteries,
        baseUrl: FlavorConfig.instance.secondaryBaseUrl,
      );

      print(
        'LotteryRepository::getGames::Response received: ${response['success']}',
      );

      final list = response['data'] as List<dynamic>?;
      print(
        'LotteryRepository::getGames::Found ${list?.length ?? 0} lotteries',
      );

      final List<GameModel> games = [];
      if (list != null) {
        for (var item in list) {
          final lotteryJson = Map<String, dynamic>.from(item);
          final gamesList = lotteryJson['games'] as List<dynamic>? ?? [];

          // Collect unique series present in this lottery
          final seriesSet = <String>{};
          for (var game in gamesList) {
            final s = game['series']?.toString() ?? '';
            if (s.isNotEmpty) seriesSet.add(s);
          }

          // Create a GameModel for each series to represent this lottery in that section
          for (var series in seriesSet) {
            // Filter raw games to only include this series
            final filteredRawGames = gamesList.where((g) => g['series'] == series).toList();
            
            games.add(
              GameModel.fromLotteryJson(lotteryJson).copyWith(
                series: series,
                rawGames: filteredRawGames,
              ),
            );
          }
        }
      }

      final filteredGames = stateFilter != null && stateFilter != 'All'
          ? games.where((game) => game.state == stateFilter).toList()
          : games;

      final limitedGames = limit != null
          ? filteredGames.take(limit).toList()
          : filteredGames;

      _gamesCache[cacheKey] = limitedGames;
      return limitedGames;
    } catch (e) {
      print('LotteryRepository::getGames::Error fetching live data: $e');
      print('LotteryRepository::getGames::Falling back to dummy data');
      // If the API fails, keep using the existing dummy data so the UI still shows lottery cards.
      var gamesData = _dummyGamesData;

      if (stateFilter != null && stateFilter != 'All') {
        gamesData = gamesData
            .where((game) => game['state'] == stateFilter)
            .toList();
      }

      if (limit != null) {
        gamesData = gamesData.take(limit).toList();
      }

      final result = gamesData.map((json) => GameModel.fromJson(json)).toList();
      _gamesCache[cacheKey] = result;
      return result;
    }
  }

  /// Fetches lottery history with optional filtering and pagination.
  /// In a real app, this would call: GET /api/history?state={state}&page={page}&limit={limit}
  Future<List<LotteryHistoryModel>> getHistory({
    String? stateFilter,
    int? page,
    int? limit,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    // Fast-return from cache when available.
    final cacheKey = stateFilter ?? 'All';
    if (_historyCache.containsKey(cacheKey)) {
      return _historyCache[cacheKey]!;
    }

    // Simulate network delay (kept small for snappy UI). Replace with real API call.
    await Future.delayed(const Duration(milliseconds: 100));

    // TODO: Replace with API call
    // final queryParams = {
    //   if (stateFilter != null && stateFilter != 'All') 'state': stateFilter,
    //   if (page != null) 'page': page.toString(),
    //   if (limit != null) 'limit': limit.toString(),
    //   if (fromDate != null) 'from_date': fromDate.toIso8601String(),
    //   if (toDate != null) 'to_date': toDate.toIso8601String(),
    // };
    // final response = await _apiClient.get('/history', queryParameters: queryParams);
    // return response.data.map((json) => LotteryHistoryModel.fromJson(json)).toList();

    var historyData = _dummyHistoryData;

    // Apply filters
    if (stateFilter != null && stateFilter != 'All') {
      historyData = historyData
          .where((item) => item['state'] == stateFilter)
          .toList();
    }

    // Apply pagination
    if (page != null && limit != null) {
      final startIndex = (page - 1) * limit;
      final endIndex = startIndex + limit;
      if (startIndex < historyData.length) {
        historyData = historyData.sublist(
          startIndex,
          endIndex > historyData.length ? historyData.length : endIndex,
        );
      } else {
        historyData = [];
      }
    }

    final result = historyData
        .map((json) => LotteryHistoryModel.fromJson(json))
        .toList();

    _historyCache[cacheKey] = result;
    return result;
  }

  /// Fetches a specific game by ID or state.
  /// In a real app, this would call: GET /api/games/{id}
  Future<GameModel?> getGameById(String gameId) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 300));

    // TODO: Replace with API call
    // final response = await _apiClient.get('/games/$gameId');
    // return response.data != null ? GameModel.fromJson(response.data) : null;

    // For dummy data, find by state (since we don't have IDs)
    final gameData = _dummyGamesData.firstWhere(
      (game) => game['state'] == gameId,
      orElse: () => {},
    );

    return gameData.isNotEmpty ? GameModel.fromJson(gameData) : null;
  }

  /// Searches games by query.
  /// In a real app, this would call: GET /api/games/search?q={query}
  Future<List<GameModel>> searchGames(String query) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 800));

    // TODO: Replace with API call
    // final response = await _apiClient.get('/games/search', queryParameters: {'q': query});
    // return response.data.map((json) => GameModel.fromJson(json)).toList();

    final lowercaseQuery = query.toLowerCase();
    final filteredData = _dummyGamesData.where((game) {
      final state = game['state'].toString().toLowerCase();
      return state.contains(lowercaseQuery);
    }).toList();

    return filteredData.map((json) => GameModel.fromJson(json)).toList();
  }
}
