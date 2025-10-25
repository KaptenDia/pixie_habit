import '../models/pomodoro_session.dart';
import '../services/database_service.dart';

/// Repository for CRUD operations on Pomodoro Session
class PomodoroRepository {
  final DatabaseService _databaseService;

  PomodoroRepository(this._databaseService);

  /// Create - Add a new pomodoro session
  Future<int> createSession(PomodoroSession session) async {
    final db = await _databaseService.database;
    return await db.insert('pomodoro_sessions', session.toMap());
  }

  /// Read - Get all sessions
  Future<List<PomodoroSession>> getAllSessions() async {
    final db = await _databaseService.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'pomodoro_sessions',
      orderBy: 'started_at DESC',
    );

    return List.generate(maps.length, (i) => PomodoroSession.fromMap(maps[i]));
  }

  /// Read - Get session by ID
  Future<PomodoroSession?> getSessionById(int id) async {
    final db = await _databaseService.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'pomodoro_sessions',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;
    return PomodoroSession.fromMap(maps.first);
  }

  /// Read - Get sessions by habit ID
  Future<List<PomodoroSession>> getSessionsByHabitId(int habitId) async {
    final db = await _databaseService.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'pomodoro_sessions',
      where: 'habit_id = ?',
      whereArgs: [habitId],
      orderBy: 'started_at DESC',
    );

    return List.generate(maps.length, (i) => PomodoroSession.fromMap(maps[i]));
  }

  /// Read - Get active session (in progress or paused)
  Future<PomodoroSession?> getActiveSession() async {
    final db = await _databaseService.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'pomodoro_sessions',
      where: 'status IN (?, ?)',
      whereArgs: ['in_progress', 'paused'],
      orderBy: 'started_at DESC',
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return PomodoroSession.fromMap(maps.first);
  }

  /// Update - Update session
  Future<int> updateSession(PomodoroSession session) async {
    final db = await _databaseService.database;
    return await db.update(
      'pomodoro_sessions',
      session.toMap(),
      where: 'id = ?',
      whereArgs: [session.id],
    );
  }

  /// Delete - Delete session
  Future<int> deleteSession(int id) async {
    final db = await _databaseService.database;
    return await db.delete(
      'pomodoro_sessions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Get total pomodoro minutes for a specific day
  Future<int> getTotalPomodoroMinutesForDate(DateTime date) async {
    final db = await _databaseService.database;
    final startDate = DateTime(date.year, date.month, date.day);
    final endDate = startDate.add(const Duration(days: 1));

    final List<Map<String, dynamic>> maps = await db.query(
      'pomodoro_sessions',
      where: 'started_at >= ? AND started_at < ? AND status = ?',
      whereArgs: [
        startDate.toIso8601String(),
        endDate.toIso8601String(),
        'completed',
      ],
    );

    int totalMinutes = 0;
    for (var map in maps) {
      final session = PomodoroSession.fromMap(map);
      totalMinutes += session.totalDuration;
    }

    return totalMinutes;
  }

  /// Get total completed sessions for a specific habit
  Future<int> getTotalCompletedSessionsForHabit(int habitId) async {
    final db = await _databaseService.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'pomodoro_sessions',
      where: 'habit_id = ? AND status = ?',
      whereArgs: [habitId, 'completed'],
    );

    return maps.length;
  }

  /// Get sessions in date range
  Future<List<PomodoroSession>> getSessionsInDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final db = await _databaseService.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'pomodoro_sessions',
      where: 'started_at >= ? AND started_at <= ?',
      whereArgs: [
        startDate.toIso8601String(),
        endDate.toIso8601String(),
      ],
      orderBy: 'started_at DESC',
    );

    return List.generate(maps.length, (i) => PomodoroSession.fromMap(maps[i]));
  }

  /// Get pomodoro statistics for today
  Future<Map<String, dynamic>> getTodayStatistics() async {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final db = await _databaseService.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'pomodoro_sessions',
      where: 'started_at >= ? AND started_at < ?',
      whereArgs: [
        startOfDay.toIso8601String(),
        endOfDay.toIso8601String(),
      ],
    );

    int totalSessions = maps.length;
    int completedSessions = 0;
    int totalMinutes = 0;
    int totalCycles = 0;

    for (var map in maps) {
      final session = PomodoroSession.fromMap(map);
      if (session.status == PomodoroStatus.completed) {
        completedSessions++;
        totalMinutes += session.totalDuration;
        totalCycles += session.completedCycles;
      }
    }

    return {
      'total_sessions': totalSessions,
      'completed_sessions': completedSessions,
      'total_minutes': totalMinutes,
      'total_cycles': totalCycles,
    };
  }
}
