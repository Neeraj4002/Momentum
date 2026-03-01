import 'package:equatable/equatable.dart';

/// Task Status enum
enum TaskStatus {
  pending,
  inProgress,
  completed,
  skipped;

  String get value {
    switch (this) {
      case TaskStatus.pending:
        return 'pending';
      case TaskStatus.inProgress:
        return 'in_progress';
      case TaskStatus.completed:
        return 'completed';
      case TaskStatus.skipped:
        return 'skipped';
    }
  }

  static TaskStatus fromString(String value) {
    switch (value) {
      case 'pending':
        return TaskStatus.pending;
      case 'in_progress':
        return TaskStatus.inProgress;
      case 'completed':
        return TaskStatus.completed;
      case 'skipped':
        return TaskStatus.skipped;
      default:
        return TaskStatus.pending;
    }
  }
  
  String get displayName {
    switch (this) {
      case TaskStatus.pending:
        return 'Pending';
      case TaskStatus.inProgress:
        return 'In Progress';
      case TaskStatus.completed:
        return 'Completed';
      case TaskStatus.skipped:
        return 'Skipped';
    }
  }
}

/// Task model
class Task extends Equatable {
  final String id;
  final String userId;
  final String? goalId;
  final String title;
  final String? description;
  final String? whyItMatters;
  final DateTime scheduledDate;
  final int estimatedMinutes;
  final int actualMinutes;
  final TaskStatus status;
  final DateTime? completedAt;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const Task({
    required this.id,
    required this.userId,
    this.goalId,
    required this.title,
    this.description,
    this.whyItMatters,
    required this.scheduledDate,
    this.estimatedMinutes = 30,
    this.actualMinutes = 0,
    this.status = TaskStatus.pending,
    this.completedAt,
    required this.createdAt,
    this.updatedAt,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'].toString(),
      userId: json['user_id'].toString(),
      goalId: json['goal_id']?.toString(),
      title: json['title'],
      description: json['description'],
      whyItMatters: json['why_context'] ?? json['why_it_matters'],
      scheduledDate: DateTime.parse(json['scheduled_date']),
      estimatedMinutes: json['estimated_minutes'] ?? 30,
      actualMinutes: json['actual_minutes'] ?? 0,
      status: TaskStatus.fromString(json['status'] ?? 'pending'),
      completedAt: json['completed_at'] != null 
          ? DateTime.parse(json['completed_at']) 
          : null,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'goal_id': goalId,
      'title': title,
      'description': description,
      'why_context': whyItMatters,
      'scheduled_date': scheduledDate.toIso8601String().split('T')[0],
      'estimated_minutes': estimatedMinutes,
      'actual_minutes': actualMinutes,
      'status': status.value,
      'completed_at': completedAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Task copyWith({
    String? id,
    String? userId,
    String? goalId,
    String? title,
    String? description,
    String? whyItMatters,
    DateTime? scheduledDate,
    int? estimatedMinutes,
    int? actualMinutes,
    TaskStatus? status,
    DateTime? completedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Task(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      goalId: goalId ?? this.goalId,
      title: title ?? this.title,
      description: description ?? this.description,
      whyItMatters: whyItMatters ?? this.whyItMatters,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      actualMinutes: actualMinutes ?? this.actualMinutes,
      status: status ?? this.status,
      completedAt: completedAt ?? this.completedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Check if task is for today
  bool get isToday {
    final now = DateTime.now();
    return scheduledDate.year == now.year &&
           scheduledDate.month == now.month &&
           scheduledDate.day == now.day;
  }

  /// Check if task is completed
  bool get isCompleted => status == TaskStatus.completed;

  @override
  List<Object?> get props => [
    id, userId, goalId, title, description, whyItMatters,
    scheduledDate, estimatedMinutes, actualMinutes, status,
    completedAt, createdAt, updatedAt
  ];
}
