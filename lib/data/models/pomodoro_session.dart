/// Model for Pomodoro Session
/// Represents a Pomodoro session that the user has completed
class PomodoroSession {
  final int? id;
  final int? habitId;
  final String taskName;
  final int durationMinutes;
  final int breakDurationMinutes;
  final int completedCycles;
  final int targetCycles;
  final PomodoroStatus status;
  final DateTime startedAt;
  final DateTime? completedAt;
  final String? notes;

  PomodoroSession({
    this.id,
    this.habitId,
    required this.taskName,
    this.durationMinutes = 25,
    this.breakDurationMinutes = 5,
    this.completedCycles = 0,
    this.targetCycles = 4,
    this.status = PomodoroStatus.pending,
    DateTime? startedAt,
    this.completedAt,
    this.notes,
  }) : startedAt = startedAt ?? DateTime.now();

  /// Convert PomodoroSession to Map for SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'habit_id': habitId,
      'task_name': taskName,
      'duration_minutes': durationMinutes,
      'break_duration_minutes': breakDurationMinutes,
      'completed_cycles': completedCycles,
      'target_cycles': targetCycles,
      'status': status.toString(),
      'started_at': startedAt.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
      'notes': notes,
    };
  }

  /// Create PomodoroSession from Map (SQLite result)
  factory PomodoroSession.fromMap(Map<String, dynamic> map) {
    return PomodoroSession(
      id: map['id'] as int?,
      habitId: map['habit_id'] as int?,
      taskName: map['task_name'] as String,
      durationMinutes: map['duration_minutes'] as int,
      breakDurationMinutes: map['break_duration_minutes'] as int,
      completedCycles: map['completed_cycles'] as int,
      targetCycles: map['target_cycles'] as int,
      status: PomodoroStatus.fromString(map['status'] as String),
      startedAt: DateTime.parse(map['started_at'] as String),
      completedAt: map['completed_at'] != null
          ? DateTime.parse(map['completed_at'] as String)
          : null,
      notes: map['notes'] as String?,
    );
  }

  /// Copy with method
  PomodoroSession copyWith({
    int? id,
    int? habitId,
    String? taskName,
    int? durationMinutes,
    int? breakDurationMinutes,
    int? completedCycles,
    int? targetCycles,
    PomodoroStatus? status,
    DateTime? startedAt,
    DateTime? completedAt,
    String? notes,
  }) {
    return PomodoroSession(
      id: id ?? this.id,
      habitId: habitId ?? this.habitId,
      taskName: taskName ?? this.taskName,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      breakDurationMinutes: breakDurationMinutes ?? this.breakDurationMinutes,
      completedCycles: completedCycles ?? this.completedCycles,
      targetCycles: targetCycles ?? this.targetCycles,
      status: status ?? this.status,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      notes: notes ?? this.notes,
    );
  }

  /// Calculate total duration in minutes
  int get totalDuration =>
      (durationMinutes * completedCycles) +
      (breakDurationMinutes * (completedCycles - 1));

  /// Check if session is completed
  bool get isCompleted => status == PomodoroStatus.completed;

  /// Check if session is in progress
  bool get isInProgress =>
      status == PomodoroStatus.inProgress || status == PomodoroStatus.onBreak;
}

/// Enum untuk status Pomodoro
enum PomodoroStatus {
  pending,
  inProgress,
  onBreak,
  paused,
  completed,
  cancelled;

  @override
  String toString() {
    switch (this) {
      case PomodoroStatus.pending:
        return 'pending';
      case PomodoroStatus.inProgress:
        return 'in_progress';
      case PomodoroStatus.onBreak:
        return 'on_break';
      case PomodoroStatus.paused:
        return 'paused';
      case PomodoroStatus.completed:
        return 'completed';
      case PomodoroStatus.cancelled:
        return 'cancelled';
    }
  }

  static PomodoroStatus fromString(String value) {
    switch (value) {
      case 'pending':
        return PomodoroStatus.pending;
      case 'in_progress':
        return PomodoroStatus.inProgress;
      case 'on_break':
        return PomodoroStatus.onBreak;
      case 'paused':
        return PomodoroStatus.paused;
      case 'completed':
        return PomodoroStatus.completed;
      case 'cancelled':
        return PomodoroStatus.cancelled;
      default:
        return PomodoroStatus.pending;
    }
  }

  String get displayName {
    switch (this) {
      case PomodoroStatus.pending:
        return 'Pending';
      case PomodoroStatus.inProgress:
        return 'In Progress';
      case PomodoroStatus.onBreak:
        return 'Break Time';
      case PomodoroStatus.paused:
        return 'Paused';
      case PomodoroStatus.completed:
        return 'Completed';
      case PomodoroStatus.cancelled:
        return 'Cancelled';
    }
  }
}
