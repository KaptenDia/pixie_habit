/// Model for Habit Log
/// Represents a record of habit completion per day
class HabitLog {
  final int? id;
  final int habitId;
  final DateTime completedDate;
  final String? notes;
  final DateTime createdAt;

  HabitLog({
    this.id,
    required this.habitId,
    required this.completedDate,
    this.notes,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Convert HabitLog to Map for SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'habit_id': habitId,
      'completed_date': _dateToString(completedDate),
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Create HabitLog from Map (SQLite result)
  factory HabitLog.fromMap(Map<String, dynamic> map) {
    return HabitLog(
      id: map['id'] as int?,
      habitId: map['habit_id'] as int,
      completedDate: _stringToDate(map['completed_date'] as String),
      notes: map['notes'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  /// Helper to convert date to string format YYYY-MM-DD
  static String _dateToString(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// Helper to convert string to DateTime
  static DateTime _stringToDate(String dateString) {
    final parts = dateString.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  /// Copy with method
  HabitLog copyWith({
    int? id,
    int? habitId,
    DateTime? completedDate,
    String? notes,
    DateTime? createdAt,
  }) {
    return HabitLog(
      id: id ?? this.id,
      habitId: habitId ?? this.habitId,
      completedDate: completedDate ?? this.completedDate,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
