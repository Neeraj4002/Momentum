import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:trajectory/core/theme/colors.dart';
import 'package:trajectory/core/theme/icons.dart';
import 'package:trajectory/core/theme/spacing.dart';
import 'package:trajectory/core/theme/typography.dart';
import 'package:trajectory/models/goal.dart';
import 'package:trajectory/providers/goal_provider.dart';

/// Goals Screen - View and manage goals
/// Uses chip selection instead of tabs for cleaner UX
class GoalsScreen extends ConsumerStatefulWidget {
  const GoalsScreen({super.key});

  @override
  ConsumerState<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends ConsumerState<GoalsScreen> {
  GoalHorizon _selectedHorizon = GoalHorizon.weekly;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(goalsProvider.notifier).loadGoals();
    });
  }

  @override
  Widget build(BuildContext context) {
    final goalsState = ref.watch(goalsProvider);
    final filteredGoals = _getFilteredGoals(goalsState);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Goals'),
      ),
      body: Column(
        children: [
          // Horizon Chip Selector
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: GoalHorizon.values
                    .where((h) => h != GoalHorizon.daily) // Skip daily
                    .map((horizon) => Padding(
                          padding: const EdgeInsets.only(right: AppSpacing.sm),
                          child: _HorizonChip(
                            horizon: horizon,
                            isSelected: _selectedHorizon == horizon,
                            onTap: () => setState(() => _selectedHorizon = horizon),
                          ),
                        ))
                    .toList(),
              ),
            ),
          ),
          
          // Goals List
          Expanded(
            child: goalsState.isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredGoals.isEmpty
                    ? _buildEmptyState(_selectedHorizon)
                    : RefreshIndicator(
                        onRefresh: () async {
                          await ref.read(goalsProvider.notifier).loadGoals();
                        },
                        child: ListView.builder(
                          padding: AppSpacing.screenInsets,
                          itemCount: filteredGoals.length,
                          itemBuilder: (context, index) {
                            return _buildGoalCard(filteredGoals[index]);
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: Container(
        height: 40,
        width: 130,
        child: FloatingActionButton.extended(
          onPressed: () => _showAddGoalDialog(),
          icon: PhosphorIcon(AppIcons.add),
          label: const Text('Add Goal'),
        ),
      ),
    );
  }

  List<Goal> _getFilteredGoals(GoalsState state) {
    switch (_selectedHorizon) {
      case GoalHorizon.weekly:
        return state.weeklyGoals;
      case GoalHorizon.monthly:
        return state.monthlyGoals;
      case GoalHorizon.yearly:
        return state.yearlyGoals;
      case GoalHorizon.longTerm:
        return state.longTermGoals;
      case GoalHorizon.daily:
        return state.goals;
    }
  }

  Widget _buildEmptyState(GoalHorizon horizon) {
    return Center(
      child: Padding(
        padding: AppSpacing.screenInsets,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            PhosphorIcon(
              AppIcons.goals,
              size: 80,
              color: AppColors.warmIndigo.withOpacity(0.5),
            ),
            AppSpacing.vGapLg,
            Text(
              'No ${horizon.displayName.toLowerCase()} goals yet',
              style: AppTypography.h2,
            ),
            AppSpacing.vGapSm,
            Text(
              _getEmptyMessage(horizon),
              style: AppTypography.body.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            AppSpacing.vGapLg,
            ElevatedButton.icon(
              onPressed: () => _showAddGoalDialog(defaultHorizon: horizon),
              icon: Icon(PhosphorIcons.plusCircle(PhosphorIconsStyle.regular)),
              label: Text('Add ${horizon.displayName} Goal'),
            ),
          ],
        ),
      ),
    );
  }

  String _getEmptyMessage(GoalHorizon horizon) {
    switch (horizon) {
      case GoalHorizon.weekly:
        return 'Set weekly goals to stay focused on what matters this week';
      case GoalHorizon.monthly:
        return 'Monthly goals help you make steady progress';
      case GoalHorizon.yearly:
        return 'Think about what you want to achieve this year';
      case GoalHorizon.longTerm:
        return 'Where do you see yourself in 5-10 years?';
      case GoalHorizon.daily:
        return 'Daily goals help you stay on track';
    }
  }

  Widget _buildGoalCard(Goal goal) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.base),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface1 : Colors.white,
        borderRadius: AppSpacing.borderRadiusLg,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showGoalDetails(goal),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: AppSpacing.cardInsets,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusColor(goal.status).withOpacity(0.15),
                        borderRadius: AppSpacing.borderRadiusSm,
                      ),
                      child: Text(
                        goal.status.value.toUpperCase(),
                        style: AppTypography.overline.copyWith(
                          color: _getStatusColor(goal.status),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (goal.category != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.warmIndigo.withOpacity(0.1),
                          borderRadius: AppSpacing.borderRadiusSm,
                        ),
                        child: Text(
                          goal.category!,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.warmIndigo,
                          ),
                        ),
                      ),
                  ],
                ),
                AppSpacing.vGapBase,
                Text(
                  goal.title,
                  style: AppTypography.h3.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                if (goal.description != null) ...[
                  AppSpacing.vGapSm,
                  Text(
                    goal.description!,
                    style: AppTypography.body.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (goal.targetDate != null) ...[
                  AppSpacing.vGapBase,
                  Row(
                    children: [
                      PhosphorIcon(
                        AppIcons.calendar,
                        size: 16,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Target: ${_formatDate(goal.targetDate!)}',
                        style: AppTypography.caption.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(GoalStatus status) {
    switch (status) {
      case GoalStatus.active:
        return Colors.blue;
      case GoalStatus.completed:
        return Colors.green;
      case GoalStatus.archived:
        return Colors.grey;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.month}/${date.day}/${date.year}';
  }

  void _showGoalDetails(Goal goal) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.5,
        minChildSize: 0.3,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        goal.horizon.displayName,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusColor(goal.status).withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        goal.status.value.toUpperCase(),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: _getStatusColor(goal.status),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  goal.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                if (goal.description != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    goal.description!,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
                if (goal.category != null) ...[
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Icon(
                        Icons.category,
                        size: 16,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        goal.category!,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ],
                const Spacer(),
                if (goal.status == GoalStatus.active)
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            Navigator.pop(context);
                            await ref.read(goalsProvider.notifier).deleteGoal(goal.id);
                          },
                          icon: const Icon(Icons.delete_outline, size: 18),
                          label: const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('Delete'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            Navigator.pop(context);
                            await ref.read(goalsProvider.notifier).completeGoal(goal.id);
                          },
                          icon: const Icon(Icons.check, size: 18),
                          label: const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('Complete'),
                          ),
                        ),
                      ),
                    ],
                  ),
                if (goal.status == GoalStatus.completed)
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            Navigator.pop(context);
                            await ref.read(goalsProvider.notifier).deleteGoal(goal.id);
                          },
                          icon: const Icon(Icons.delete_outline, size: 18),
                          label: const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('Delete'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                            foregroundColor: Theme.of(context).colorScheme.onSurface,
                          ),
                          onPressed: () async {
                            Navigator.pop(context);
                            await ref.read(goalsProvider.notifier).uncompleteGoal(goal.id);
                          },
                          icon: const Icon(Icons.undo, size: 18),
                          label: const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('Undo'),
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showAddGoalDialog({GoalHorizon? defaultHorizon}) {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    GoalHorizon selectedHorizon = defaultHorizon ?? GoalHorizon.weekly;
    String? selectedCategory;
    
    final categories = ['Career', 'Health', 'Learning', 'Finance', 'Relationships', 'Personal'];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('Add Goal'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Goal title',
                      hintText: 'What do you want to achieve?',
                    ),
                    autofocus: true,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: descController,
                    decoration: const InputDecoration(
                      labelText: 'Description (optional)',
                      hintText: 'Why is this important?',
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Time horizon',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      GoalHorizon.weekly,
                      GoalHorizon.monthly,
                      GoalHorizon.yearly,
                      GoalHorizon.longTerm,
                    ].map((horizon) {
                      return ChoiceChip(
                        label: Text(horizon.displayName),
                        selected: selectedHorizon == horizon,
                        onSelected: (selected) {
                          if (selected) {
                            setDialogState(() => selectedHorizon = horizon);
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Category (optional)',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: categories.map((cat) {
                      return ChoiceChip(
                        label: Text(cat),
                        selected: selectedCategory == cat,
                        onSelected: (selected) {
                          setDialogState(() {
                            selectedCategory = selected ? cat : null;
                          });
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (titleController.text.isEmpty) return;
                  
                  Navigator.pop(context);
                  
                  await ref.read(goalsProvider.notifier).createGoal(
                    title: titleController.text,
                    description: descController.text.isNotEmpty 
                        ? descController.text 
                        : null,
                    goalType: selectedHorizon.value,
                    lifeArea: selectedCategory?.toLowerCase(),
                  );
                },
                child: const Text('Add'),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Horizon selection chip
class _HorizonChip extends StatelessWidget {
  final GoalHorizon horizon;
  final bool isSelected;
  final VoidCallback onTap;

  const _HorizonChip({
    required this.horizon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppSpacing.borderRadiusMd,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.warmIndigo
                : isDark
                    ? AppColors.darkSurface1
                    : AppColors.warmIndigo.withOpacity(0.08),
            borderRadius: AppSpacing.borderRadiusMd,
            border: Border.all(
              color: isSelected
                  ? AppColors.warmIndigo
                  : AppColors.warmIndigo.withOpacity(0.2),
              width: 1.5,
            ),
          ),
          child: Text(
            horizon.displayName,
            style: AppTypography.button.copyWith(
              color: isSelected
                  ? Colors.white
                  : AppColors.warmIndigo,
            ),
          ),
        ),
      ),
    );
  }
}
