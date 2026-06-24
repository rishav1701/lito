import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/task.dart';
import '../../domain/models/habit.dart';
import '../../domain/enums/task_status.dart';
import '../../core/utils/date_utils.dart';
import '../tasks/tasks_provider.dart';
import '../habits/habits_provider.dart';

// ══════════════════════════════════════════════════════════════════
// Dashboard summary state
// ══════════════════════════════════════════════════════════════════

class DashboardSummary {
  const DashboardSummary({
    required this.tasksDueToday,
    required this.habitsCompletedToday,
    required this.totalHabits,
    required this.activeStreaks,
    required this.overdueTasks,
  });

  final int tasksDueToday;
  final int habitsCompletedToday;
  final int totalHabits;
  final int activeStreaks;
  final int overdueTasks;
}

/// Computes the dashboard summary from tasks and habits.
final dashboardSummaryProvider = Provider<AsyncValue<DashboardSummary>>((ref) {
  final tasksAsync = ref.watch(allTasksProvider);
  final habitsAsync = ref.watch(allHabitsProvider);

  return tasksAsync.when(
    loading: () => const AsyncValue.loading(),
    error: (e, st) => AsyncValue.error(e, st),
    data: (tasks) {
      return habitsAsync.when(
        loading: () => const AsyncValue.loading(),
        error: (e, st) => AsyncValue.error(e, st),
        data: (habits) {
          final now = DateTime.now();
          final todayStart = DateTime(now.year, now.month, now.day);
          final todayEnd = DateTime(now.year, now.month, now.day, 23, 59, 59);

          final pendingTasks = tasks
              .where((t) => t.status == TaskStatus.pending)
              .toList();

          final dueTodayCount = pendingTasks.where((t) {
            if (t.dueDate == null) return false;
            return t.dueDate!.isAfter(todayStart.subtract(const Duration(seconds: 1))) &&
                t.dueDate!.isBefore(todayEnd.add(const Duration(seconds: 1)));
          }).length;

          final overdueCount = pendingTasks.where((t) {
            if (t.dueDate == null) return false;
            return AppDateUtils.isOverdue(t.dueDate!);
          }).length;

          final completedToday =
              habits.where((h) => h.isCompletedToday).length;

          final activeStreaks =
              habits.where((h) => h.currentStreak > 0).length;

          return AsyncValue.data(DashboardSummary(
            tasksDueToday: dueTodayCount,
            habitsCompletedToday: completedToday,
            totalHabits: habits.length,
            activeStreaks: activeStreaks,
            overdueTasks: overdueCount,
          ));
        },
      );
    },
  );
});

/// Tasks due today for the "Today's Focus" section.
final todaysFocusProvider = Provider<AsyncValue<List<Task>>>((ref) {
  return ref.watch(tasksDueTodayProvider);
});

/// Daily habits for the "Habit Check-in" section.
final habitCheckInProvider = Provider<AsyncValue<List<Habit>>>((ref) {
  return ref.watch(allHabitsProvider);
});
