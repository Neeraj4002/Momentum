import 'package:equatable/equatable.dart';

/// Onboarding data model
class OnboardingData extends Equatable {
  final int? timeHorizon;
  final List<String> lifeDirections;
  final Map<String, String> outcomes;
  final String? yearlyGoal;
  final List<String> yearlySkills;
  final String? month1Focus;
  final String? month2Focus;
  final int? dailyCommitmentMinutes;

  const OnboardingData({
    this.timeHorizon,
    this.lifeDirections = const [],
    this.outcomes = const {},
    this.yearlyGoal,
    this.yearlySkills = const [],
    this.month1Focus,
    this.month2Focus,
    this.dailyCommitmentMinutes,
  });

  OnboardingData copyWith({
    int? timeHorizon,
    List<String>? lifeDirections,
    Map<String, String>? outcomes,
    String? yearlyGoal,
    List<String>? yearlySkills,
    String? month1Focus,
    String? month2Focus,
    int? dailyCommitmentMinutes,
  }) {
    return OnboardingData(
      timeHorizon: timeHorizon ?? this.timeHorizon,
      lifeDirections: lifeDirections ?? this.lifeDirections,
      outcomes: outcomes ?? this.outcomes,
      yearlyGoal: yearlyGoal ?? this.yearlyGoal,
      yearlySkills: yearlySkills ?? this.yearlySkills,
      month1Focus: month1Focus ?? this.month1Focus,
      month2Focus: month2Focus ?? this.month2Focus,
      dailyCommitmentMinutes: dailyCommitmentMinutes ?? this.dailyCommitmentMinutes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'time_horizon': timeHorizon,
      'life_directions': lifeDirections,
      'outcomes': outcomes,
      'yearly_goal': yearlyGoal,
      'yearly_skills': yearlySkills,
      'month_1_focus': month1Focus,
      'month_2_focus': month2Focus,
      'daily_commitment_minutes': dailyCommitmentMinutes,
    };
  }

  factory OnboardingData.fromJson(Map<String, dynamic> json) {
    return OnboardingData(
      timeHorizon: json['time_horizon'],
      lifeDirections: List<String>.from(json['life_directions'] ?? []),
      outcomes: Map<String, String>.from(json['outcomes'] ?? {}),
      yearlyGoal: json['yearly_goal'],
      yearlySkills: List<String>.from(json['yearly_skills'] ?? []),
      month1Focus: json['month_1_focus'],
      month2Focus: json['month_2_focus'],
      dailyCommitmentMinutes: json['daily_commitment_minutes'],
    );
  }

  /// Check if onboarding is complete
  bool get isComplete =>
      timeHorizon != null &&
      lifeDirections.isNotEmpty &&
      yearlyGoal != null &&
      dailyCommitmentMinutes != null;

  @override
  List<Object?> get props => [
    timeHorizon, lifeDirections, outcomes, yearlyGoal,
    yearlySkills, month1Focus, month2Focus, dailyCommitmentMinutes
  ];
}
