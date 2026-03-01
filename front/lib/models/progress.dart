import 'package:equatable/equatable.dart';

/// Check-in Status enum
enum CheckinStatus {
  yes,
  partial,
  no;

  String get value {
    switch (this) {
      case CheckinStatus.yes:
        return 'yes';
      case CheckinStatus.partial:
        return 'partial';
      case CheckinStatus.no:
        return 'no';
    }
  }

  static CheckinStatus fromString(String value) {
    switch (value) {
      case 'yes':
        return CheckinStatus.yes;
      case 'partial':
        return CheckinStatus.partial;
      case 'no':
        return CheckinStatus.no;
      default:
        return CheckinStatus.no;
    }
  }
  
  String get displayName {
    switch (this) {
      case CheckinStatus.yes:
        return 'Yes';
      case CheckinStatus.partial:
        return 'A little';
      case CheckinStatus.no:
        return 'No';
    }
  }
}

/// Progress/Check-in model
class Progress extends Equatable {
  final String id;
  final String userId;
  final String? taskId;
  final DateTime date;
  final CheckinStatus status;
  final int minutesWorked;
  final String? notes;
  final DateTime createdAt;

  const Progress({
    required this.id,
    required this.userId,
    this.taskId,
    required this.date,
    required this.status,
    this.minutesWorked = 0,
    this.notes,
    required this.createdAt,
  });

  factory Progress.fromJson(Map<String, dynamic> json) {
    return Progress(
      id: json['id'],
      userId: json['user_id'],
      taskId: json['task_id'],
      date: DateTime.parse(json['date']),
      status: CheckinStatus.fromString(json['status']),
      minutesWorked: json['minutes_worked'] ?? 0,
      notes: json['notes'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'task_id': taskId,
      'date': date.toIso8601String().split('T')[0],
      'status': status.value,
      'minutes_worked': minutesWorked,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
    id, userId, taskId, date, status, minutesWorked, notes, createdAt
  ];
}

/// Streak model
class Streak extends Equatable {
  final int currentStreak;
  final int longestStreak;
  final DateTime? lastActiveDate;
  final int totalDaysActive;

  const Streak({
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.lastActiveDate,
    this.totalDaysActive = 0,
  });

  factory Streak.fromJson(Map<String, dynamic> json) {
    return Streak(
      currentStreak: json['current_streak'] ?? 0,
      longestStreak: json['longest_streak'] ?? 0,
      lastActiveDate: json['last_active_date'] != null 
          ? DateTime.parse(json['last_active_date']) 
          : null,
      totalDaysActive: json['total_days_active'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'current_streak': currentStreak,
      'longest_streak': longestStreak,
      'last_active_date': lastActiveDate?.toIso8601String().split('T')[0],
      'total_days_active': totalDaysActive,
    };
  }

  @override
  List<Object?> get props => [
    currentStreak, longestStreak, lastActiveDate, totalDaysActive
  ];
}
