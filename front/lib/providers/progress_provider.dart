import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trajectory/providers/auth_provider.dart';
import 'package:trajectory/services/progress_service.dart';

/// Progress Service Provider
final progressServiceProvider = Provider<ProgressService>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return ProgressService(apiClient: apiClient);
});

/// Streak State
class StreakState {
  final int currentStreak;
  final int longestStreak;
  final DateTime? lastActiveDate;
  final bool isStreakActive;
  final bool isLoading;
  final String? error;

  const StreakState({
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.lastActiveDate,
    this.isStreakActive = false,
    this.isLoading = false,
    this.error,
  });

  StreakState copyWith({
    int? currentStreak,
    int? longestStreak,
    DateTime? lastActiveDate,
    bool? isStreakActive,
    bool? isLoading,
    String? error,
  }) {
    return StreakState(
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
      isStreakActive: isStreakActive ?? this.isStreakActive,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Streak Notifier
class StreakNotifier extends StateNotifier<StreakState> {
  final ProgressService _progressService;

  StreakNotifier(this._progressService) : super(const StreakState());

  Future<void> loadStreak() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final streakInfo = await _progressService.getStreak();
      state = StreakState(
        currentStreak: streakInfo.currentStreak,
        longestStreak: streakInfo.longestStreak,
        lastActiveDate: streakInfo.lastActiveDate,
        isStreakActive: streakInfo.isStreakActive,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> checkIn({
    required String response,
    String? notes,
    int? energyLevel,
  }) async {
    state = state.copyWith(isLoading: true);
    try {
      await _progressService.createCheckIn(
        response: response,
        notes: notes,
        energyLevel: energyLevel,
      );
      await loadStreak(); // Reload to update streak info
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

/// Streak Provider
final streakProvider = StateNotifierProvider<StreakNotifier, StreakState>((ref) {
  final progressService = ref.watch(progressServiceProvider);
  return StreakNotifier(progressService);
});

/// Check-in History State
class CheckInHistoryState {
  final List<CheckIn> checkIns;
  final bool isLoading;
  final String? error;

  const CheckInHistoryState({
    this.checkIns = const [],
    this.isLoading = false,
    this.error,
  });
}

/// Check-in History Provider
final checkInHistoryProvider = FutureProvider<List<CheckIn>>((ref) async {
  final progressService = ref.watch(progressServiceProvider);
  return progressService.getCheckIns();
});
