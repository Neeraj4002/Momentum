import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trajectory/models/onboarding.dart';

/// Onboarding State Notifier
class OnboardingNotifier extends StateNotifier<OnboardingData> {
  OnboardingNotifier() : super(const OnboardingData());

  /// Set time horizon (5 or 10 years)
  void setTimeHorizon(int years) {
    state = state.copyWith(timeHorizon: years);
  }

  /// Toggle life direction
  void toggleLifeDirection(String direction) {
    final current = List<String>.from(state.lifeDirections);
    if (current.contains(direction)) {
      current.remove(direction);
    } else {
      current.add(direction);
    }
    state = state.copyWith(lifeDirections: current);
  }

  /// Set outcome for a life direction
  void setOutcome(String direction, String outcome) {
    final current = Map<String, String>.from(state.outcomes);
    current[direction] = outcome;
    state = state.copyWith(outcomes: current);
  }

  /// Set yearly goal
  void setYearlyGoal(String goal) {
    state = state.copyWith(yearlyGoal: goal);
  }

  /// Toggle yearly skill
  void toggleYearlySkill(String skill) {
    final current = List<String>.from(state.yearlySkills);
    if (current.contains(skill)) {
      current.remove(skill);
    } else if (current.length < 3) {
      current.add(skill);
    }
    state = state.copyWith(yearlySkills: current);
  }

  /// Add custom skill
  void addCustomSkill(String skill) {
    if (skill.isNotEmpty && state.yearlySkills.length < 3) {
      final current = List<String>.from(state.yearlySkills);
      current.add(skill);
      state = state.copyWith(yearlySkills: current);
    }
  }

  /// Set monthly focus
  void setMonthFocus(int month, String focus) {
    if (month == 1) {
      state = state.copyWith(month1Focus: focus);
    } else if (month == 2) {
      state = state.copyWith(month2Focus: focus);
    }
  }

  /// Set daily commitment
  void setDailyCommitment(int minutes) {
    state = state.copyWith(dailyCommitmentMinutes: minutes);
  }

  /// Reset onboarding
  void reset() {
    state = const OnboardingData();
  }
}

/// Onboarding Provider
final onboardingProvider = StateNotifierProvider<OnboardingNotifier, OnboardingData>((ref) {
  return OnboardingNotifier();
});

/// Current onboarding step provider
final onboardingStepProvider = StateProvider<int>((ref) => 0);
