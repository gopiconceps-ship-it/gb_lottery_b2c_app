import 'dart:convert';

import 'package:gb_lottery/src/app/flavor_config.dart';
import 'package:gb_lottery/src/common/constants/constansts.dart';
import 'package:gb_lottery/src/common/models/game_model.dart';
import 'package:gb_lottery/src/common/models/lottery_game_model.dart';
import 'package:gb_lottery/src/common/models/lottery_model.dart';
import 'package:gb_lottery/src/common/models/lottery_round_model.dart';
import 'package:gb_lottery/src/common/repos/api_repository.dart';
import 'package:logger/logger.dart';

class LotteryGameRepository {
  final ApiRepository _apiRepository;
  final Logger _log = Logger();

  static const List<Map<String, dynamic>> _dummyFeaturesData = [
    {'label': 'Card', 'imagePath': 'assets/images/home/home_card.webp'},
    {'label': 'Sports', 'imagePath': 'assets/images/home/home_sport.webp'},
    {'label': 'Lottery', 'imagePath': 'assets/images/home/home_lottery.webp'},
    {'label': 'Casino', 'imagePath': 'assets/images/home/home_casino.webp'},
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

  final Map<String, List<LotteryHistoryModel>> _historyCache = {};

  LotteryGameRepository(this._apiRepository);

  /// Fetches the list of all available lotteries.
  Future<List<LotteryModel>> getLotteries() async {
    try {
      _log.d(
        "API REQUEST URL: ${FlavorConfig.instance.secondaryBaseUrl}${Constants.api.getLotteries}",
      );

      final response = await _apiRepository.getRequest(
        Constants.api.getLotteries,
        baseUrl: FlavorConfig.instance.secondaryBaseUrl,
      );

      _log.d("FULL API RESPONSE:");
      _log.d(const JsonEncoder.withIndent('  ').convert(response));

      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> data = response['data'];
        return data.map((json) => LotteryModel.fromJson(json)).toList();
      } else {
        throw Exception(response['message'] ?? 'Failed to fetch lotteries');
      }
    } catch (e) {
      _log.e("LotteryRepository::getLotteries::Error: $e");
      rethrow;
    }
  }

  /// Fetches the assigned lotteries for a dealer.
  /// Fetches the assigned lotteries for a dealer.
  Future<List<Map<String, dynamic>>> getDealerLotteries(String userId) async {
    try {
      final endpoint = "/dealer/$userId";
      final baseUrl = FlavorConfig.instance.secondaryBaseUrl;

      // Calculate final URL exactly how ApiRepository does it internally for logs
      final String finalLogUrl = baseUrl! + endpoint;

      _log.d(
        "LotteryRepository::getDealerLotteries::Fetching for dealer: $userId\n"
        "🎯 FULL REQUEST URL: $finalLogUrl",
      );

      _log.d("LotteryRepository::FULL REQUEST URL:: $finalLogUrl");

      final response = await _apiRepository.getRequest(
        endpoint,
        baseUrl: baseUrl,
      );

      // Pretty print full JSON structural response
      _log.d(
        "LotteryRepository::getDealerLotteries::Response Data:\n"
        "${const JsonEncoder.withIndent('  ').convert(response)}",
      );

      if (response is Map<String, dynamic> &&
          response['success'] == true &&
          response['data'] != null) {
        final data = response['data'];
        List<dynamic> lotteryList = [];

        // Handle structural variants dynamically safely
        if (data is Map<String, dynamic>) {
          if (data['lottery'] is List) {
            lotteryList = data['lottery'];
          } else if (data['lotteries'] is List) {
            lotteryList = data['lotteries'];
          } else if (data['data'] is List) {
            lotteryList = data['data'];
          } else if (data['games'] is List) {
            lotteryList = data['games'];
          }
        } else if (data is List) {
          lotteryList = data;
        }

        return lotteryList
            .map((e) {
              if (e is String) {
                return {'lotteryId': e.trim()};
              }
              if (e is Map<String, dynamic>) {
                final id = e['lotteryId'] ?? e['gameId'] ?? e['id'] ?? e['_id'];
                return {'lotteryId': id?.toString() ?? ''};
              }
              return <String, dynamic>{};
            })
            .where((e) => e.isNotEmpty)
            .toList();
      } else {
        _log.w(
          "LotteryRepository::getDealerLotteries::Response is not successful or data is null",
        );
        return [];
      }
    } catch (e) {
      _log.e("LotteryRepository::getDealerLotteries::Error: $e");
      return [];
    }
  }

  /// Fetches games for a specific lottery ID.
  /// Uses the LOTTERY_BASE_URL as specified in the requirements.
  Future<List<LotteryWithGamesModel>> getLotteryGames(String lotteryId) async {
    try {
      final requestParams = {"lotteryId": lotteryId};

      _log.d(
        "API REQUEST URL: ${FlavorConfig.instance.secondaryBaseUrl}${Constants.api.getGames}",
      );

      _log.d("REQUEST PARAMS: $requestParams");

      final response = await _apiRepository.getRequest(
        Constants.api.getGames,
        baseUrl: FlavorConfig.instance.secondaryBaseUrl,
        queryParameters: requestParams,
      );

      _log.d("FULL API RESPONSE:");
      _log.d(const JsonEncoder.withIndent('  ').convert(response));
      _log.d("LotteryRepository::getLotteryGames::Response: $response");

      if (response is Map<String, dynamic> && response['success'] == true) {
        final data = response['data'];
        if (data == null) return [];

        if (data['lotteries'] is List) {
          final List lotteriesJson = data['lotteries'];
          return lotteriesJson
              .map((json) => LotteryWithGamesModel.fromJson(json))
              .toList();
        } else if (data['games'] is List) {
          // Direct game list structure
          return [LotteryWithGamesModel.fromJson(data)];
        }
        return [];
      } else {
        final errorMsg = response is Map
            ? (response['message'] ?? 'Unknown error')
            : 'Failed to fetch data';
        throw Exception(errorMsg);
      }
    } catch (e) {
      _log.e("LotteryRepository::getLotteryGames::Error: $e");
      rethrow;
    }
  }

  /// Fetches rounds for a specific lottery ID and date.
  Future<LotteryRoundsResponse> getRounds(
    String lotteryId, {
    String? date,
  }) async {
    try {
      _log.d(
        "LotteryRepository::getRounds::Fetching rounds for lotteryId: $lotteryId, date: $date",
      );

      final queryParams = <String, dynamic>{};
      if (date != null) queryParams['date'] = date;

      final response = await _apiRepository.getRequest(
        "${Constants.api.getRounds}/$lotteryId",
        baseUrl: FlavorConfig.instance.secondaryBaseUrl,
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      if (response['success'] == true && response['data'] != null) {
        return LotteryRoundsResponse.fromJson(response['data']);
      } else {
        throw Exception(response['message'] ?? 'Failed to fetch rounds');
      }
    } catch (e) {
      _log.e("LotteryRepository::getRounds::Error: $e");
      rethrow;
    }
  }

  Future<List<LotteryFeatureModel>> getFeatures() async {
    await Future.delayed(const Duration(milliseconds: 600));

    // TODO: Replace with API call
    // final response = await _apiClient.get('/features');
    // return response.data.map((json) => LotteryFeatureModel.fromJson(json)).toList();

    return _dummyFeaturesData
        .map((json) => LotteryFeatureModel.fromJson(json))
        .toList();
  }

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
}
