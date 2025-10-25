import '../models/habit.dart';
import '../models/habit_log.dart';
import '../services/database_service.dart';

/// Repository for CRUD operations on Habit
/// Abstracts database logic from business logic
class HabitRepository {
  final DatabaseService _databaseService;

  HabitRepository(this._databaseService);

  /// Create - Add a new habit
  Future<int> createHabit(Habit habit) async {
    final db = await _databaseService.database;
    return await db.insert('habits', habit.toMap());
  }

  /// Read - Get all habits
  Future<List<Habit>> getAllHabits() async {
    final db = await _databaseService.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'habits',
      where: 'is_active = ?',
      whereArgs: [1],
      orderBy: 'created_at DESC',
    );

    return List.generate(maps.length, (i) => Habit.fromMap(maps[i]));
  }

  /// Read - Get habit by ID
  Future<Habit?> getHabitById(int id) async {
    final db = await _databaseService.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'habits',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;
    return Habit.fromMap(maps.first);
  }

  /// Update - Update habit
  Future<int> updateHabit(Habit habit) async {
    final db = await _databaseService.database;
    return await db.update(
      'habits',
      habit.copyWith(updatedAt: DateTime.now()).toMap(),
      where: 'id = ?',
      whereArgs: [habit.id],
    );
  }

  /// Delete - Soft delete habit
  Future<int> deleteHabit(int id) async {
    final db = await _databaseService.database;
    return await db.update(
      'habits',
      {'is_active': 0, 'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Delete - Permanently delete habit
  Future<int> permanentDeleteHabit(int id) async {
    final db = await _databaseService.database;
    return await db.delete(
      'habits',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Get habit logs for a specific habit
  Future<List<HabitLog>> getHabitLogs(int habitId) async {
    final db = await _databaseService.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'habit_logs',
      where: 'habit_id = ?',
      whereArgs: [habitId],
      orderBy: 'completed_date DESC',
    );

    return List.generate(maps.length, (i) => HabitLog.fromMap(maps[i]));
  }

  /// Mark habit as completed for a specific day
  Future<int> markHabitCompleted(int habitId, DateTime date,
      {String? notes}) async {
    final db = await _databaseService.database;
    final log = HabitLog(
      habitId: habitId,
      completedDate: date,
      notes: notes,
    );

    try {
      return await db.insert('habit_logs', log.toMap());
    } catch (e) {
      // If there is already an entry for that date, update it
      return await db.update(
        'habit_logs',
        log.toMap(),
        where: 'habit_id = ? AND completed_date = ?',
        whereArgs: [habitId, _dateToString(date)],
      );
    }
  }

  /// Unmark habit as completed for a specific day
  Future<int> unmarkHabitCompleted(int habitId, DateTime date) async {
    final db = await _databaseService.database;
    return await db.delete(
      'habit_logs',
      where: 'habit_id = ? AND completed_date = ?',
      whereArgs: [habitId, _dateToString(date)],
    );
  }

  /// Check if habit is completed for a specific day
  Future<bool> isHabitCompletedForDate(int habitId, DateTime date) async {
    final db = await _databaseService.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'habit_logs',
      where: 'habit_id = ? AND completed_date = ?',
      whereArgs: [habitId, _dateToString(date)],
    );

    return maps.isNotEmpty;
  }

  /// Get streak (how many consecutive days the habit was completed)
  Future<int> getHabitStreak(int habitId) async {
    final db = await _databaseService.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'habit_logs',
      where: 'habit_id = ?',
      whereArgs: [habitId],
      orderBy: 'completed_date DESC',
    );

    if (maps.isEmpty) return 0;

    int streak = 0;
    DateTime currentDate = DateTime.now();
    final today =
        DateTime(currentDate.year, currentDate.month, currentDate.day);

    for (var map in maps) {
      final logDate = HabitLog.fromMap(map).completedDate;
      final expectedDate = today.subtract(Duration(days: streak));

      if (logDate.year == expectedDate.year &&
          logDate.month == expectedDate.month &&
          logDate.day == expectedDate.day) {
        streak++;
      } else {
        break;
      }
    }

    return streak;
  }

  /// Helper to convert date to string
  String _dateToString(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// Get completion rate for habit (in %)
  Future<double> getHabitCompletionRate(int habitId, int days) async {
    final db = await _databaseService.database;
    final endDate = DateTime.now();
    final startDate = endDate.subtract(Duration(days: days));

    final List<Map<String, dynamic>> maps = await db.query(
      'habit_logs',
      where: 'habit_id = ? AND completed_date >= ? AND completed_date <= ?',
      whereArgs: [
        habitId,
        _dateToString(startDate),
        _dateToString(endDate),
      ],
    );

    return (maps.length / days) * 100;
  }
}
