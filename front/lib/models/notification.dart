/// Notification models for the Trajectory app

import 'package:equatable/equatable.dart';

/// Notification settings model
class NotificationSettings extends Equatable {
  final int id;
  final int userId;
  final bool notificationsEnabled;
  final bool dailyReminderEnabled;
  final String dailyReminderTime;
  final bool eveningCheckinEnabled;
  final String eveningCheckinTime;
  final bool motivationalMessagesEnabled;
  final bool fcmTokenSet;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const NotificationSettings({
    required this.id,
    required this.userId,
    required this.notificationsEnabled,
    required this.dailyReminderEnabled,
    required this.dailyReminderTime,
    required this.eveningCheckinEnabled,
    required this.eveningCheckinTime,
    required this.motivationalMessagesEnabled,
    required this.fcmTokenSet,
    required this.createdAt,
    this.updatedAt,
  });

  factory NotificationSettings.fromJson(Map<String, dynamic> json) {
    return NotificationSettings(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      notificationsEnabled: json['notifications_enabled'] as bool? ?? true,
      dailyReminderEnabled: json['daily_reminder_enabled'] as bool? ?? true,
      dailyReminderTime: json['daily_reminder_time'] as String? ?? '08:00:00',
      eveningCheckinEnabled: json['evening_checkin_enabled'] as bool? ?? true,
      eveningCheckinTime: json['evening_checkin_time'] as String? ?? '20:00:00',
      motivationalMessagesEnabled: json['motivational_messages_enabled'] as bool? ?? true,
      fcmTokenSet: json['fcm_token_set'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at'] as String) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'notifications_enabled': notificationsEnabled,
      'daily_reminder_enabled': dailyReminderEnabled,
      'daily_reminder_time': dailyReminderTime,
      'evening_checkin_enabled': eveningCheckinEnabled,
      'evening_checkin_time': eveningCheckinTime,
      'motivational_messages_enabled': motivationalMessagesEnabled,
    };
  }

  NotificationSettings copyWith({
    bool? notificationsEnabled,
    bool? dailyReminderEnabled,
    String? dailyReminderTime,
    bool? eveningCheckinEnabled,
    String? eveningCheckinTime,
    bool? motivationalMessagesEnabled,
    bool? fcmTokenSet,
  }) {
    return NotificationSettings(
      id: id,
      userId: userId,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      dailyReminderEnabled: dailyReminderEnabled ?? this.dailyReminderEnabled,
      dailyReminderTime: dailyReminderTime ?? this.dailyReminderTime,
      eveningCheckinEnabled: eveningCheckinEnabled ?? this.eveningCheckinEnabled,
      eveningCheckinTime: eveningCheckinTime ?? this.eveningCheckinTime,
      motivationalMessagesEnabled: motivationalMessagesEnabled ?? this.motivationalMessagesEnabled,
      fcmTokenSet: fcmTokenSet ?? this.fcmTokenSet,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  /// Parse time string (HH:MM:SS) to TimeOfDay
  static TimeOfDay parseTime(String timeStr) {
    final parts = timeStr.split(':');
    return TimeOfDay(
      hour: int.parse(parts[0]),
      minute: int.parse(parts[1]),
    );
  }

  /// Format TimeOfDay to time string (HH:MM:SS)
  static String formatTime(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}:00';
  }

  TimeOfDay get dailyReminderTimeOfDay => parseTime(dailyReminderTime);
  TimeOfDay get eveningCheckinTimeOfDay => parseTime(eveningCheckinTime);

  @override
  List<Object?> get props => [
    id,
    userId,
    notificationsEnabled,
    dailyReminderEnabled,
    dailyReminderTime,
    eveningCheckinEnabled,
    eveningCheckinTime,
    motivationalMessagesEnabled,
    fcmTokenSet,
    createdAt,
    updatedAt,
  ];
}

/// TimeOfDay helper class
class TimeOfDay {
  final int hour;
  final int minute;

  const TimeOfDay({required this.hour, required this.minute});

  String format() {
    final h = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    final period = hour >= 12 ? 'PM' : 'AM';
    return '$h:${minute.toString().padLeft(2, '0')} $period';
  }
}

/// Notification log entry model
class NotificationLog extends Equatable {
  final int id;
  final String notificationType;
  final String title;
  final String body;
  final DateTime sentAt;
  final bool delivered;
  final bool opened;
  final DateTime? openedAt;

  const NotificationLog({
    required this.id,
    required this.notificationType,
    required this.title,
    required this.body,
    required this.sentAt,
    required this.delivered,
    required this.opened,
    this.openedAt,
  });

  factory NotificationLog.fromJson(Map<String, dynamic> json) {
    return NotificationLog(
      id: json['id'] as int,
      notificationType: json['notification_type'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      sentAt: DateTime.parse(json['sent_at'] as String),
      delivered: json['delivered'] as bool? ?? false,
      opened: json['opened'] as bool? ?? false,
      openedAt: json['opened_at'] != null 
          ? DateTime.parse(json['opened_at'] as String) 
          : null,
    );
  }

  @override
  List<Object?> get props => [
    id,
    notificationType,
    title,
    body,
    sentAt,
    delivered,
    opened,
    openedAt,
  ];
}

/// Notification preview model
class NotificationPreview extends Equatable {
  final String title;
  final String body;

  const NotificationPreview({
    required this.title,
    required this.body,
  });

  factory NotificationPreview.fromJson(Map<String, dynamic> json) {
    final notification = json['notification'] as Map<String, dynamic>;
    return NotificationPreview(
      title: notification['title'] as String,
      body: notification['body'] as String,
    );
  }

  @override
  List<Object?> get props => [title, body];
}
