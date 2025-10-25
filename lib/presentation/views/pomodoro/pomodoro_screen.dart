import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../viewmodels/pomodoro_viewmodel.dart';
import '../../widgets/pixel_button.dart';

/// Pomodoro Screen - Timer pomodoro with pixel art animation
class PomodoroScreen extends ConsumerStatefulWidget {
  final int? habitId;

  const PomodoroScreen({super.key, this.habitId});

  @override
  ConsumerState<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends ConsumerState<PomodoroScreen>
    with TickerProviderStateMixin {
  final _taskNameController = TextEditingController();
  bool _showStartDialog = true;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    final timerState = ref.read(pomodoroTimerProvider);
    if (timerState.session != null) {
      _showStartDialog = false;
    }
  }

  @override
  void dispose() {
    _taskNameController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final timerState = ref.watch(pomodoroTimerProvider);

    if (_showStartDialog && timerState.session == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showStartSessionDialog();
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pomodoro Timer'),
        actions: [
          if (timerState.session != null)
            IconButton(
              icon: const Icon(Icons.info_outline),
              onPressed: _showSessionInfo,
            ),
        ],
      ),
      body: timerState.session == null
          ? _buildNoSessionView()
          : _buildTimerView(timerState),
    );
  }

  Widget _buildNoSessionView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🍅', style: TextStyle(fontSize: 80)),
          const SizedBox(height: 24),
          Text(
            'Ready to Focus?',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),
          Text(
            'Start a Pomodoro session\nto boost your productivity',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
          const SizedBox(height: 32),
          PixelButton(
            text: 'Start Session',
            onPressed: _showStartSessionDialog,
            icon: Icon(Icons.play_arrow),
            backgroundColor: AppColors.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildTimerView(PomodoroTimerState timerState) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Session Info
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Text(
                  timerState.session!.taskName,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  timerState.isBreak ? '☕ Break Time' : '🎯 Focus Time',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 40),

          // Timer Circle
          AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: timerState.isRunning ? _pulseAnimation.value : 1.0,
                child: child,
              );
            },
            child: _buildTimerCircle(timerState),
          ),

          const SizedBox(height: 40),

          // Cycles Progress
          _buildCyclesProgress(timerState),

          const SizedBox(height: 32),

          // Control Buttons
          _buildControlButtons(timerState),

          const SizedBox(height: 24),

          // Cancel Button
          TextButton(
            onPressed: _showCancelConfirmation,
            child: const Text(
              'Cancel Session',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimerCircle(PomodoroTimerState timerState) {
    return Container(
      width: 280,
      height: 280,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: (timerState.isBreak ? AppColors.accent2 : AppColors.primary)
                .withAlpha(75),
            blurRadius: 30,
            spreadRadius: 5,
          ),
        ],
      ),
      child: CustomPaint(
        painter: _TimerPainter(
          progress: timerState.progress,
          backgroundColor: AppColors.surfaceVariant,
          progressColor:
              timerState.isBreak ? AppColors.accent2 : AppColors.primary,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                timerState.formattedTime,
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: timerState.isBreak
                          ? AppColors.accent2
                          : AppColors.primary,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                '${(timerState.progress * 100).toInt()}%',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCyclesProgress(PomodoroTimerState timerState) {
    return Column(
      children: [
        Text(
          'Cycle ${timerState.session!.completedCycles}/${timerState.session!.targetCycles}',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            timerState.session!.targetCycles,
            (index) {
              final isCompleted = index < timerState.session!.completedCycles;
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: isCompleted ? AppColors.primary : AppColors.border,
                  shape: BoxShape.circle,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildControlButtons(PomodoroTimerState timerState) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (timerState.isRunning)
          PixelButton(
            text: 'Pause',
            onPressed: () => ref.read(pomodoroTimerProvider.notifier).pause(),
            icon: Icon(Icons.pause),
            backgroundColor: AppColors.warning,
          )
        else
          PixelButton(
            text: 'Resume',
            onPressed: () => ref.read(pomodoroTimerProvider.notifier).resume(),
            icon: Icon(Icons.play_arrow),
            backgroundColor: AppColors.success,
          ),
      ],
    );
  }

  void _showStartSessionDialog() {
    if (!_showStartDialog) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Start Pomodoro Session'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _taskNameController,
              decoration: const InputDecoration(
                labelText: 'Task Name',
                hintText: 'What are you working on?',
                prefixIcon: Icon(Icons.task),
              ),
              autofocus: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.pop();
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (_taskNameController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please enter a task name')),
                );
                return;
              }
              setState(() => _showStartDialog = false);
              Navigator.pop(context);
              ref.read(pomodoroTimerProvider.notifier).startNewSession(
                    taskName: _taskNameController.text.trim(),
                    habitId: widget.habitId,
                  );
            },
            child: const Text('Start'),
          ),
        ],
      ),
    );
  }

  void _showSessionInfo() {
    final timerState = ref.read(pomodoroTimerProvider);
    if (timerState.session == null) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Session Info'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _InfoRow('Task', timerState.session!.taskName),
            _InfoRow(
                'Duration', '${timerState.session!.durationMinutes} minutes'),
            _InfoRow(
                'Break', '${timerState.session!.breakDurationMinutes} minutes'),
            _InfoRow('Cycles',
                '${timerState.session!.completedCycles}/${timerState.session!.targetCycles}'),
            _InfoRow('Status', timerState.session!.status.displayName),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showCancelConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Session?'),
        content: const Text(
            'Are you sure you want to cancel this session? Your progress will not be saved.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () async {
              await ref.read(pomodoroTimerProvider.notifier).cancelSession();
              if (mounted) {
                Navigator.pop(context);
                context.pop();
              }
            },
            child: const Text(
              'Yes, Cancel',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }
}

/// Custom Painter for timer circle
class _TimerPainter extends CustomPainter {
  final double progress;
  final Color backgroundColor;
  final Color progressColor;

  _TimerPainter({
    required this.progress,
    required this.backgroundColor,
    required this.progressColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;

    // Background circle
    final backgroundPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 20;
    canvas.drawCircle(center, radius, backgroundPaint);

    // Progress arc
    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 20
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _TimerPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
