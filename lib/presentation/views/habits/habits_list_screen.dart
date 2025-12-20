import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:pixie_habit/core/constants/app_assets.dart';
import 'package:pixie_habit/presentation/viewmodels/theme_viewmodel.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/config/app_router.dart';
import '../../viewmodels/habit_viewmodel.dart';
import '../../widgets/habit_card.dart';

/// Habits List Screen - Show all habits
class HabitsListScreen extends ConsumerStatefulWidget {
  const HabitsListScreen({super.key});

  @override
  ConsumerState<HabitsListScreen> createState() => _HabitsListScreenState();
}

class _HabitsListScreenState extends ConsumerState<HabitsListScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
    Future.microtask(() => ref.read(habitListProvider.notifier).loadHabits());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final habitState = ref.watch(habitListProvider);
    final themeState = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Habits'),
        actions: [
          GestureDetector(
            onTap: () {
              _controller.reset();
              _controller.forward();
              ref.read(habitListProvider.notifier).loadHabits();
            },
            child: Lottie.asset(
              lottieLoadingCat,
              width: 80,
              height: 80,
              repeat: false,
              fit: BoxFit.contain,
              controller: _controller,
              onLoaded: (composition) {
                _controller.duration = composition.duration;
              },
            ),
          ),
        ],
      ),
      body: habitState.isLoading
          ? Center(
              child: Lottie.asset(
                lottieLoadingCat,
                width: double.infinity,
                height: 250,
              ),
            )
          : habitState.habits.isEmpty
              ? _buildEmptyState(context,
                  lottieAssets: themeState.isDarkMode
                      ? lottieWhiteCatPheeping
                      : lottieBlackCatPheeping)
              : RefreshIndicator(
                  onRefresh: () async {
                    await ref.read(habitListProvider.notifier).loadHabits();
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: habitState.habits.length,
                    itemBuilder: (context, index) {
                      final habit = habitState.habits[index];
                      return _buildHabitCard(habit);
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRouter.habitAdd),
        icon: Lottie.asset(
          lottiePlus,
          width: 32,
          height: 32,
          fit: BoxFit.contain,
        ),
        label: const Text('Add Habit'),
      ),
    );
  }

  Widget _buildHabitCard(habit) {
    return Consumer(
      builder: (context, ref, _) {
        final streakAsync = ref.watch(habitStreakProvider(habit.id!));
        final completedAsync =
            ref.watch(habitCompletedTodayProvider(habit.id!));

        return streakAsync.when(
          data: (streak) => completedAsync.when(
            data: (isCompleted) => HabitCard(
              habit: habit,
              isCompleted: isCompleted,
              streak: streak,
              onTap: () {
                // Show habit details
                _showHabitDetails(habit, streak, isCompleted);
              },
              onToggleComplete: () async {
                await ref
                    .read(habitListProvider.notifier)
                    .toggleHabitCompletion(habit.id!);
                // Refresh streaks
                ref.invalidate(habitStreakProvider(habit.id!));
                ref.invalidate(habitCompletedTodayProvider(habit.id!));
              },
              onEdit: () => context.push('/habits/${habit.id}/edit'),
              onDelete: () => _showDeleteConfirmation(habit),
            ),
            loading: () => _buildLoadingCard(),
            error: (_, __) => _buildLoadingCard(),
          ),
          loading: () => _buildLoadingCard(),
          error: (_, __) => _buildLoadingCard(),
        );
      },
    );
  }

  Widget _buildLoadingCard() {
    return Container(
      height: 100,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, {String? lottieAssets}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Lottie.asset(lottieAssets ?? lottieBlackCatPheeping,
                width: double.infinity, height: 200),
            Text(
              'No Habits Yet!',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Text(
              'Start building positive habits today.\nYour journey begins with a single step!',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  void _showHabitDetails(habit, int streak, bool isCompleted) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _HabitDetailsSheet(
        habit: habit,
        streak: streak,
        isCompleted: isCompleted,
      ),
    );
  }

  void _showDeleteConfirmation(habit) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Habit'),
        content: Text('Are you sure you want to delete "${habit.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await ref
                  .read(habitListProvider.notifier)
                  .deleteHabit(habit.id!);
              if (success && mounted) {
                context.push(AppRouter.habitDeleted);
              }
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}

/// Habit Details Bottom Sheet
class _HabitDetailsSheet extends ConsumerWidget {
  final habit;
  final int streak;
  final bool isCompleted;

  const _HabitDetailsSheet({
    required this.habit,
    required this.streak,
    required this.isCompleted,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitColor = Color(int.parse(habit.color.replaceFirst('#', '0xFF')));
    final logsAsync = ref.watch(habitLogsProvider(habit.id!));

    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.divider,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: habitColor.withAlpha(50),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child:
                        Text(habit.icon, style: const TextStyle(fontSize: 32)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        habit.name,
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                      if (habit.description != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          habit.description!,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Stats
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                _StatChip(
                  icon: '🔥',
                  label: 'Streak',
                  value: '$streak days',
                  color: AppColors.accent1,
                ),
                const SizedBox(width: 8),
                _StatChip(
                  icon: '🎯',
                  label: 'Target',
                  value: '${habit.targetDays} days',
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                _StatChip(
                  icon: '📅',
                  label: habit.frequency.displayName,
                  value: '',
                  color: AppColors.secondary,
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
          const Divider(height: 1),

          // History
          Expanded(
            child: logsAsync.when(
              data: (logs) => logs.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('📝', style: TextStyle(fontSize: 48)),
                          const SizedBox(height: 16),
                          Text(
                            'No history yet',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: logs.length,
                      itemBuilder: (context, index) {
                        final log = logs[index];
                        return _HistoryItem(log: log, color: habitColor);
                      },
                    ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) =>
                  const Center(child: Text('Error loading history')),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String icon;
  final String label;
  final String value;
  final Color color;

  const _StatChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withAlpha(25),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(icon, style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
            if (value.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                value,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _HistoryItem extends StatelessWidget {
  final log;
  final Color color;

  const _HistoryItem({required this.log, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            _formatDate(log.completedDate),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          if (log.notes != null) ...[
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                log.notes!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final dateOnly = DateTime(date.year, date.month, date.day);

    if (dateOnly == today) return 'Today';
    if (dateOnly == yesterday) return 'Yesterday';
    return '${date.day}/${date.month}/${date.year}';
  }
}
