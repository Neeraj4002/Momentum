import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trajectory/models/goal.dart';
import 'package:trajectory/providers/auth_provider.dart';
import 'package:trajectory/services/goal_service.dart';

/// Goal Service Provider
final goalServiceProvider = Provider<GoalService>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return GoalService(apiClient: apiClient);
});

/// Goals State
class GoalsState {
  final List<Goal> goals;
  final bool isLoading;
  final String? error;

  const GoalsState({
    this.goals = const [],
    this.isLoading = false,
    this.error,
  });

  GoalsState copyWith({
    List<Goal>? goals,
    bool? isLoading,
    String? error,
  }) {
    return GoalsState(
      goals: goals ?? this.goals,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  List<Goal> get weeklyGoals => 
      goals.where((g) => g.horizon == GoalHorizon.weekly).toList();
  
  List<Goal> get monthlyGoals => 
      goals.where((g) => g.horizon == GoalHorizon.monthly).toList();
  
  List<Goal> get yearlyGoals => 
      goals.where((g) => g.horizon == GoalHorizon.yearly).toList();
  
  List<Goal> get longTermGoals => 
      goals.where((g) => g.horizon == GoalHorizon.longTerm).toList();
}

/// Goals Notifier
class GoalsNotifier extends StateNotifier<GoalsState> {
  final GoalService _goalService;

  GoalsNotifier(this._goalService) : super(const GoalsState());

  Future<void> loadGoals({String? goalType, bool isActive = true}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final goals = await _goalService.getGoals(
        goalType: goalType,
        isActive: isActive,
      );
      state = GoalsState(goals: goals, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadGoalsByHorizon(String horizon) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final goals = await _goalService.getGoalsByHorizon(horizon);
      state = GoalsState(goals: goals, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<Goal?> createGoal({
    required String title,
    String? description,
    required String goalType,
    String? lifeArea,
    String? parentGoalId,
    DateTime? targetDate,
  }) async {
    try {
      final goal = await _goalService.createGoal(
        title: title,
        description: description,
        goalType: goalType,
        lifeArea: lifeArea,
        parentGoalId: parentGoalId,
        targetDate: targetDate,
      );
      state = state.copyWith(goals: [...state.goals, goal]);
      return goal;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return null;
    }
  }

  Future<void> updateGoal(String goalId, {
    String? title,
    String? description,
    bool? isCompleted,
  }) async {
    try {
      final updatedGoal = await _goalService.updateGoal(
        goalId,
        title: title,
        description: description,
        isCompleted: isCompleted,
      );
      state = state.copyWith(
        goals: state.goals.map((g) => g.id == goalId ? updatedGoal : g).toList(),
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> completeGoal(String goalId) async {
    await updateGoal(goalId, isCompleted: true);
  }

  Future<void> uncompleteGoal(String goalId) async {
    await updateGoal(goalId, isCompleted: false);
  }

  Future<void> deleteGoal(String goalId) async {
    try {
      await _goalService.deleteGoal(goalId);
      state = state.copyWith(
        goals: state.goals.where((g) => g.id != goalId).toList(),
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

/// Goals Provider
final goalsProvider = StateNotifierProvider<GoalsNotifier, GoalsState>((ref) {
  final goalService = ref.watch(goalServiceProvider);
  return GoalsNotifier(goalService);
});

/// Weekly Goals Provider (convenience)
final weeklyGoalsProvider = Provider<List<Goal>>((ref) {
  return ref.watch(goalsProvider).weeklyGoals;
});
