import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:trajectory/core/constants/app_constants.dart';
import 'package:trajectory/core/router/app_router.dart';
import 'package:trajectory/core/theme/colors.dart';
import 'package:trajectory/core/theme/spacing.dart';
import 'package:trajectory/core/theme/typography.dart';
import 'package:trajectory/features/onboarding/widgets/onboarding_page.dart';
import 'package:trajectory/models/onboarding.dart';
import 'package:trajectory/providers/auth_provider.dart';
import 'package:trajectory/providers/goal_provider.dart';
import 'package:trajectory/providers/onboarding_provider.dart';
import 'package:trajectory/providers/task_provider.dart';
import 'package:trajectory/widgets/loading_button.dart';
import 'package:trajectory/widgets/selectable_chip.dart';

/// Onboarding Screen - 8 step onboarding flow
/// Redesigned with "Thoughtful Clarity" design system
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  final TextEditingController _yearlyGoalController = TextEditingController();
  final TextEditingController _month1Controller = TextEditingController();
  final TextEditingController _month2Controller = TextEditingController();
  final Map<String, TextEditingController> _outcomeControllers = {};

  @override
  void initState() {
    super.initState();
    // Add listeners to trigger rebuild when text changes
    _yearlyGoalController.addListener(_onTextChanged);
    _month1Controller.addListener(_onTextChanged);
    _month2Controller.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _yearlyGoalController.removeListener(_onTextChanged);
    _month1Controller.removeListener(_onTextChanged);
    _month2Controller.removeListener(_onTextChanged);
    _pageController.dispose();
    _yearlyGoalController.dispose();
    _month1Controller.dispose();
    _month2Controller.dispose();
    for (var controller in _outcomeControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _nextPage() {
    final currentStep = ref.read(onboardingStepProvider);
    if (currentStep < 7) {
      ref.read(onboardingStepProvider.notifier).state = currentStep + 1;
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousPage() {
    final currentStep = ref.read(onboardingStepProvider);
    if (currentStep > 0) {
      ref.read(onboardingStepProvider.notifier).state = currentStep - 1;
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _completeOnboarding() async {
    final onboardingData = ref.read(onboardingProvider);
    final storage = ref.read(storageServiceProvider);
    final goalsNotifier = ref.read(goalsProvider.notifier);
    
    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Setting up your goals...'),
              ],
            ),
          ),
        ),
      ),
    );
    
    try {
      // Update user profile with onboarding data
      await ref.read(authStateProvider.notifier).updateProfile(
        timeHorizon: onboardingData.timeHorizon,
        dailyCommitmentMinutes: onboardingData.dailyCommitmentMinutes,
      );
      
      // Create long-term goals from life direction outcomes
      for (final direction in onboardingData.lifeDirections) {
        final outcome = onboardingData.outcomes[direction];
        if (outcome != null && outcome.isNotEmpty) {
          await goalsNotifier.createGoal(
            title: outcome,
            description: 'Long-term vision for $direction',
            goalType: 'long_term',
            lifeArea: _mapDirectionToLifeArea(direction),
          );
        }
      }
      
      // Create yearly goal
      final yearlyGoal = onboardingData.yearlyGoal;
      if (yearlyGoal != null && yearlyGoal.isNotEmpty) {
        await goalsNotifier.createGoal(
          title: yearlyGoal,
          description: 'My goal for this year',
          goalType: 'yearly',
        );
      }
      
      // Create monthly goals
      final month1Focus = onboardingData.month1Focus;
      if (month1Focus != null && month1Focus.isNotEmpty) {
        await goalsNotifier.createGoal(
          title: month1Focus,
          description: 'Focus for this month',
          goalType: 'monthly',
        );
      }
      final month2Focus = onboardingData.month2Focus;
      if (month2Focus != null && month2Focus.isNotEmpty) {
        await goalsNotifier.createGoal(
          title: month2Focus,
          description: 'Focus for next month',
          goalType: 'monthly',
        );
      }
      
      // Create a weekly goal from month focus to bootstrap daily tasks
      if (month1Focus != null && month1Focus.isNotEmpty) {
        final weeklyGoal = await goalsNotifier.createGoal(
          title: 'Work on: $month1Focus',
          description: 'This week\'s focus derived from monthly goal',
          goalType: 'weekly',
        );
        
        // Generate a task for today from the weekly goal
        if (weeklyGoal != null) {
          await ref.read(tasksListProvider.notifier).createTask(
            title: 'Start working on $month1Focus',
            scheduledDate: DateTime.now(),
            estimatedMinutes: onboardingData.dailyCommitmentMinutes ?? 30,
            goalId: weeklyGoal.id,
          );
        }
      }
      
      // Mark onboarding complete
      await storage.setOnboardingComplete(true);
      
      // Close loading dialog
      if (mounted) Navigator.pop(context);
      
      if (mounted) {
        context.go(AppRoutes.home);
      }
    } catch (e) {
      // Close loading dialog
      if (mounted) Navigator.pop(context);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error setting up goals: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }
  
  String _mapDirectionToLifeArea(String direction) {
    switch (direction.toLowerCase()) {
      case 'career / job':
      case 'career':
        return 'career';
      case 'skills':
        return 'skills';
      case 'money / independence':
      case 'money':
        return 'money';
      case 'health':
        return 'health';
      case 'side projects / startup':
      case 'side projects':
        return 'side_projects';
      case 'higher studies':
        return 'higher_studies';
      default:
        return 'other';
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentStep = ref.watch(onboardingStepProvider);
    final onboardingData = ref.watch(onboardingProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Progress indicator - subtle, encouraging
            Padding(
              padding: AppSpacing.screenInsets,
              child: Row(
                children: [
                  if (currentStep > 0)
                    IconButton(
                      onPressed: _previousPage,
                      icon: Icon(
                        Icons.arrow_back_rounded,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    )
                  else
                    const SizedBox(width: 48),
                  Expanded(
                    child: LinearProgressIndicator(
                      value: (currentStep + 1) / 8,
                      backgroundColor: AppColors.warmIndigo.withOpacity(0.15),
                      color: AppColors.warmIndigo,
                      borderRadius: AppSpacing.borderRadiusSm,
                    ),
                  ),
                  AppSpacing.hGapBase,
                  Text(
                    '${currentStep + 1}/8',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.warmIndigo,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            
            // Page content
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  // Screen 1: Reality Hook
                  _buildRealityHookPage(),
                  
                  // Screen 2: Time Horizon
                  _buildTimeHorizonPage(onboardingData),
                  
                  // Screen 3: Life Direction
                  _buildLifeDirectionPage(onboardingData),
                  
                  // Screen 4: Outcome Definition
                  _buildOutcomePage(onboardingData),
                  
                  // Screen 5: 1-Year Compression
                  _buildYearlyGoalPage(),
                  
                  // Screen 6: Skill Focus
                  _buildSkillFocusPage(onboardingData),
                  
                  // Screen 7: Monthly Planning
                  _buildMonthlyPlanningPage(),
                  
                  // Screen 8: Daily Commitment
                  _buildDailyCommitmentPage(onboardingData),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRealityHookPage() {
    return OnboardingPage(
      title: 'Most students don\'t fail',
      subtitle: '— they drift.',
      description: 
          'You have ambitions. You have time. But without a system, '
          'college years slip by.\n\n'
          'Trajectory helps you convert long-term goals into daily action.',
      child: Column(
        children: [
          AppSpacing.vGapXl,
          LoadingButton(
            onPressed: _nextPage,
            text: 'Create My Plan',
          ),
          AppSpacing.vGapBase,
          TextButton(
            onPressed: () => context.go(AppRoutes.home),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            child: const Text('Skip for now'),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeHorizonPage(OnboardingData data) {
    return OnboardingPage(
      title: 'How far ahead do you want to think?',
      description: 'Choose your planning horizon. This sets the timeframe for your long-term vision.',
      child: Column(
        children: [
          AppSpacing.vGapLg,
          OptionCard(
            title: '5 Years',
            subtitle: 'Perfect for students early in their journey',
            icon: Icons.timer_outlined,
            isSelected: data.timeHorizon == 5,
            onTap: () {
              ref.read(onboardingProvider.notifier).setTimeHorizon(5);
            },
          ),
          AppSpacing.vGapBase,
          OptionCard(
            title: '10 Years',
            subtitle: 'For those with a longer-term vision',
            icon: Icons.calendar_month_outlined,
            isSelected: data.timeHorizon == 10,
            onTap: () {
              ref.read(onboardingProvider.notifier).setTimeHorizon(10);
            },
          ),
          const Spacer(),
          LoadingButton(
            onPressed: data.timeHorizon != null ? _nextPage : null,
            text: 'Continue',
          ),
          AppSpacing.vGapLg,
        ],
      ),
    );
  }

  Widget _buildLifeDirectionPage(OnboardingData data) {
    return OnboardingPage(
      title: 'What matters most to you?',
      description: 'In the next ${data.timeHorizon ?? 5} years, which areas do you want to focus on?',
      child: Column(
        children: [
          AppSpacing.vGapLg,
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: AppConstants.lifeDirections.map((direction) {
              return SelectableChip(
                label: direction,
                isSelected: data.lifeDirections.contains(direction),
                onTap: () {
                  ref.read(onboardingProvider.notifier).toggleLifeDirection(direction);
                },
              );
            }).toList(),
          ),
          const Spacer(),
          LoadingButton(
            onPressed: data.lifeDirections.isNotEmpty ? _nextPage : null,
            text: 'Continue',
          ),
          AppSpacing.vGapLg,
        ],
      ),
    );
  }

  Widget _buildOutcomePage(OnboardingData data) {
    // Create controllers for each selected direction
    for (var direction in data.lifeDirections) {
      if (!_outcomeControllers.containsKey(direction)) {
        _outcomeControllers[direction] = TextEditingController(
          text: data.outcomes[direction],
        );
      }
    }

    return OnboardingPage(
      title: 'Define your outcomes',
      description: 'In ${data.timeHorizon ?? 5} years, I want to be...',
      child: SingleChildScrollView(
        child: Column(
          children: [
            AppSpacing.vGapBase,
            ...data.lifeDirections.map((direction) {
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      direction,
                      style: AppTypography.h4.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    AppSpacing.vGapSm,
                    TextFormField(
                      controller: _outcomeControllers[direction],
                      maxLength: 100,
                      decoration: InputDecoration(
                        hintText: 'In ${data.timeHorizon} years, I want to...',
                      ),
                      onChanged: (value) {
                        ref.read(onboardingProvider.notifier)
                            .setOutcome(direction, value);
                      },
                    ),
                  ],
                ),
              );
            }),
            AppSpacing.vGapBase,
            LoadingButton(
              onPressed: _nextPage,
              text: 'Continue',
            ),
            AppSpacing.vGapLg,
          ],
        ),
      ),
    );
  }

  Widget _buildYearlyGoalPage() {
    return OnboardingPage(
      title: 'Let\'s be realistic',
      description: 'If the next 12 months go well, where should you be?',
      child: Column(
        children: [
          AppSpacing.vGapLg,
          TextFormField(
            controller: _yearlyGoalController,
            maxLines: 4,
            maxLength: 200,
            decoration: const InputDecoration(
              hintText: 'By this time next year, I will have...',
            ),
            onChanged: (value) {
              ref.read(onboardingProvider.notifier).setYearlyGoal(value);
            },
          ),
          const Spacer(),
          LoadingButton(
            onPressed: _yearlyGoalController.text.isNotEmpty ? _nextPage : null,
            text: 'Continue',
          ),
          AppSpacing.vGapLg,
        ],
      ),
    );
  }

  Widget _buildSkillFocusPage(OnboardingData data) {
    final suggestedSkills = [
      'Programming',
      'Writing',
      'Public Speaking',
      'Leadership',
      'Design',
      'Marketing',
      'Finance',
      'Communication',
      'Problem Solving',
      'Time Management',
    ];

    return OnboardingPage(
      title: 'What skills matter most this year?',
      description: 'Select up to 3 skills to focus on (${data.yearlySkills.length}/3)',
      child: Column(
        children: [
          AppSpacing.vGapBase,
          Expanded(
            child: SingleChildScrollView(
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: suggestedSkills.map((skill) {
                  return SelectableChip(
                    label: skill,
                    isSelected: data.yearlySkills.contains(skill),
                    onTap: () {
                      ref.read(onboardingProvider.notifier).toggleYearlySkill(skill);
                    },
                  );
                }).toList(),
              ),
            ),
          ),
          AppSpacing.vGapBase,
          LoadingButton(
            onPressed: data.yearlySkills.isNotEmpty ? _nextPage : null,
            text: 'Continue',
          ),
          AppSpacing.vGapLg,
        ],
      ),
    );
  }

  Widget _buildMonthlyPlanningPage() {
    return OnboardingPage(
      title: 'What\'s your focus for the next 1-2 months?',
      description: 'We\'ll start simple. You can adjust this anytime.',
      child: Column(
        children: [
          AppSpacing.vGapLg,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Month 1 Focus',
                style: AppTypography.h4.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              AppSpacing.vGapSm,
              TextFormField(
                controller: _month1Controller,
                maxLength: 100,
                decoration: const InputDecoration(
                  hintText: 'What will you focus on this month?',
                ),
                onChanged: (value) {
                  ref.read(onboardingProvider.notifier).setMonthFocus(1, value);
                },
              ),
            ],
          ),
          AppSpacing.vGapBase,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Month 2 Focus (optional)',
                style: AppTypography.h4.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              AppSpacing.vGapSm,
              TextFormField(
                controller: _month2Controller,
                maxLength: 100,
                decoration: const InputDecoration(
                  hintText: 'What comes next?',
                ),
                onChanged: (value) {
                  ref.read(onboardingProvider.notifier).setMonthFocus(2, value);
                },
              ),
            ],
          ),
          const Spacer(),
          LoadingButton(
            onPressed: _month1Controller.text.isNotEmpty ? _nextPage : null,
            text: 'Continue',
          ),
          AppSpacing.vGapLg,
        ],
      ),
    );
  }

  Widget _buildDailyCommitmentPage(OnboardingData data) {
    return OnboardingPage(
      title: 'How much time can you realistically give each day?',
      description: 'Be honest. Consistency beats intensity.',
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  AppSpacing.vGapLg,
                  ...AppConstants.dailyTimeOptions.map((minutes) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.base),
                      child: OptionCard(
                        title: '$minutes minutes',
                        subtitle: _getTimeDescription(minutes),
                        icon: Icons.access_time_rounded,
                        isSelected: data.dailyCommitmentMinutes == minutes,
                        onTap: () {
                          ref.read(onboardingProvider.notifier).setDailyCommitment(minutes);
                        },
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          LoadingButton(
            onPressed: data.dailyCommitmentMinutes != null 
                ? _completeOnboarding 
                : null,
            text: 'Start Day 1',
          ),
          AppSpacing.vGapLg,
        ],
      ),
    );
  }

  String _getTimeDescription(int minutes) {
    switch (minutes) {
      case 15:
        return 'Quick daily check-in';
      case 30:
        return 'Focused work session';
      case 60:
        return 'Deep work time';
      case 90:
        return 'Serious commitment';
      default:
        return '';
    }
  }
}
