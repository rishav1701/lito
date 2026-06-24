import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/enums/priority.dart';
import '../../domain/enums/task_status.dart';
import '../../core/utils/date_utils.dart';
import '../tasks/tasks_provider.dart';
import '../habits/habits_provider.dart';

// ══════════════════════════════════════════════════════════════════
// Task analytics
// ══════════════════════════════════════════════════════════════════

class TaskAnalyticsData {
  const TaskAnalyticsData({
    required this.last30DaysCompletion,
    required this.highCount,
    required this.mediumCount,
    required this.lowCount,
    required this.avgCompletionDays,
  });

  /// Map of day offset (0 = today, -29 = 30 days ago) to completion count.
  final Map<int, int> last30DaysCompletion;
  final int highCount;
  final int mediumCount;
  final int lowCount;
  final double avgCompletionDays;
}

/// Computes task analytics from completed tasks.
final taskAnalyticsProvider = Provider<AsyncValue<TaskAnalyticsData>>((ref) {
  final tasksAsync = ref.watch(allTasksProvider);

  return tasksAsync.when(
    loading: () => const AsyncValue.loading(),
    error: (e, st) => AsyncValue.error(e, st),
    data: (tasks) {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      // Last 30 days completion rate
      final completionMap = <int, int>{};
      for (int i = -29; i <= 0; i++) {
        completionMap[i] = 0;
      }

      final completedTasks =
          tasks.where((t) => t.status == TaskStatus.completed).toList();

      for (final task in completedTasks) {
        final dayOffset = AppDateUtils.daysBetween(today, DateTime(
          task.updatedAt.year,
          task.updatedAt.month,
          task.updatedAt.day,
        ));
        if (dayOffset >= -29 && dayOffset <= 0) {
          completionMap[dayOffset] = (completionMap[dayOffset] ?? 0) + 1;
        }
      }

      // Priority breakdown (all tasks)
      int highCount = 0;
      int mediumCount = 0;
      int lowCount = 0;
      for (final task in tasks) {
        switch (task.priority) {
          case Priority.high:
            highCount++;
          case Priority.medium:
            mediumCount++;
          case Priority.low:
            lowCount++;
        }
      }

      // Average completion time
      double avgDays = 0;
      final tasksWithDueDate = completedTasks
          .where((t) => t.dueDate != null)
          .toList();
      if (tasksWithDueDate.isNotEmpty) {
        double totalDays = 0;
        for (final t in tasksWithDueDate) {
          totalDays +=
              t.updatedAt.difference(t.createdAt).inHours / 24.0;
        }
        avgDays = totalDays / tasksWithDueDate.length;
      }

      return AsyncValue.data(TaskAnalyticsData(
        last30DaysCompletion: completionMap,
        highCount: highCount,
        mediumCount: mediumCount,
        lowCount: lowCount,
        avgCompletionDays: avgDays,
      ));
    },
  );
});

// ══════════════════════════════════════════════════════════════════
// Habit analytics
// ══════════════════════════════════════════════════════════════════

class HabitAnalyticsData {
  const HabitAnalyticsData({
    required this.habitName,
    required this.colorHex,
    required this.completionDates,
    required this.currentStreak,
    required this.longestStreak,
    required this.consistencyPercentage,
  });

  final String habitName;
  final String colorHex;
  final List<DateTime> completionDates;
  final int currentStreak;
  final int longestStreak;
  final double consistencyPercentage;
}

/// Computes per-habit analytics.
final habitAnalyticsProvider =
    Provider<AsyncValue<List<HabitAnalyticsData>>>((ref) {
  final habitsAsync = ref.watch(allHabitsProvider);

  return habitsAsync.when(
    loading: () => const AsyncValue.loading(),
    error: (e, st) => AsyncValue.error(e, st),
    data: (habits) {
      final analytics = habits.map((h) {
        return HabitAnalyticsData(
          habitName: h.title,
          colorHex: h.colorHex,
          completionDates: h.completionDates,
          currentStreak: h.currentStreak,
          longestStreak: h.longestStreak,
          consistencyPercentage: h.consistencyPercentage,
        );
      }).toList();

      return AsyncValue.data(analytics);
    },
  );
});
