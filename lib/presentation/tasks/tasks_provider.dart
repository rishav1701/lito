import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/task_repository.dart';
import '../../data/repositories/habit_repository.dart';
import '../../domain/enums/priority.dart';
import '../../domain/models/task.dart';
import '../../core/services/notification_service.dart';

// ══════════════════════════════════════════════════════════════════
// Core providers (repositories)
// ══════════════════════════════════════════════════════════════════

/// Task repository provider (backed by Firestore).
final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepository();
});

/// Habit repository provider (backed by Firestore).
final habitRepositoryProvider = Provider<HabitRepository>((ref) {
  return HabitRepository();
});

// ══════════════════════════════════════════════════════════════════
// Task filter enum
// ══════════════════════════════════════════════════════════════════

enum TaskFilter { all, pending, completed, overdue }

/// Currently selected task filter.
final taskFilterProvider = StateProvider<TaskFilter>((ref) => TaskFilter.all);

// ══════════════════════════════════════════════════════════════════
// Stream providers for reactive task lists
// ══════════════════════════════════════════════════════════════════

/// All tasks (unfiltered).
final allTasksProvider = StreamProvider<List<Task>>((ref) {
  return ref.watch(taskRepositoryProvider).watchAllTasks();
});

/// Pending tasks only.
final pendingTasksProvider = StreamProvider<List<Task>>((ref) {
  return ref.watch(taskRepositoryProvider).watchPendingTasks();
});

/// Completed tasks only.
final completedTasksProvider = StreamProvider<List<Task>>((ref) {
  return ref.watch(taskRepositoryProvider).watchCompletedTasks();
});

/// Overdue tasks only.
final overdueTasksProvider = StreamProvider<List<Task>>((ref) {
  return ref.watch(taskRepositoryProvider).watchOverdueTasks();
});

/// Tasks due today.
final tasksDueTodayProvider = StreamProvider<List<Task>>((ref) {
  return ref.watch(taskRepositoryProvider).watchTasksDueToday();
});

/// Filtered tasks based on the selected filter.
final filteredTasksProvider = Provider<AsyncValue<List<Task>>>((ref) {
  final filter = ref.watch(taskFilterProvider);
  switch (filter) {
    case TaskFilter.all:
      return ref.watch(allTasksProvider);
    case TaskFilter.pending:
      return ref.watch(pendingTasksProvider);
    case TaskFilter.completed:
      return ref.watch(completedTasksProvider);
    case TaskFilter.overdue:
      return ref.watch(overdueTasksProvider);
  }
});

// ══════════════════════════════════════════════════════════════════
// Task mutations notifier
// ══════════════════════════════════════════════════════════════════

final taskActionsProvider =
    Provider<TaskActions>((ref) => TaskActions(ref));

class TaskActions {
  TaskActions(this._ref);
  final Ref _ref;

  TaskRepository get _repo => _ref.read(taskRepositoryProvider);

  Future<String> createTask({
    required String title,
    String? description,
    DateTime? dueDate,
    required Priority priority,
    bool hasReminder = false,
    DateTime? reminderAt,
  }) async {
    final id = await _repo.createTask(
      title: title,
      description: description,
      dueDate: dueDate,
      priority: priority,
      hasReminder: hasReminder,
      reminderAt: reminderAt,
    );

    if (hasReminder && reminderAt != null) {
      await NotificationService.instance.scheduleTaskReminder(
        taskId: id,
        title: 'Task Reminder',
        body: title,
        scheduledAt: reminderAt,
      );
    }

    return id;
  }

  Future<void> updateTask(Task task) async {
    await _repo.updateTask(task);

    if (task.hasReminder && task.reminderAt != null) {
      await NotificationService.instance.scheduleTaskReminder(
        taskId: task.id,
        title: 'Task Reminder',
        body: task.title,
        scheduledAt: task.reminderAt!,
      );
    } else {
      await NotificationService.instance.cancelNotification(task.id);
    }
  }

  Future<void> toggleTaskStatus(Task task) async {
    await _repo.toggleTaskStatus(task);
  }

  Future<void> archiveTask(Task task) async {
    await _repo.archiveTask(task);
    await NotificationService.instance.cancelNotification(task.id);
  }

  Future<void> deleteTask(String id) async {
    await _repo.deleteTask(id);
    await NotificationService.instance.cancelNotification(id);
  }
}
