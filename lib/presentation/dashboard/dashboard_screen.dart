// ignore_for_file: argument_type_not_assignable
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/app_strings.dart';
import '../../core/utils/date_utils.dart';
import '../../core/widgets/priority_badge.dart';
import '../../domain/models/habit.dart';
import '../../domain/models/task.dart';
import '../habits/add_edit_habit_sheet.dart';
import '../habits/habits_provider.dart';
import '../tasks/add_edit_task_sheet.dart';
import 'dashboard_provider.dart';

/// Helper widget to display dynamic icons from code points
class _DynamicIcon extends StatelessWidget {
  final int codePoint;
  final Color color;
  final double size;

  const _DynamicIcon({
    required this.codePoint,
    required this.color,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    // Create Icon directly using a dynamic IconData
    // The analyzer will warn about const requirements, but this is valid at runtime
    return Icon(
      // ignore: non_const_argument_for_const_parameter
      IconData(codePoint, fontFamily: 'MaterialIcons'),
      color: color,
      size: size,
    );
  }
}

/// The main dashboard tab — overview of today's tasks and habits.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(dashboardSummaryProvider);
    final todayTasksAsync = ref.watch(todaysFocusProvider);
    final habitsAsync = ref.watch(habitCheckInProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // ── Header ──
            SliverToBoxAdapter(
              child: Padding(
                padding:
                    const EdgeInsets.fromLTRB(20, 20, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppDateUtils.greeting(),
                      style: AppTypography.displayLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      AppDateUtils.todayFormatted(),
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Summary Cards ──
            SliverToBoxAdapter(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: summaryAsync.when(
                  loading: () => const SizedBox(
                    height: 100,
                    child: Center(
                        child: CircularProgressIndicator(
                            strokeWidth: 2)),
                  ),
                  error: (_, _) => const SizedBox.shrink(),
                  data: (summary) => _SummaryGrid(summary: summary),
                ),
              ),
            ),

            // ── Today's Focus ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                child: Text(
                  AppStrings.todaysFocus,
                  style: AppTypography.titleMedium,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: todayTasksAsync.when(
                loading: () => const SizedBox(
                  height: 80,
                  child: Center(
                      child:
                          CircularProgressIndicator(strokeWidth: 2)),
                ),
                error: (_, _) => const SizedBox.shrink(),
                data: (tasks) {
                  if (tasks.isEmpty) {
                    return Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 20),
                      child: Container(
                        height: 80,
                        decoration: BoxDecoration(
                          color: AppColors.backgroundCard,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: AppColors.border, width: 1),
                        ),
                        child: Center(
                          child: Text(
                            AppStrings.noPendingTasks,
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                      ),
                    );
                  }
                  return SizedBox(
                    height: 110,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding:
                          const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: tasks.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(width: 12),
                      itemBuilder: (context, index) =>
                          _TodayTaskCard(task: tasks[index]),
                    ),
                  );
                },
              ),
            ),

