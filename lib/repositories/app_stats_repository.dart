import 'dart:developer' as developer;

import 'package:lms/models/app_stats_model.dart';
import 'package:lms/services/app_stats_service.dart';
import 'package:lms/services/base_service.dart';

class AppStatsRepository {
  final AppStatsService _service;

  AppStatsRepository(this._service);

  Future<AppStatsModel> getAppStats(String uid) async {
    try {
      developer.log(
        'Getting app stats for uid: $uid',
        name: 'AppStatsRepository',
      );

      developer.log('Fetching fresh stats', name: 'AppStatsRepository');
      return await _service.fetchAppStats(uid: uid);
    } catch (e) {
      developer.log('Error in repository: $e', name: 'AppStatsRepository');
      throw Exception('Lỗi lấy thống kê: $e');
    }
  }

  void clearCache() {
    BaseService.clearCache();
    developer.log('Cache cleared', name: 'AppStatsRepository');
  }
}
