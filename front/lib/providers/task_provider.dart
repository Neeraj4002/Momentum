import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trajectory/models/task.dart';
import 'package:trajectory/providers/auth_provider.dart';
import 'package:trajectory/services/task_service.dart';

/// Task Service Provider
final taskServiceProvider = Provider<TaskService>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return TaskService(apiClient: apiClient);
});

/// Today's Task State
class TodayTaskState {
  final Task? task;
  final bool hasTask;
  final String message;
  final int? dailyCommitmentMinutes;
  final bool isLoading;
  final String? error;

  const TodayTaskState({
    this.task,
    this.hasTask = false,
    this.message = '',
    this.dailyCommitmentMinutes,
    this.isLoading = false,
    this.error,
  });

  TodayTaskState copyWith({
    Task? task,
    bool? hasTask,
    String? message,
    int? dailyCommitmentMinutes,
    bool? isLoading,
    String? error,
  }) {
    return TodayTaskState(
      task: task ?? this.task,
      hasTask: hasTask ?? this.hasTask,
      message: message ?? this.message,
      dailyCommitmentMinutes: dailyCommitmentMinutes ?? this.dailyCommitmentMinutes,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Today's Task Notifier
class TodayTaskNotifier extends StateNotifier<TodayTaskState> {
  final TaskService _taskService;

  TodayTaskNotifier(this._taskService) : super(const TodayTaskState());

  Future<void> loadTodayTask() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _taskService.getTodayTask();
      state = TodayTaskState(
        task: response.task,
        hasTask: response.hasTask,
        message: response.message,
        dailyCommitmentMinutes: response.dailyCommitmentMinutes,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> completeTask({int? actualMinutes}) async {
    if (state.task == null) return;
    
    state = state.copyWith(isLoading: true);
    try {
      await _taskService.completeTask(state.task!.id, actualMinutes: actualMinutes);
      await loadTodayTask(); // Reload to get next task or updated state
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Mark a completed task as uncompleted (e.g., if done accidentally)
  Future<void> uncompleteTask() async {
    if (state.task == null) return;
    
    state = state.copyWith(isLoading: true);
    try {
      await _taskService.uncompleteTask(state.task!.id);
      await loadTodayTask(); // Reload to reflect the change
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

/// Today's Task Provider
final todayTaskProvider = StateNotifierProvider<TodayTaskNotifier, TodayTaskState>((ref) {
  final taskService = ref.watch(taskServiceProvider);
  return TodayTaskNotifier(taskService);
});

/// Tasks List State
class TasksListState {
  final List<Task> tasks;
  final bool isLoading;
  final String? error;

  const TasksListState({
    this.tasks = const [],
    this.isLoading = false,
    this.error,
  });

  TasksListState copyWith({
    List<Task>? tasks,
    bool? isLoading,
    String? error,
  }) {
    return TasksListState(
      tasks: tasks ?? this.tasks,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Tasks List Notifier
class TasksListNotifier extends StateNotifier<TasksListState> {
  final TaskService _taskService;

  TasksListNotifier(this._taskService) : super(const TasksListState());

  Future<void> loadTasks({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final tasks = await _taskService.getTasks(
        startDate: startDate,
        endDate: endDate,
      );
      state = TasksListState(tasks: tasks, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadWeeklyTasks() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final tasks = await _taskService.getWeeklyTasks();
      state = TasksListState(tasks: tasks, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<Task?> createTask({
    required String title,
    String? description,
    required DateTime scheduledDate,
    int estimatedMinutes = 30,
    String? goalId,
  }) async {
    try {
      final task = await _taskService.createTask(
        title: title,
        description: description,
        scheduledDate: scheduledDate,
        estimatedMinutes: estimatedMinutes,
        goalId: goalId,
      );
      state = state.copyWith(tasks: [...state.tasks, task]);
      return task;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return null;
    }
  }

  Future<void> updateTask(
    String taskId, {
    String? title,
    String? description,
    DateTime? scheduledDate,
    int? estimatedMinutes,
  }) async {
    try {
      final updatedTask = await _taskService.updateTask(
        taskId,
        title: title,
        description: description,
        scheduledDate: scheduledDate,
        estimatedMinutes: estimatedMinutes,
      );
      state = state.copyWith(
        tasks: state.tasks.map((t) => t.id == taskId ? updatedTask : t).toList(),
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> deleteTask(String taskId) async {
    try {
      await _taskService.deleteTask(taskId);
      state = state.copyWith(
        tasks: state.tasks.where((t) => t.id != taskId).toList(),
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

/// Tasks List Provider
final tasksListProvider = StateNotifierProvider<TasksListNotifier, TasksListState>((ref) {
  final taskService = ref.watch(taskServiceProvider);
  return TasksListNotifier(taskService);
});

/// Timer State
class TimerState {
  final bool isRunning;
  final int elapsedSeconds;
  final String? taskId;
  final DateTime? startTime;

  const TimerState({
    this.isRunning = false,
    this.elapsedSeconds = 0,
    this.taskId,
    this.startTime,
  });

  TimerState copyWith({
    bool? isRunning,
    int? elapsedSeconds,
    String? taskId,
    DateTime? startTime,
  }) {
    return TimerState(
      isRunning: isRunning ?? this.isRunning,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      taskId: taskId ?? this.taskId,
      startTime: startTime ?? this.startTime,
    );
  }

  int get elapsedMinutes => elapsedSeconds ~/ 60;
  
  String get formattedTime {
    final hours = elapsedSeconds ~/ 3600;
    final minutes = (elapsedSeconds % 3600) ~/ 60;
    final seconds = elapsedSeconds % 60;
    
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}

/// Timer Notifier
class TimerNotifier extends StateNotifier<TimerState> {
  TimerNotifier() : super(const TimerState());

  void startTimer(String taskId) {
    state = TimerState(
      isRunning: true,
      elapsedSeconds: 0,
      taskId: taskId,
      startTime: DateTime.now(),
    );
  }

  void tick() {
    if (state.isRunning) {
      state = state.copyWith(elapsedSeconds: state.elapsedSeconds + 1);
    }
  }

  void pauseTimer() {
    state = state.copyWith(isRunning: false);
  }

  void resumeTimer() {
    state = state.copyWith(isRunning: true);
  }

  void stopTimer() {
    state = const TimerState();
  }

  void resetTimer() {
    state = state.copyWith(elapsedSeconds: 0);
  }
}

/// Timer Provider
final timerProvider = StateNotifierProvider<TimerNotifier, TimerState>((ref) {
  return TimerNotifier();
});
