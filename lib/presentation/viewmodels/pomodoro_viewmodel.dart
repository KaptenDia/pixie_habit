import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/config/providers.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/pomodoro_session.dart';

/// State for Pomodoro Timer
class PomodoroTimerState {
  final PomodoroSession? session;
  final int remainingSeconds;
  final bool isRunning;
  final bool isBreak;
  final String? error;

  PomodoroTimerState({
    this.session,
    this.remainingSeconds = AppConstants.defaultPomodoroDuration * 60,
    this.isRunning = false,
    this.isBreak = false,
    this.error,
  });

  PomodoroTimerState copyWith({
    PomodoroSession? session,
    int? remainingSeconds,
    bool? isRunning,
    bool? isBreak,
    String? error,
  }) {
    return PomodoroTimerState(
      session: session ?? this.session,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      isRunning: isRunning ?? this.isRunning,
      isBreak: isBreak ?? this.isBreak,
      error: error,
    );
  }

  String get formattedTime {
    final minutes = remainingSeconds ~/ 60;
    final seconds = remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  double get progress {
    if (session == null) return 0.0;
    final totalSeconds = isBreak
        ? session!.breakDurationMinutes * 60
        : session!.durationMinutes * 60;
    return 1 - (remainingSeconds / totalSeconds);
  }
}

/// Notifier for managing Pomodoro Timer
class PomodoroTimerNotifier extends StateNotifier<PomodoroTimerState> {
  final Ref ref;
  Timer? _timer;

  PomodoroTimerNotifier(this.ref) : super(PomodoroTimerState()) {
    _loadActiveSession();
  }

  /// Load active session if exists
  Future<void> _loadActiveSession() async {
    try {
      final repository = ref.read(pomodoroRepositoryProvider);
      final activeSession = await repository.getActiveSession();
      if (activeSession != null) {
        state = state.copyWith(
          session: activeSession,
          isRunning: activeSession.status == PomodoroStatus.inProgress,
        );
      }
    } catch (e) {
      state = state.copyWith(error: 'Failed to load session: $e');
    }
  }

  /// Start new session
  Future<void> startNewSession({
    required String taskName,
    int? habitId,
    int? durationMinutes,
    int? breakMinutes,
    int? targetCycles,
  }) async {
    try {
      final repository = ref.read(pomodoroRepositoryProvider);
      final session = PomodoroSession(
        taskName: taskName,
        habitId: habitId,
        durationMinutes:
            durationMinutes ?? AppConstants.defaultPomodoroDuration,
        breakDurationMinutes: breakMinutes ?? AppConstants.defaultShortBreak,
        targetCycles: targetCycles ?? AppConstants.defaultCyclesBeforeLongBreak,
        status: PomodoroStatus.inProgress,
      );

      final id = await repository.createSession(session);
      if (id > 0) {
        final createdSession = await repository.getSessionById(id);
        state = state.copyWith(
          session: createdSession,
          remainingSeconds: session.durationMinutes * 60,
          isRunning: true,
          isBreak: false,
        );
        _startTimer();
      }
    } catch (e) {
      state = state.copyWith(error: 'Failed to start session: $e');
    }
  }

  /// Start timer countdown
  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.remainingSeconds > 0) {
        state = state.copyWith(remainingSeconds: state.remainingSeconds - 1);
      } else {
        _onTimerComplete();
      }
    });
  }

  /// Handle timer completion
  Future<void> _onTimerComplete() async {
    _timer?.cancel();

    if (state.session == null) return;

    if (!state.isBreak) {
      // Pomodoro ended, start break
      final updatedSession = state.session!.copyWith(
        completedCycles: state.session!.completedCycles + 1,
        status: PomodoroStatus.onBreak,
      );

      await _updateSession(updatedSession);

      state = state.copyWith(
        session: updatedSession,
        isBreak: true,
        remainingSeconds: updatedSession.breakDurationMinutes * 60,
        isRunning: true,
      );

      _startTimer();
    } else {
      // Break ended
      if (state.session!.completedCycles >= state.session!.targetCycles) {
        // All cycles completed
        await completeSession();
      } else {
        // Proceed to next cycle
        final updatedSession = state.session!.copyWith(
          status: PomodoroStatus.inProgress,
        );

        await _updateSession(updatedSession);

        state = state.copyWith(
          session: updatedSession,
          isBreak: false,
          remainingSeconds: updatedSession.durationMinutes * 60,
          isRunning: true,
        );

        _startTimer();
      }
    }
  }

  /// Pause timer
  void pause() {
    _timer?.cancel();
    state = state.copyWith(isRunning: false);
    if (state.session != null) {
      final updatedSession = state.session!.copyWith(
        status: PomodoroStatus.paused,
      );
      _updateSession(updatedSession);
    }
  }

  /// Resume timer
  void resume() {
    state = state.copyWith(isRunning: true);
    if (state.session != null) {
      final updatedSession = state.session!.copyWith(
        status:
            state.isBreak ? PomodoroStatus.onBreak : PomodoroStatus.inProgress,
      );
      _updateSession(updatedSession);
    }
    _startTimer();
  }

  /// Complete session
  Future<void> completeSession() async {
    _timer?.cancel();
    if (state.session != null) {
      final repository = ref.read(pomodoroRepositoryProvider);
      final completedSession = state.session!.copyWith(
        status: PomodoroStatus.completed,
        completedAt: DateTime.now(),
      );
      await repository.updateSession(completedSession);
    }
    state = PomodoroTimerState(); // Reset to initial state
  }

  /// Cancel session
  Future<void> cancelSession() async {
    _timer?.cancel();
    if (state.session != null) {
      final repository = ref.read(pomodoroRepositoryProvider);
      final cancelledSession = state.session!.copyWith(
        status: PomodoroStatus.cancelled,
      );
      await repository.updateSession(cancelledSession);
    }
    state = PomodoroTimerState(); // Reset to initial state
  }

  /// Update session in database
  Future<void> _updateSession(PomodoroSession session) async {
    try {
      final repository = ref.read(pomodoroRepositoryProvider);
      await repository.updateSession(session);
    } catch (e) {
      state = state.copyWith(error: 'Failed to update session: $e');
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

/// Provider for Pomodoro Timer
final pomodoroTimerProvider =
    StateNotifierProvider<PomodoroTimerNotifier, PomodoroTimerState>((ref) {
  return PomodoroTimerNotifier(ref);
});

/// Provider for getting today's statistics
final todayPomodoroStatsProvider =
    FutureProvider<Map<String, dynamic>>((ref) async {
  final repository = ref.read(pomodoroRepositoryProvider);
  return await repository.getTodayStatistics();
});

/// Provider for getting all sessions
final allPomodoroSessionsProvider =
    FutureProvider<List<PomodoroSession>>((ref) async {
  final repository = ref.read(pomodoroRepositoryProvider);
  return await repository.getAllSessions();
});
