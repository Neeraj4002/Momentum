import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trajectory/models/notification.dart';
import 'package:trajectory/providers/auth_provider.dart';
import 'package:trajectory/services/notification_service.dart';

/// Notification Service Provider
final notificationServiceProvider = Provider<NotificationService>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return NotificationService(apiClient: apiClient);
});

/// Notification Settings State
class NotificationSettingsState {
  final NotificationSettings? settings;
  final bool isLoading;
  final String? error;

  const NotificationSettingsState({
    this.settings,
    this.isLoading = false,
    this.error,
  });

  NotificationSettingsState copyWith({
    NotificationSettings? settings,
    bool? isLoading,
    String? error,
  }) {
    return NotificationSettingsState(
      settings: settings ?? this.settings,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Notification Settings Notifier
class NotificationSettingsNotifier extends StateNotifier<NotificationSettingsState> {
  final NotificationService _service;

  NotificationSettingsNotifier(this._service) : super(const NotificationSettingsState());

  Future<void> loadSettings() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final settings = await _service.getSettings();
      state = NotificationSettingsState(settings: settings, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> updateSettings({
    bool? notificationsEnabled,
    bool? dailyReminderEnabled,
    String? dailyReminderTime,
    bool? eveningCheckinEnabled,
    String? eveningCheckinTime,
    bool? motivationalMessagesEnabled,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final settings = await _service.updateSettings(
        notificationsEnabled: notificationsEnabled,
        dailyReminderEnabled: dailyReminderEnabled,
        dailyReminderTime: dailyReminderTime,
        eveningCheckinEnabled: eveningCheckinEnabled,
        eveningCheckinTime: eveningCheckinTime,
        motivationalMessagesEnabled: motivationalMessagesEnabled,
      );
      state = NotificationSettingsState(settings: settings, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> toggleNotifications(bool enabled) async {
    await updateSettings(notificationsEnabled: enabled);
  }

  Future<void> toggleDailyReminder(bool enabled) async {
    await updateSettings(dailyReminderEnabled: enabled);
  }

  Future<void> toggleEveningCheckin(bool enabled) async {
    await updateSettings(eveningCheckinEnabled: enabled);
  }

  Future<void> toggleMotivational(bool enabled) async {
    await updateSettings(motivationalMessagesEnabled: enabled);
  }

  Future<void> setDailyReminderTime(TimeOfDay time) async {
    await updateSettings(dailyReminderTime: NotificationSettings.formatTime(time));
  }

  Future<void> setEveningCheckinTime(TimeOfDay time) async {
    await updateSettings(eveningCheckinTime: NotificationSettings.formatTime(time));
  }
}

/// Notification Settings Provider
final notificationSettingsProvider = StateNotifierProvider<NotificationSettingsNotifier, NotificationSettingsState>((ref) {
  final service = ref.watch(notificationServiceProvider);
  return NotificationSettingsNotifier(service);
});

/// Notification History State
class NotificationHistoryState {
  final List<NotificationLog> logs;
  final bool isLoading;
  final String? error;

  const NotificationHistoryState({
    this.logs = const [],
    this.isLoading = false,
    this.error,
  });

  NotificationHistoryState copyWith({
    List<NotificationLog>? logs,
    bool? isLoading,
    String? error,
  }) {
    return NotificationHistoryState(
      logs: logs ?? this.logs,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Notification History Notifier
class NotificationHistoryNotifier extends StateNotifier<NotificationHistoryState> {
  final NotificationService _service;

  NotificationHistoryNotifier(this._service) : super(const NotificationHistoryState());

  Future<void> loadHistory({int limit = 50}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final logs = await _service.getHistory(limit: limit);
      state = NotificationHistoryState(logs: logs, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> markOpened(int logId) async {
    try {
      await _service.markOpened(logId);
      // Update local state
      final updatedLogs = state.logs.map((log) {
        if (log.id == logId) {
          return NotificationLog(
            id: log.id,
            notificationType: log.notificationType,
            title: log.title,
            body: log.body,
            sentAt: log.sentAt,
            delivered: log.delivered,
            opened: true,
            openedAt: DateTime.now(),
          );
        }
        return log;
      }).toList();
      state = state.copyWith(logs: updatedLogs);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

/// Notification History Provider
final notificationHistoryProvider = StateNotifierProvider<NotificationHistoryNotifier, NotificationHistoryState>((ref) {
  final service = ref.watch(notificationServiceProvider);
  return NotificationHistoryNotifier(service);
});

/// Notification Preview Provider
final notificationPreviewProvider = FutureProvider.family<NotificationPreview, String>((ref, type) async {
  final service = ref.watch(notificationServiceProvider);
  switch (type) {
    case 'morning':
      return service.previewMorning();
    case 'evening':
      return service.previewEvening();
    case 'motivational':
      return service.previewMotivational();
    default:
      throw Exception('Unknown notification type: $type');
  }
});
