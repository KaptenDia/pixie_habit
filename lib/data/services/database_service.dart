import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

/// DatabaseService  connection and operation for SQLite database
/// Uses Singleton pattern to ensure only one database instance exists
class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static Database? _database;

  factory DatabaseService() => _instance;

  DatabaseService._internal();

  /// Get database instance, create if not exists
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// Initialize database and create necessary tables
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'pixie_habit.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDatabase,
      onUpgrade: _upgradeDatabase,
    );
  }

  /// Create database structure when first initialized
  Future<void> _createDatabase(Database db, int version) async {
    // Tabel Habits
    await db.execute('''
      CREATE TABLE habits (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT,
        icon TEXT NOT NULL,
        color TEXT NOT NULL,
        frequency TEXT NOT NULL,
        target_days INTEGER NOT NULL DEFAULT 21,
        reminder_time TEXT,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Tabel Habit Logs for tracking daily completion
    await db.execute('''
      CREATE TABLE habit_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        habit_id INTEGER NOT NULL,
        completed_date TEXT NOT NULL,
        notes TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (habit_id) REFERENCES habits (id) ON DELETE CASCADE,
        UNIQUE(habit_id, completed_date)
      )
    ''');

    // Tabel Pomodoro Sessions
    await db.execute('''
      CREATE TABLE pomodoro_sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        habit_id INTEGER,
        task_name TEXT NOT NULL,
        duration_minutes INTEGER NOT NULL,
        break_duration_minutes INTEGER NOT NULL DEFAULT 5,
        completed_cycles INTEGER NOT NULL DEFAULT 0,
        target_cycles INTEGER NOT NULL DEFAULT 4,
        status TEXT NOT NULL,
        started_at TEXT NOT NULL,
        completed_at TEXT,
        notes TEXT,
        FOREIGN KEY (habit_id) REFERENCES habits (id) ON DELETE SET NULL
      )
    ''');

    // Tabel Statistics for analytics
    await db.execute('''
      CREATE TABLE statistics (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        habit_id INTEGER,
        date TEXT NOT NULL,
        total_completed INTEGER NOT NULL DEFAULT 0,
        streak INTEGER NOT NULL DEFAULT 0,
        total_pomodoro_minutes INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        FOREIGN KEY (habit_id) REFERENCES habits (id) ON DELETE CASCADE
      )
    ''');

    // Index for better query performance
    await db.execute(
        'CREATE INDEX idx_habit_logs_date ON habit_logs (completed_date)');
    await db.execute(
        'CREATE INDEX idx_habit_logs_habit_id ON habit_logs (habit_id)');
    await db.execute(
        'CREATE INDEX idx_pomodoro_habit_id ON pomodoro_sessions (habit_id)');
    await db.execute('CREATE INDEX idx_statistics_date ON statistics (date)');
  }

  /// Upgrade database when version changes
  Future<void> _upgradeDatabase(
      Database db, int oldVersion, int newVersion) async {
    // Implement migration logic here for future versions
    if (oldVersion < newVersion) {
      // Add migration logic
    }
  }

  /// Close database connection
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }

  /// Delete database (for testing or reset)
  Future<void> deleteDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'pixie_habit.db');
    await databaseFactory.deleteDatabase(path);
    _database = null;
  }
}
