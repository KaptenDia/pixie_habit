import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/config/providers.dart';
import '../../data/models/habit.dart';
import '../../data/models/habit_log.dart';

/// State for Habit List
class HabitListState {
  final List<Habit> habits;
  final bool isLoading;
  final String? error;

  HabitListState({
    required this.habits,
    this.isLoading = false,
    this.error,
  });

  HabitListState copyWith({
    List<Habit>? habits,
    bool? isLoading,
    String? error,
  }) {
    return HabitListState(
      habits: habits ?? this.habits,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Notifier for managing Habit List
class HabitListNotifier extends StateNotifier<HabitListState> {
  final Ref ref;

  HabitListNotifier(this.ref) : super(HabitListState(habits: [])) {
    loadHabits();
  }

  /// Load all habits
  Future<void> loadHabits() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final repository = ref.read(habitRepositoryProvider);
      final habits = await repository.getAllHabits();
      state = state.copyWith(habits: habits, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load habits: $e',
      );
    }
  }

  /// Add new habit
  Future<bool> addHabit(Habit habit) async {
    try {
      final repository = ref.read(habitRepositoryProvider);
      final id = await repository.createHabit(habit);
      if (id > 0) {
        await loadHabits();
        return true;
      }
      return false;
    } catch (e) {
      state = state.copyWith(error: 'Failed to add habit: $e');
      return false;
    }
  }

  /// Update habit
  Future<bool> updateHabit(Habit habit) async {
    try {
      final repository = ref.read(habitRepositoryProvider);
      final result = await repository.updateHabit(habit);
      if (result > 0) {
        await loadHabits();
        return true;
      }
      return false;
    } catch (e) {
      state = state.copyWith(error: 'Failed to update habit: $e');
      return false;
    }
  }

  /// Delete habit
  Future<bool> deleteHabit(int id) async {
    try {
      final repository = ref.read(habitRepositoryProvider);
      final result = await repository.deleteHabit(id);
      if (result > 0) {
        await loadHabits();
        return true;
      }
      return false;
    } catch (e) {
      state = state.copyWith(error: 'Failed to delete habit: $e');
      return false;
    }
  }

  /// Toggle habit completion for today
  Future<bool> toggleHabitCompletion(int habitId) async {
    try {
      final repository = ref.read(habitRepositoryProvider);
      final today = DateTime.now();
      final isCompleted =
          await repository.isHabitCompletedForDate(habitId, today);

      if (isCompleted) {
        await repository.unmarkHabitCompleted(habitId, today);
      } else {
        await repository.markHabitCompleted(habitId, today);
      }

      // Refresh habits to update UI
      await loadHabits();
      return true;
    } catch (e) {
      state = state.copyWith(error: 'Failed to toggle habit: $e');
      return false;
    }
  }
}

/// Provider for Habit List
final habitListProvider =
    StateNotifierProvider<HabitListNotifier, HabitListState>((ref) {
  return HabitListNotifier(ref);
});

/// Provider for getting habit by ID
final habitByIdProvider = FutureProvider.family<Habit?, int>((ref, id) async {
  final repository = ref.read(habitRepositoryProvider);
  return await repository.getHabitById(id);
});

/// Provider for getting habit logs
final habitLogsProvider =
    FutureProvider.family<List<HabitLog>, int>((ref, habitId) async {
  final repository = ref.read(habitRepositoryProvider);
  return await repository.getHabitLogs(habitId);
});

/// Provider for getting habit streak
final habitStreakProvider =
    FutureProvider.family<int, int>((ref, habitId) async {
  final repository = ref.read(habitRepositoryProvider);
  return await repository.getHabitStreak(habitId);
});

/// Provider for checking if habit is completed today
final habitCompletedTodayProvider =
    FutureProvider.family<bool, int>((ref, habitId) async {
  final repository = ref.read(habitRepositoryProvider);
  final today = DateTime.now();
  return await repository.isHabitCompletedForDate(habitId, today);
});
