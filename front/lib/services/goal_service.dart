import 'package:trajectory/core/constants/api_constants.dart';
import 'package:trajectory/models/goal.dart';
import 'package:trajectory/services/api_client.dart';

/// Goal Service for goal operations
class GoalService {
  final ApiClient _apiClient;

  GoalService({required ApiClient apiClient}) : _apiClient = apiClient;

  /// Get all goals with optional filters
  Future<List<Goal>> getGoals({
    String? goalType,
    String? lifeArea,
    bool? isActive = true,
    String? parentId,
  }) async {
    final queryParams = <String, String>{};
    if (goalType != null) queryParams['goal_type'] = goalType;
    if (lifeArea != null) queryParams['life_area'] = lifeArea;
    if (isActive != null) queryParams['is_active'] = isActive.toString();
    if (parentId != null) queryParams['parent_id'] = parentId;

    final response = await _apiClient.get(
      ApiConstants.goals,
      queryParams: queryParams,
    );
    
    final goalsList = response['goals'] as List;
    return goalsList.map((g) => Goal.fromJson(g)).toList();
  }

  /// Get goals by horizon type
  Future<List<Goal>> getGoalsByHorizon(String horizon) async {
    final response = await _apiClient.get(ApiConstants.goalsByHorizon(horizon));
    final goalsList = response['goals'] as List;
    return goalsList.map((g) => Goal.fromJson(g)).toList();
  }

  /// Get a specific goal
  Future<Goal> getGoal(String goalId) async {
    final response = await _apiClient.get(ApiConstants.goalById(goalId));
    return Goal.fromJson(response);
  }

  /// Create a new goal
  Future<Goal> createGoal({
    required String title,
    String? description,
    required String goalType,
    String? lifeArea,
    String? parentGoalId,
    DateTime? targetDate,
  }) async {
    final body = <String, dynamic>{
      'title': title,
      'goal_type': goalType,
    };
    if (description != null) body['description'] = description;
    if (lifeArea != null) body['life_area'] = lifeArea;
    if (parentGoalId != null) body['parent_id'] = int.parse(parentGoalId);
    
    final response = await _apiClient.post(ApiConstants.goals, body: body);
    return Goal.fromJson(response);
  }

  /// Update a goal
  Future<Goal> updateGoal(String goalId, {
    String? title,
    String? description,
    bool? isActive,
    bool? isCompleted,
  }) async {
    final body = <String, dynamic>{};
    if (title != null) body['title'] = title;
    if (description != null) body['description'] = description;
    if (isActive != null) body['is_active'] = isActive;
    if (isCompleted != null) body['is_completed'] = isCompleted;

    final response = await _apiClient.put(
      ApiConstants.goalById(goalId),
      body: body,
    );
    return Goal.fromJson(response);
  }

  /// Complete a goal
  Future<Goal> completeGoal(String goalId) async {
    return updateGoal(goalId, isCompleted: true);
  }

  /// Archive a goal
  Future<Goal> archiveGoal(String goalId) async {
    return updateGoal(goalId, isActive: false);
  }

  /// Delete a goal
  Future<void> deleteGoal(String goalId) async {
    await _apiClient.delete(ApiConstants.goalById(goalId));
  }

  /// Get goal hierarchy
  Future<Map<String, dynamic>> getGoalHierarchy() async {
    final response = await _apiClient.get('${ApiConstants.goals}/hierarchy');
    return response;
  }
}
