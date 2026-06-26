// leaderboard_repository.dart

import 'package:gb_lottery/src/common/common.dart';
import 'package:gb_lottery/src/common/models/leaderboard_model.dart';

class LeaderboardRepository {
  final ApiRepository apiRepository;

  LeaderboardRepository(this.apiRepository);

  Future<List<LeaderboardModel>> fetchLeaderboard({
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final response = await apiRepository.getRequest(
        "${Constants.api.leaderboard}?limit=$limit&offset=$offset",
      );

      print("🏆 LEADERBOARD RESPONSE => $response");

      if (response == null) {
        throw Exception("No response from server");
      }

      if (response["success"] != true) {
        throw Exception(
          response["message"] ?? "Failed to fetch leaderboard",
        );
      }

      final List data = response["data"] ?? [];

      return data
          .map(
            (e) => LeaderboardModel.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList();
    } catch (e) {
      print("❌ LEADERBOARD ERROR => $e");
      rethrow;
    }
  }
}