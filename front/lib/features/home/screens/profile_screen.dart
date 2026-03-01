import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:trajectory/core/router/app_router.dart';
import 'package:trajectory/core/theme/colors.dart';
import 'package:trajectory/core/theme/icons.dart';
import 'package:trajectory/core/theme/spacing.dart';
import 'package:trajectory/core/theme/typography.dart';
import 'package:trajectory/models/notification.dart' as notif;
import 'package:trajectory/providers/auth_provider.dart';
import 'package:trajectory/providers/notification_provider.dart';
import 'package:trajectory/providers/progress_provider.dart';

/// Profile Screen - User profile and settings
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(notificationSettingsProvider.notifier).loadSettings();
      ref.read(streakProvider.notifier).loadStreak();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final user = authState.user;
    final notificationState = ref.watch(notificationSettingsProvider);
    final streak = ref.watch(streakProvider);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Profile'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // User Info Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                    child: Text(
                      user?.fullName.substring(0, 1).toUpperCase() ?? 'U',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    user?.fullName ?? 'User',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user?.email ?? '',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).textTheme.bodySmall?.color,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Stats row
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Expanded(
                          child: _StatItem(
                            label: 'Streak',
                            value: '${streak.currentStreak}',
                            icon: AppIcons.streakFill,
                            color: Colors.orange,
                          ),
                        ),
                        Expanded(
                          child: _StatItem(
                            label: 'Best',
                            value: '${streak.longestStreak}',
                            icon: AppIcons.trophyFill,
                            color: Colors.amber,
                          ),
                        ),
                        Expanded(
                          child: _StatItem(
                            label: 'Goal',
                            value: '${user?.dailyCommitmentMinutes ?? 30}m',
                            icon: AppIcons.timerFill,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Notification Settings Section
          Text(
            'Notifications',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          if (notificationState.isLoading)
            const Center(child: CircularProgressIndicator())
          else if (notificationState.settings != null)
            _NotificationSettingsCard(
              settings: notificationState.settings!,
              onToggleNotifications: (enabled) {
                ref.read(notificationSettingsProvider.notifier)
                    .toggleNotifications(enabled);
              },
              onToggleDailyReminder: (enabled) {
                ref.read(notificationSettingsProvider.notifier)
                    .toggleDailyReminder(enabled);
              },
              onToggleEveningCheckin: (enabled) {
                ref.read(notificationSettingsProvider.notifier)
                    .toggleEveningCheckin(enabled);
              },
              onToggleMotivational: (enabled) {
                ref.read(notificationSettingsProvider.notifier)
                    .toggleMotivational(enabled);
              },
              onChangeDailyTime: () => _selectTime(
                context,
                notificationState.settings!.dailyReminderTimeOfDay,
                (time) {
                  ref.read(notificationSettingsProvider.notifier)
                      .setDailyReminderTime(time);
                },
              ),
              onChangeEveningTime: () => _selectTime(
                context,
                notificationState.settings!.eveningCheckinTimeOfDay,
                (time) {
                  ref.read(notificationSettingsProvider.notifier)
                      .setEveningCheckinTime(time);
                },
              ),
            ),

          const SizedBox(height: 24),

          // Preview Notifications Section
          Text(
            'Preview Notifications',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _PreviewButton(
                  label: 'Morning',
                  icon: AppIcons.sun,
                  onTap: () => _previewNotification(context, 'morning'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _PreviewButton(
                  label: 'Evening',
                  icon: AppIcons.moon,
                  onTap: () => _previewNotification(context, 'evening'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _PreviewButton(
                  label: 'Motivation',
                  icon: AppIcons.heartFill,
                  onTap: () => _previewNotification(context, 'motivational'),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Account Section
          Text(
            'Account',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: PhosphorIcon(AppIcons.person),
                  title: const Text('Edit Profile'),
                  trailing: PhosphorIcon(AppIcons.chevronRight),
                  onTap: () => _showEditProfileDialog(),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: PhosphorIcon(AppIcons.settings),
                  title: const Text('Edit Preferences'),
                  subtitle: const Text('Daily goal, time horizon'),
                  trailing: PhosphorIcon(AppIcons.chevronRight),
                  onTap: () => _showEditPreferencesDialog(),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: PhosphorIcon(AppIcons.notification),
                  title: const Text('Notification History'),
                  trailing: PhosphorIcon(AppIcons.chevronRight),
                  onTap: () => _showNotificationHistory(),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: PhosphorIcon(
                    AppIcons.logout,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  title: Text(
                    'Logout',
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                  onTap: () => _showLogoutDialog(),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // App Info
          Center(
            child: Text(
              'Trajectory v1.0.0',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              'Direction over time',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Future<void> _selectTime(
    BuildContext context,
    notif.TimeOfDay currentTime,
    Function(notif.TimeOfDay) onSelected,
  ) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: currentTime.hour, minute: currentTime.minute),
    );
    if (picked != null) {
      onSelected(notif.TimeOfDay(hour: picked.hour, minute: picked.minute));
    }
  }

  void _previewNotification(BuildContext context, String type) async {
    final service = ref.read(notificationServiceProvider);
    
    try {
      final notif.NotificationPreview preview;
      switch (type) {
        case 'morning':
          preview = await service.previewMorning();
          break;
        case 'evening':
          preview = await service.previewEvening();
          break;
        case 'motivational':
          preview = await service.previewMotivational();
          break;
        default:
          return;
      }

      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Row(
              children: [
                Icon(
                  type == 'morning' ? Icons.wb_sunny 
                      : type == 'evening' ? Icons.nightlight_round 
                      : Icons.favorite,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(preview.title)),
              ],
            ),
            content: Text(preview.body),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  void _showEditProfileDialog() {
    final user = ref.read(authStateProvider).user;
    final nameController = TextEditingController(text: user?.fullName ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Full Name',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              if (nameController.text.isNotEmpty) {
                await ref.read(authStateProvider.notifier).updateProfile(
                  fullName: nameController.text,
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showEditPreferencesDialog() {
    final user = ref.read(authStateProvider).user;
    int selectedMinutes = user?.dailyCommitmentMinutes ?? 30;
    int selectedTimeHorizon = user?.timeHorizon ?? 12;
    
    final commitmentOptions = [15, 30, 45, 60, 90, 120];
    final horizonOptions = [
      {'months': 3, 'label': '3 months'},
      {'months': 6, 'label': '6 months'},
      {'months': 12, 'label': '1 year'},
      {'months': 24, 'label': '2 years'},
    ];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: AppSpacing.borderRadiusLg,
            ),
            title: Row(
              children: [
                PhosphorIcon(AppIcons.settings, color: AppColors.warmIndigo),
                const SizedBox(width: 12),
                const Text('Edit Preferences'),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Daily commitment
                  Text(
                    'Daily Focus Time',
                    style: AppTypography.h4.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'How many minutes can you commit each day?',
                    style: AppTypography.caption.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: commitmentOptions.map((mins) {
                      final isSelected = selectedMinutes == mins;
                      return ChoiceChip(
                        label: Text('$mins min'),
                        selected: isSelected,
                        selectedColor: AppColors.warmIndigo.withOpacity(0.2),
                        onSelected: (selected) {
                          if (selected) {
                            setDialogState(() => selectedMinutes = mins);
                          }
                        },
                      );
                    }).toList(),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Time horizon
                  Text(
                    'Planning Horizon',
                    style: AppTypography.h4.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'How far ahead do you want to plan?',
                    style: AppTypography.caption.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: horizonOptions.map((option) {
                      final months = option['months'] as int;
                      final label = option['label'] as String;
                      final isSelected = selectedTimeHorizon == months;
                      return ChoiceChip(
                        label: Text(label),
                        selected: isSelected,
                        selectedColor: AppColors.warmIndigo.withOpacity(0.2),
                        onSelected: (selected) {
                          if (selected) {
                            setDialogState(() => selectedTimeHorizon = months);
                          }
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
                  Navigator.pop(context);
                  await ref.read(authStateProvider.notifier).updateProfile(
                    dailyCommitmentMinutes: selectedMinutes,
                    timeHorizon: selectedTimeHorizon,
                  );
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('Preferences updated'),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: AppSpacing.borderRadiusSm,
                        ),
                      ),
                    );
                  }
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showNotificationHistory() {
    ref.read(notificationHistoryProvider.notifier).loadHistory();
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          return Consumer(
            builder: (context, ref, child) {
              final historyState = ref.watch(notificationHistoryProvider);
              
              return Column(
                children: [
                  const SizedBox(height: 8),
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Notification History',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  Expanded(
                    child: historyState.isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : historyState.logs.isEmpty
                            ? const Center(child: Text('No notifications yet'))
                            : ListView.builder(
                                controller: scrollController,
                                itemCount: historyState.logs.length,
                                itemBuilder: (context, index) {
                                  final log = historyState.logs[index];
                                  return ListTile(
                                    leading: Icon(
                                      log.notificationType == 'daily_reminder'
                                          ? Icons.wb_sunny
                                          : log.notificationType == 'evening_checkin'
                                              ? Icons.nightlight_round
                                              : Icons.favorite,
                                      color: log.opened 
                                          ? Colors.grey 
                                          : Theme.of(context).colorScheme.primary,
                                    ),
                                    title: Text(log.title),
                                    subtitle: Text(log.body),
                                    trailing: Text(
                                      _formatDateTime(log.sentAt),
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                  );
                                },
                              ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  String _formatDateTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    
    if (diff.inDays == 0) {
      return '${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
    } else if (diff.inDays == 1) {
      return 'Yesterday';
    } else if (diff.inDays < 7) {
      return '${diff.inDays} days ago';
    } else {
      return '${dt.month}/${dt.day}';
    }
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(authStateProvider.notifier).logout();
              if (mounted) {
                this.context.go(AppRoutes.login);
              }
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final PhosphorIconData icon;
  final Color color;

  const _StatItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 28,
          child: PhosphorIcon(icon, color: color, size: 32),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _NotificationSettingsCard extends StatelessWidget {
  final notif.NotificationSettings settings;
  final Function(bool) onToggleNotifications;
  final Function(bool) onToggleDailyReminder;
  final Function(bool) onToggleEveningCheckin;
  final Function(bool) onToggleMotivational;
  final VoidCallback onChangeDailyTime;
  final VoidCallback onChangeEveningTime;

  const _NotificationSettingsCard({
    required this.settings,
    required this.onToggleNotifications,
    required this.onToggleDailyReminder,
    required this.onToggleEveningCheckin,
    required this.onToggleMotivational,
    required this.onChangeDailyTime,
    required this.onChangeEveningTime,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          SwitchListTile(
            title: const Text('Enable Notifications'),
            subtitle: const Text('Master toggle for all notifications'),
            value: settings.notificationsEnabled,
            onChanged: onToggleNotifications,
          ),
          if (settings.notificationsEnabled) ...[
            const Divider(height: 1),
            SwitchListTile(
              title: const Text('Daily Reminder'),
              subtitle: Text('At ${settings.dailyReminderTimeOfDay.format()}'),
              value: settings.dailyReminderEnabled,
              onChanged: onToggleDailyReminder,
              secondary: IconButton(
                icon: PhosphorIcon(AppIcons.clock),
                onPressed: settings.dailyReminderEnabled ? onChangeDailyTime : null,
              ),
            ),
            const Divider(height: 1),
            SwitchListTile(
              title: const Text('Evening Check-in'),
              subtitle: Text('At ${settings.eveningCheckinTimeOfDay.format()}'),
              value: settings.eveningCheckinEnabled,
              onChanged: onToggleEveningCheckin,
              secondary: IconButton(
                icon: PhosphorIcon(AppIcons.clock),
                onPressed: settings.eveningCheckinEnabled ? onChangeEveningTime : null,
              ),
            ),
            const Divider(height: 1),
            SwitchListTile(
              title: const Text('Motivational Messages'),
              subtitle: const Text('Occasional reminders of your goals'),
              value: settings.motivationalMessagesEnabled,
              onChanged: onToggleMotivational,
            ),
          ],
        ],
      ),
    );
  }
}

class _PreviewButton extends StatelessWidget {
  final String label;
  final PhosphorIconData icon;
  final VoidCallback onTap;

  const _PreviewButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Column(
            children: [
              PhosphorIcon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 8),
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
