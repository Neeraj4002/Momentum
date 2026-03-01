import 'package:trajectory/core/constants/api_constants.dart';
import 'package:trajectory/models/task.dart';
import 'package:trajectory/services/api_client.dart';

/// Task Service for task operations
class TaskService {
  final ApiClient _apiClient;

  TaskService({required ApiClient apiClient}) : _apiClient = apiClient;

  /// Get today's task
  Future<TodayTaskResponse> getTodayTask() async {
    final response = await _apiClient.get(ApiConstants.todayTask);
    return TodayTaskResponse.fromJson(response);
  }

  /// Get all tasks with optional filters
  Future<List<Task>> getTasks({
    DateTime? startDate,
    DateTime? endDate,
    String? status,
    String? goalId,
    bool includeCompleted = true,
  }) async {
    final queryParams = <String, String>{};
    if (startDate != null) {
      queryParams['start_date'] = startDate.toIso8601String().split('T')[0];
    }
    if (endDate != null) {
      queryParams['end_date'] = endDate.toIso8601String().split('T')[0];
    }
    if (status != null) queryParams['status'] = status;
    if (goalId != null) queryParams['goal_id'] = goalId;
    queryParams['include_completed'] = includeCompleted.toString();

    final response = await _apiClient.get(
      ApiConstants.tasks,
      queryParams: queryParams,
    );
    
    final tasksList = response['tasks'] as List;
    return tasksList.map((t) => Task.fromJson(t)).toList();
  }

  /// Get weekly tasks
  Future<List<Task>> getWeeklyTasks() async {
    final response = await _apiClient.get(ApiConstants.weeklyTasks);
    
    // Backend returns tasks_by_date grouped structure
    final tasksByDate = response['tasks_by_date'] as Map<String, dynamic>?;
    if (tasksByDate == null) return [];
    
    final List<Task> tasks = [];
    for (final dateKey in tasksByDate.keys) {
      final dayTasks = tasksByDate[dateKey] as List;
      for (final taskJson in dayTasks) {
        tasks.add(Task.fromJson(taskJson));
      }
    }
    return tasks;
  }

  /// Create a new task
  Future<Task> createTask({
    required String title,
    String? description,
    required DateTime scheduledDate,
    int estimatedMinutes = 30,
    String? goalId,
  }) async {
    final response = await _apiClient.post(
      ApiConstants.tasks,
      body: {
        'title': title,
        'description': description,
        'scheduled_date': scheduledDate.toIso8601String().split('T')[0],
        'estimated_minutes': estimatedMinutes,
        'goal_id': goalId != null ? int.parse(goalId) : null,
      },
    );
    return Task.fromJson(response);
  }

  /// Update a task
  Future<Task> updateTask(String taskId, {
    String? title,
    String? description,
    DateTime? scheduledDate,
    int? estimatedMinutes,
    String? status,
  }) async {
    final body = <String, dynamic>{};
    if (title != null) body['title'] = title;
    if (description != null) body['description'] = description;
    if (scheduledDate != null) {
      body['scheduled_date'] = scheduledDate.toIso8601String().split('T')[0];
    }
    if (estimatedMinutes != null) body['estimated_minutes'] = estimatedMinutes;
    if (status != null) body['status'] = status;

    final response = await _apiClient.put(
      ApiConstants.taskById(taskId),
      body: body,
    );
    return Task.fromJson(response);
  }

  /// Complete a task
  Future<Task> completeTask(String taskId, {int? actualMinutes}) async {
    final response = await _apiClient.post(
      ApiConstants.completeTask(taskId),
      body: {
        'actual_minutes': actualMinutes,
      },
    );
    return Task.fromJson(response);
  }

  /// Uncomplete a task (mark as pending again)
  Future<Task> uncompleteTask(String taskId) async {
    // Use updateTask to set status back to pending
    return await updateTask(taskId, status: 'pending');
  }

  /// Start timer for a task
  Future<Task> startTimer(String taskId) async {
    final response = await _apiClient.post(
      '${ApiConstants.taskById(taskId)}/timer',
      body: {'action': 'start'},
    );
    return Task.fromJson(response);
  }

  /// Stop timer for a task
  Future<Task> stopTimer(String taskId, {int minutesWorked = 0}) async {
    final response = await _apiClient.post(
      '${ApiConstants.taskById(taskId)}/timer',
      body: {
        'action': 'stop',
        'minutes_worked': minutesWorked,
      },
    );
    return Task.fromJson(response);
  }

  /// Delete a task
  Future<void> deleteTask(String taskId) async {
    await _apiClient.delete(ApiConstants.taskById(taskId));
  }
}

/// Response for today's task
class TodayTaskResponse {
  final Task? task;
  final bool hasTask;
  final String message;
  final int? dailyCommitmentMinutes;

  TodayTaskResponse({
    this.task,
    required this.hasTask,
    required this.message,
    this.dailyCommitmentMinutes,
  });

  factory TodayTaskResponse.fromJson(Map<String, dynamic> json) {
    return TodayTaskResponse(
      task: json['task'] != null ? Task.fromJson(json['task']) : null,
      hasTask: json['has_task'] ?? false,
      message: json['message'] ?? '',
      dailyCommitmentMinutes: json['daily_commitment_minutes'],
    );
  }
}
