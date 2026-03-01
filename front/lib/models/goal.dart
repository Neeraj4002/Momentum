import 'package:equatable/equatable.dart';

/// Goal Horizon enum
enum GoalHorizon {
  longTerm,
  yearly,
  monthly,
  weekly,
  daily;

  String get value {
    switch (this) {
      case GoalHorizon.longTerm:
        return 'long_term';
      case GoalHorizon.yearly:
        return 'yearly';
      case GoalHorizon.monthly:
        return 'monthly';
      case GoalHorizon.weekly:
        return 'weekly';
      case GoalHorizon.daily:
        return 'daily';
    }
  }

  static GoalHorizon fromString(String value) {
    switch (value) {
      case 'long_term':
        return GoalHorizon.longTerm;
      case 'yearly':
        return GoalHorizon.yearly;
      case 'monthly':
        return GoalHorizon.monthly;
      case 'weekly':
        return GoalHorizon.weekly;
      case 'daily':
        return GoalHorizon.daily;
      default:
        return GoalHorizon.longTerm;
    }
  }
  
  String get displayName {
    switch (this) {
      case GoalHorizon.longTerm:
        return 'Long Term';
      case GoalHorizon.yearly:
        return 'Yearly';
      case GoalHorizon.monthly:
        return 'Monthly';
      case GoalHorizon.weekly:
        return 'Weekly';
      case GoalHorizon.daily:
        return 'Daily';
    }
  }
}

/// Goal Status enum
enum GoalStatus {
  active,
  completed,
  archived;

  String get value {
    switch (this) {
      case GoalStatus.active:
        return 'active';
      case GoalStatus.completed:
        return 'completed';
      case GoalStatus.archived:
        return 'archived';
    }
  }

  static GoalStatus fromString(String value) {
    switch (value) {
      case 'active':
        return GoalStatus.active;
      case 'completed':
        return GoalStatus.completed;
      case 'archived':
        return GoalStatus.archived;
      default:
        return GoalStatus.active;
    }
  }
}

/// Goal model
class Goal extends Equatable {
  final String id;
  final String userId;
  final String title;
  final String? description;
  final GoalHorizon horizon;
  final String? category;
  final String? parentGoalId;
  final GoalStatus status;
  final DateTime? targetDate;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const Goal({
    required this.id,
    required this.userId,
    required this.title,
    this.description,
    required this.horizon,
    this.category,
    this.parentGoalId,
    this.status = GoalStatus.active,
    this.targetDate,
    required this.createdAt,
    this.updatedAt,
  });

  factory Goal.fromJson(Map<String, dynamic> json) {
    // Backend uses is_active/is_completed instead of status
    GoalStatus status = GoalStatus.active;
    if (json['is_completed'] == true) {
      status = GoalStatus.completed;
    } else if (json['is_active'] == false) {
      status = GoalStatus.archived;
    } else if (json['status'] != null) {
      status = GoalStatus.fromString(json['status']);
    }
    
    return Goal(
      id: json['id'].toString(),
      userId: json['user_id'].toString(),
      title: json['title'],
      description: json['description'],
      horizon: GoalHorizon.fromString(json['goal_type'] ?? json['horizon'] ?? 'long_term'),
      category: json['life_area'] ?? json['category'],
      parentGoalId: json['parent_id']?.toString(),
      status: status,
      targetDate: json['target_date'] != null 
          ? DateTime.parse(json['target_date']) 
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
      'title': title,
      'description': description,
      'horizon': horizon.value,
      'category': category,
      'parent_goal_id': parentGoalId,
      'status': status.value,
      'target_date': targetDate?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Goal copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    GoalHorizon? horizon,
    String? category,
    String? parentGoalId,
    GoalStatus? status,
    DateTime? targetDate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Goal(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      horizon: horizon ?? this.horizon,
      category: category ?? this.category,
      parentGoalId: parentGoalId ?? this.parentGoalId,
      status: status ?? this.status,
      targetDate: targetDate ?? this.targetDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id, userId, title, description, horizon, category, 
    parentGoalId, status, targetDate, createdAt, updatedAt
  ];
}
