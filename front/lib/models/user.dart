import 'package:equatable/equatable.dart';

/// User model
class User extends Equatable {
  final String id;
  final String email;
  final String fullName;
  final int? timeHorizon;
  final int? dailyCommitmentMinutes;
  final bool onboardingCompleted;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const User({
    required this.id,
    required this.email,
    required this.fullName,
    this.timeHorizon,
    this.dailyCommitmentMinutes,
    this.onboardingCompleted = false,
    required this.createdAt,
    this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'].toString(),
      email: json['email'],
      fullName: json['full_name'],
      timeHorizon: json['time_horizon'],
      dailyCommitmentMinutes: json['daily_commitment_minutes'],
      onboardingCompleted: json['onboarding_completed'] ?? false,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'time_horizon': timeHorizon,
      'daily_commitment_minutes': dailyCommitmentMinutes,
      'onboarding_completed': onboardingCompleted,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  User copyWith({
    String? id,
    String? email,
    String? fullName,
    int? timeHorizon,
    int? dailyCommitmentMinutes,
    bool? onboardingCompleted,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      timeHorizon: timeHorizon ?? this.timeHorizon,
      dailyCommitmentMinutes: dailyCommitmentMinutes ?? this.dailyCommitmentMinutes,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id, email, fullName, timeHorizon, dailyCommitmentMinutes, 
    onboardingCompleted, createdAt, updatedAt
  ];
}