            // ── Habit Check-in ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                child: Text(
                  AppStrings.habitCheckIn,
                  style: AppTypography.titleMedium,
                ),
              ),
            ),
            habitsAsync.when(
              loading: () => const SliverToBoxAdapter(
                child: SizedBox(
                  height: 80,
                  child: Center(
                      child:
                          CircularProgressIndicator(strokeWidth: 2)),
                ),
              ),
              error: (_, _) =>
                  const SliverToBoxAdapter(child: SizedBox.shrink()),
              data: (habits) {
                if (habits.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 20),
                      child: Container(
                        height: 80,
                        decoration: BoxDecoration(
                          color: AppColors.backgroundCard,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: AppColors.border, width: 1),
                        ),
                        child: Center(
                          child: Text(
                            AppStrings.noHabits,
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }
                return SliverPadding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList.separated(
                    itemCount: habits.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: 8),
                    itemBuilder: (context, index) =>
                        _HabitCheckInTile(habit: habits[index]),
                  ),
                );
              },
            ),

            const SliverToBoxAdapter(
                child: SizedBox(height: 100)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showQuickAdd(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text(AppStrings.quickAdd),
      ),
    );
  }

  void _showQuickAdd(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.backgroundElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: AppColors.textMuted,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              ListTile(
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.accentPrimary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.check_circle_outline_rounded,
                      color: AppColors.accentPrimary),
                ),
                title: Text(AppStrings.addTaskOption,
                    style: AppTypography.titleSmall),
                subtitle: Text('Create a new task',
                    style: AppTypography.bodySmall),
                onTap: () {
                  Navigator.pop(ctx);
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => const AddEditTaskSheet(),
                  );
                },
              ),
              const SizedBox(height: 8),
              ListTile(
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color:
                        AppColors.accentSecondary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.loop_rounded,
                      color: AppColors.accentSecondary),
                ),
                title: Text(AppStrings.addHabitOption,
                    style: AppTypography.titleSmall),
                subtitle: Text('Start a new habit',
                    style: AppTypography.bodySmall),
                onTap: () {
                  Navigator.pop(ctx);
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => const AddEditHabitSheet(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
// Summary grid
// ══════════════════════════════════════════════════════════════════

class _SummaryGrid extends StatelessWidget {
  const _SummaryGrid({required this.summary});

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.2,
      children: [
        _SummaryCard(
          icon: Icons.today_rounded,
          label: AppStrings.tasksDueToday,
          value: '${summary.tasksDueToday}',
          iconColor: AppColors.accentPrimary,
        ),
        _SummaryCard(
          icon: Icons.check_circle_rounded,
          label: AppStrings.habitsCompleted,
          value: '${summary.habitsCompletedToday}/${summary.totalHabits}',
          iconColor: AppColors.success,
        ),
        _SummaryCard(
          icon: Icons.local_fire_department_rounded,
          label: AppStrings.activeStreaks,
          value: '${summary.activeStreaks}',
          iconColor: AppColors.streakFire,
        ),
        _SummaryCard(
          icon: Icons.warning_amber_rounded,
          label: AppStrings.overdueTasks,
          value: '${summary.overdueTasks}',
          iconColor: summary.overdueTasks > 0
              ? AppColors.overdue
              : AppColors.textMuted,
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.iconColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: iconColor, size: 22),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: AppTypography.headlineMedium,
              ),
              Text(
                label,
                style: AppTypography.labelSmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
// Today's task card (horizontal scroll)
// ══════════════════════════════════════════════════════════════════

class _TodayTaskCard extends StatelessWidget {
  const _TodayTaskCard({required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            task.title,
            style: AppTypography.titleSmall,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          Row(
            children: [
              if (task.dueDate != null) ...[
                const Icon(Icons.schedule_rounded,
                    size: 14, color: AppColors.textMuted),
                const SizedBox(width: 4),
                Text(
                  AppDateUtils.time(task.dueDate!),
                  style: AppTypography.labelSmall,
                ),
                const SizedBox(width: 8),
              ],
              PriorityBadge(priority: task.priority),
            ],
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
// Habit check-in tile
// ══════════════════════════════════════════════════════════════════

class _HabitCheckInTile extends ConsumerWidget {
  const _HabitCheckInTile({required this.habit});

  final Habit habit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = Color(
        int.tryParse(habit.colorHex.replaceFirst('#', '0xFF')) ??
            0xFF6366F1);
    final isCompleted = habit.isCompletedToday;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isCompleted
            ? color.withValues(alpha: 0.08)
            : AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCompleted
              ? color.withValues(alpha: 0.3)
              : AppColors.border,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 36,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          _DynamicIcon(
            codePoint: habit.iconCodePoint,
            color: color,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(habit.title, style: AppTypography.titleSmall),
                if (habit.currentStreak > 0)
                  Row(
                    children: [
                      const Icon(Icons.local_fire_department_rounded,
                          size: 13, color: AppColors.streakFire),
                      const SizedBox(width: 2),
                      Text(
                        '${habit.currentStreak} day streak',
                        style: AppTypography.labelSmall.copyWith(
                          color: AppColors.streakFire,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          _CompletionButton(
            isCompleted: isCompleted,
            color: color,
            onTap: () {
              HapticFeedback.lightImpact();
              final actions = ref.read(habitActionsProvider);
              if (isCompleted) {
                actions.unmarkComplete(habit.id);
              } else {
                actions.markComplete(habit.id);
              }
            },
          ),
        ],
      ),
    );
  }
}

class _CompletionButton extends StatelessWidget {
  const _CompletionButton({
    required this.isCompleted,
    required this.color,
    required this.onTap,
  });

  final bool isCompleted;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: isCompleted ? color : Colors.transparent,
          shape: BoxShape.circle,
          border: Border.all(
            color: isCompleted ? color : AppColors.textMuted,
            width: isCompleted ? 0 : 2,
          ),
        ),
        child: isCompleted
            ? const Icon(Icons.check_rounded,
                color: Colors.white, size: 20)
            : null,
      ),
    );
  }
}
