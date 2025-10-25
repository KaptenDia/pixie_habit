import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/database_service.dart';
import '../../data/repositories/habit_repository.dart';
import '../../data/repositories/pomodoro_repository.dart';

/// Provider for Database Service (Singleton)
final databaseServiceProvider = Provider<DatabaseService>((ref) {
  return DatabaseService();
});

/// Provider for Habit Repository
final habitRepositoryProvider = Provider<HabitRepository>((ref) {
  final databaseService = ref.watch(databaseServiceProvider);
  return HabitRepository(databaseService);
});

/// Provider for Pomodoro Repository
final pomodoroRepositoryProvider = Provider<PomodoroRepository>((ref) {
  final databaseService = ref.watch(databaseServiceProvider);
  return PomodoroRepository(databaseService);
});
