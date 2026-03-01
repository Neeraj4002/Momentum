import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trajectory/core/theme/colors.dart';
import 'package:trajectory/core/theme/spacing.dart';
import 'package:trajectory/core/theme/typography.dart';
import 'package:trajectory/models/task.dart';
import 'package:trajectory/providers/task_provider.dart';

/// Timer Screen - Focus timer for tasks with task selection
/// Redesigned with "Thoughtful Clarity" - calm, distraction-free focus zone
class TimerScreen extends ConsumerStatefulWidget {
  const TimerScreen({super.key});

  @override
  ConsumerState<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends ConsumerState<TimerScreen> {
  Timer? _timer;
  bool _isRunning = false;
  int _elapsedSeconds = 0;
  bool _isPaused = false;
  Task? _selectedTask;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  void _loadTasks() {
    Future.microtask(() {
      ref.read(tasksListProvider.notifier).loadWeeklyTasks();
      ref.read(todayTaskProvider.notifier).loadTodayTask();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    if (_selectedTask == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a task first')),
      );
      return;
    }
    
    setState(() {
      _isRunning = true;
      _isPaused = false;
    });
    
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_isPaused) {
        setState(() {
          _elapsedSeconds++;
        });
      }
    });
  }

  void _pauseTimer() {
    setState(() {
      _isPaused = true;
    });
  }

  void _resumeTimer() {
    setState(() {
      _isPaused = false;
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
    });
  }

  Future<void> _completeSession() async {
    _stopTimer();
    
    final minutes = _elapsedSeconds ~/ 60;
    
    if (_selectedTask != null) {
      await ref.read(todayTaskProvider.notifier).completeTask(
        actualMinutes: minutes,
      );
    }
    
    if (mounted) {
      _showCompletionDialog(minutes);
    }
  }

  void _showCompletionDialog(int minutes) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: AppSpacing.borderRadiusLg,
        ),
        title: Row(
          children: [
            Icon(Icons.celebration_rounded, color: AppColors.forestGreen),
            AppSpacing.hGapBase,
            Text('Great Work!', style: AppTypography.h2),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'You focused for $minutes ${minutes == 1 ? "minute" : "minutes"}',
              style: AppTypography.h4.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            AppSpacing.vGapBase,
            if (_selectedTask != null)
              Text(
                'Task: ${_selectedTask!.title}',
                style: AppTypography.body.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _elapsedSeconds = 0;
                _selectedTask = null;
              });
              // Refresh today's task
              ref.read(todayTaskProvider.notifier).loadTodayTask();
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.forestGreen,
            ),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  String get _formattedTime {
    final hours = _elapsedSeconds ~/ 3600;
    final minutes = (_elapsedSeconds % 3600) ~/ 60;
    final seconds = _elapsedSeconds % 60;
    
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final todayTask = ref.watch(todayTaskProvider);
    final tasksState = ref.watch(tasksListProvider);
    
    // Auto-select today's task if available and nothing selected
    if (_selectedTask == null && todayTask.task != null && !_isRunning) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() {
          _selectedTask = todayTask.task;
        });
      });
    }
    
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Focus Timer'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: _isRunning 
          ? _buildTimerView()
          : _buildTaskSelectionView(todayTask, tasksState),
      ),
    );
  }

  Widget _buildTaskSelectionView(TodayTaskState todayTask, TasksListState tasksState) {
    return SingleChildScrollView(
      padding: AppSpacing.screenInsets,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Today's recommended task
          if (todayTask.task != null) ...[
            Text(
              'Today\'s Focus',
              style: AppTypography.h3.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            AppSpacing.vGapBase,
            _buildTaskCard(todayTask.task!, isRecommended: true),
            AppSpacing.vGapLg,
          ],
          
          // Other tasks to choose from
          if (tasksState.tasks.isNotEmpty) ...[
            Text(
              'Or choose a different task',
              style: AppTypography.h3.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            AppSpacing.vGapBase,
            ...tasksState.tasks
              .where((t) => t.id != todayTask.task?.id && t.status != TaskStatus.completed)
              .take(5)
              .map((task) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: _buildTaskCard(task),
              )),
          ],
          
          if (todayTask.task == null && tasksState.tasks.isEmpty) ...[
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppSpacing.vGapXl,
                  Icon(
                    Icons.timer_outlined,
                    size: 80,
                    color: AppColors.warmIndigo.withOpacity(0.4),
                  ),
                  AppSpacing.vGapLg,
                  Text(
                    'No tasks available',
                    style: AppTypography.h2.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  AppSpacing.vGapSm,
                  Text(
                    'Create a task first to start focusing',
                    style: AppTypography.body.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
          
          AppSpacing.vGapXl,
          
          // Start button
          if (_selectedTask != null)
            SizedBox(
              width: double.infinity,
              height: AppSpacing.touchTarget + 12,
              child: FilledButton.icon(
                onPressed: _startTimer,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.warmIndigo,
                  shape: RoundedRectangleBorder(
                    borderRadius: AppSpacing.borderRadiusMd,
                  ),
                ),
                icon: const Icon(Icons.play_arrow_rounded, size: 28),
                label: Text('Start Focusing', style: AppTypography.button),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTaskCard(Task task, {bool isRecommended = false}) {
    final isSelected = _selectedTask?.id == task.id;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface1 : Colors.white,
        borderRadius: AppSpacing.borderRadiusLg,
        border: Border.all(
          color: isSelected 
            ? AppColors.warmIndigo 
            : Colors.transparent,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.08),
            blurRadius: isSelected ? 12 : 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            setState(() {
              _selectedTask = task;
            });
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: AppSpacing.cardInsets,
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: isRecommended 
                      ? AppColors.warmIndigo.withOpacity(0.1)
                      : Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: AppSpacing.borderRadiusMd,
                  ),
                  child: Icon(
                    isRecommended ? Icons.star_rounded : Icons.task_alt_rounded,
                    color: isRecommended 
                      ? AppColors.warmIndigo
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                AppSpacing.hGapBase,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isRecommended)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: 2,
                          ),
                          margin: const EdgeInsets.only(bottom: 4),
                          decoration: BoxDecoration(
                            color: AppColors.warmIndigo.withOpacity(0.1),
                            borderRadius: AppSpacing.borderRadiusSm,
                          ),
                          child: Text(
                            'RECOMMENDED',
                            style: AppTypography.overline.copyWith(
                              color: AppColors.warmIndigo,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      Text(
                        task.title,
                        style: AppTypography.h4.copyWith(
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      if (task.description != null && task.description!.isNotEmpty)
                        Text(
                          task.description!,
                          style: AppTypography.caption.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.timer_outlined,
                            size: 14,
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${task.estimatedMinutes} min',
                            style: AppTypography.caption.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (isSelected)
                  Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.warmIndigo,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimerView() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Padding(
      padding: AppSpacing.screenInsets,
      child: Column(
        children: [
          // Selected task info
          if (_selectedTask != null) ...[
            Container(
              padding: AppSpacing.cardInsets,
              decoration: BoxDecoration(
                color: AppColors.warmIndigo.withOpacity(0.1),
                borderRadius: AppSpacing.borderRadiusMd,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.task_alt_rounded,
                    color: AppColors.warmIndigo,
                  ),
                  AppSpacing.hGapBase,
                  Expanded(
                    child: Text(
                      _selectedTask!.title,
                      style: AppTypography.h4.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            AppSpacing.vGapLg,
          ],
          
          const Spacer(),
          
          // Timer display - Calm, centered focus
          Container(
            width: 280,
            height: 280,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDark 
                ? AppColors.darkSurface1
                : AppColors.warmIndigo.withOpacity(0.08),
              border: Border.all(
                color: AppColors.warmIndigo.withOpacity(0.3),
                width: 4,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.warmIndigo.withOpacity(0.15),
                  blurRadius: 40,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _formattedTime,
                    style: AppTypography.statNumber.copyWith(
                      fontSize: 48,
                      fontFamily: 'monospace',
                      letterSpacing: 4,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  AppSpacing.vGapSm,
                  Text(
                    _isPaused ? 'Paused' : 'Focusing...',
                    style: AppTypography.body.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          const Spacer(),
          
          // Timer controls - Clear, accessible
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Pause/Resume button
              SizedBox(
                width: 64,
                height: 64,
                child: ElevatedButton(
                  onPressed: _isPaused ? _resumeTimer : _pauseTimer,
                  style: ElevatedButton.styleFrom(
                    shape: const CircleBorder(),
                    padding: EdgeInsets.zero,
                    backgroundColor: isDark 
                      ? AppColors.darkSurface2
                      : AppColors.softTeal.withOpacity(0.15),
                    elevation: 0,
                  ),
                  child: Icon(
                    _isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                    size: 32,
                    color: AppColors.softTeal,
                  ),
                ),
              ),
              AppSpacing.hGapLg,
              // Complete button - Primary action
              SizedBox(
                width: 80,
                height: 80,
                child: ElevatedButton(
                  onPressed: _completeSession,
                  style: ElevatedButton.styleFrom(
                    shape: const CircleBorder(),
                    padding: EdgeInsets.zero,
                    backgroundColor: AppColors.forestGreen,
                    elevation: 4,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    size: 40,
                    color: Colors.white,
                  ),
                ),
              ),
              AppSpacing.hGapLg,
              // Stop button
              SizedBox(
                width: 64,
                height: 64,
                child: ElevatedButton(
                  onPressed: () => _showStopConfirmation(),
                  style: ElevatedButton.styleFrom(
                    shape: const CircleBorder(),
                    padding: EdgeInsets.zero,
                    backgroundColor: AppColors.coralRed.withOpacity(0.15),
                    elevation: 0,
                  ),
                  child: Icon(
                    Icons.stop_rounded,
                    size: 32,
                    color: AppColors.coralRed,
                  ),
                ),
              ),
            ],
          ),
          AppSpacing.vGapLg,
          Text(
            'Tap ✓ to complete your session',
            style: AppTypography.caption.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          AppSpacing.vGapLg,
        ],
      ),
    );
  }

  void _showStopConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: AppSpacing.borderRadiusLg,
        ),
        title: Text('Stop Timer?', style: AppTypography.h2),
        content: Text(
          'Do you want to stop without saving?',
          style: AppTypography.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _stopTimer();
              setState(() {
                _elapsedSeconds = 0;
              });
            },
            style: TextButton.styleFrom(
              foregroundColor: AppColors.coralRed,
            ),
            child: const Text('Stop'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              _completeSession();
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.forestGreen,
            ),
            child: const Text('Save & Stop'),
          ),
        ],
      ),
    );
  }
}
