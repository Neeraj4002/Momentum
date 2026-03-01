import 'package:trajectory/core/constants/api_constants.dart';
import 'package:trajectory/services/api_client.dart';

/// Progress Service for streaks and check-ins
class ProgressService {
  final ApiClient _apiClient;

  ProgressService({required ApiClient apiClient}) : _apiClient = apiClient;

  /// Get streak information
  Future<StreakInfo> getStreak() async {
    final response = await _apiClient.get(ApiConstants.streaks);
    return StreakInfo.fromJson(response);
  }

  /// Create a daily check-in
  Future<CheckIn> createCheckIn({
    required String response,
    String? notes,
    int? energyLevel,
  }) async {
    final result = await _apiClient.post(
      ApiConstants.dailyCheckin,
      body: {
        'response': response,
        'notes': notes,
        'energy_level': energyLevel,
      },
    );
    return CheckIn.fromJson(result);
  }

  /// Get check-in history
  Future<List<CheckIn>> getCheckIns({
    DateTime? startDate,
    DateTime? endDate,
    int limit = 30,
  }) async {
    final queryParams = <String, String>{};
    if (startDate != null) {
      queryParams['start_date'] = startDate.toIso8601String().split('T')[0];
    }
    if (endDate != null) {
      queryParams['end_date'] = endDate.toIso8601String().split('T')[0];
    }
    queryParams['limit'] = limit.toString();

    final response = await _apiClient.get(
      '${ApiConstants.progress}/checkins',
      queryParams: queryParams,
    );
    
    final checkInsList = response['checkins'] as List;
    return checkInsList.map((c) => CheckIn.fromJson(c)).toList();
  }

  /// Get weekly progress stats
  Future<Map<String, dynamic>> getWeeklyProgress() async {
    final response = await _apiClient.get(ApiConstants.weeklyProgress);
    return response;
  }

  /// Get monthly progress stats
  Future<Map<String, dynamic>> getMonthlyProgress() async {
    final response = await _apiClient.get(ApiConstants.monthlyProgress);
    return response;
  }
}

/// Streak information
class StreakInfo {
  final int currentStreak;
  final int longestStreak;
  final DateTime? lastActiveDate;
  final bool isStreakActive;

  StreakInfo({
    required this.currentStreak,
    required this.longestStreak,
    this.lastActiveDate,
    required this.isStreakActive,
  });

  factory StreakInfo.fromJson(Map<String, dynamic> json) {
    return StreakInfo(
      currentStreak: json['current_streak'] ?? 0,
      longestStreak: json['best_streak'] ?? json['longest_streak'] ?? 0,
      lastActiveDate: json['last_active_date'] != null 
          ? DateTime.parse(json['last_active_date']) 
          : null,
      isStreakActive: json['is_streak_active'] ?? json['checked_in_today'] ?? false,
    );
  }
}

/// Check-in model
class CheckIn {
  final String id;
  final String userId;
  final DateTime checkInDate;
  final String response;
  final String? notes;
  final int? energyLevel;
  final bool countsForStreak;
  final DateTime createdAt;

  CheckIn({
    required this.id,
    required this.userId,
    required this.checkInDate,
    required this.response,
    this.notes,
    this.energyLevel,
    required this.countsForStreak,
    required this.createdAt,
  });

  factory CheckIn.fromJson(Map<String, dynamic> json) {
    return CheckIn(
      id: json['id'].toString(),
      userId: json['user_id'].toString(),
      checkInDate: DateTime.parse(json['check_in_date']),
      response: json['response'],
      notes: json['notes'],
      energyLevel: json['energy_level'],
      countsForStreak: json['counts_for_streak'] ?? false,
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
