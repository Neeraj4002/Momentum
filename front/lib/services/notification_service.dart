import 'package:trajectory/models/notification.dart';
import 'package:trajectory/services/api_client.dart';

/// Service for notification-related API calls
class NotificationService {
  final ApiClient _apiClient;

  NotificationService({required ApiClient apiClient}) : _apiClient = apiClient;

  /// Get notification settings
  Future<NotificationSettings> getSettings() async {
    final response = await _apiClient.get('/notifications/settings');
    return NotificationSettings.fromJson(response);
  }

  /// Update notification settings
  Future<NotificationSettings> updateSettings({
    bool? notificationsEnabled,
    bool? dailyReminderEnabled,
    String? dailyReminderTime,
    bool? eveningCheckinEnabled,
    String? eveningCheckinTime,
    bool? motivationalMessagesEnabled,
  }) async {
    final body = <String, dynamic>{};
    
    if (notificationsEnabled != null) {
      body['notifications_enabled'] = notificationsEnabled;
    }
    if (dailyReminderEnabled != null) {
      body['daily_reminder_enabled'] = dailyReminderEnabled;
    }
    if (dailyReminderTime != null) {
      body['daily_reminder_time'] = dailyReminderTime;
    }
    if (eveningCheckinEnabled != null) {
      body['evening_checkin_enabled'] = eveningCheckinEnabled;
    }
    if (eveningCheckinTime != null) {
      body['evening_checkin_time'] = eveningCheckinTime;
    }
    if (motivationalMessagesEnabled != null) {
      body['motivational_messages_enabled'] = motivationalMessagesEnabled;
    }

    final response = await _apiClient.put('/notifications/settings', body: body);
    return NotificationSettings.fromJson(response);
  }

  /// Register device for push notifications
  Future<void> registerDevice(String fcmToken) async {
    await _apiClient.post('/notifications/register-device', body: {
      'fcm_token': fcmToken,
    });
  }

  /// Unregister device from push notifications
  Future<void> unregisterDevice() async {
    await _apiClient.delete('/notifications/unregister-device');
  }

  /// Get notification history
  Future<List<NotificationLog>> getHistory({int limit = 50}) async {
    final response = await _apiClient.get(
      '/notifications/history',
      queryParams: {'limit': limit.toString()},
    );
    
    return (response as List)
        .map((json) => NotificationLog.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Mark notification as opened
  Future<void> markOpened(int logId) async {
    await _apiClient.post('/notifications/mark-opened/$logId');
  }

  /// Preview morning notification
  Future<NotificationPreview> previewMorning() async {
    final response = await _apiClient.get('/notifications/preview/morning');
    return NotificationPreview.fromJson(response);
  }

  /// Preview evening notification
  Future<NotificationPreview> previewEvening() async {
    final response = await _apiClient.get('/notifications/preview/evening');
    return NotificationPreview.fromJson(response);
  }

  /// Preview motivational notification
  Future<NotificationPreview> previewMotivational() async {
    final response = await _apiClient.get('/notifications/preview/motivational');
    return NotificationPreview.fromJson(response);
  }
}
