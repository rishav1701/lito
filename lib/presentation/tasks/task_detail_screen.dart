import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/app_strings.dart';
import '../../core/utils/date_utils.dart';
import '../../core/widgets/priority_badge.dart';
import '../../domain/enums/task_status.dart';
import 'tasks_provider.dart';

/// Full-screen task detail view.
class TaskDetailScreen extends ConsumerWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final String taskId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(allTasksProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: AppBar(
        title: const Text('Task Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () async {
              await ref.read(taskActionsProvider).deleteTask(taskId);
              if (context.mounted) Navigator.pop(context);
            },
          ),
        ],
      ),
      body: tasksAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator(strokeWidth: 2)),
        error: (e, _) =>
            Center(child: Text('Error: $e', style: AppTypography.bodyMedium)),
        data: (tasks) {
          final task = tasks.where((t) => t.id == taskId).firstOrNull;
          if (task == null) {
            return Center(
              child: Text('Task not found',
                  style: AppTypography.bodyMedium
                      .copyWith(color: AppColors.textMuted)),
            );
          }

          final isCompleted = task.status == TaskStatus.completed;
          final isOverdue = task.dueDate != null &&
              AppDateUtils.isOverdue(task.dueDate!) &&
              !isCompleted;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title + status
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        task.title,
                        style: AppTypography.headlineMedium.copyWith(
                          decoration: isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                          color: isCompleted
                              ? AppColors.textMuted
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    PriorityBadge(priority: task.priority),
                  ],
                ),
                const SizedBox(height: 16),

                // Status chip
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? AppColors.success.withValues(alpha: 0.15)
                        : isOverdue
                            ? AppColors.overdue.withValues(alpha: 0.15)
                            : AppColors.accentPrimary
                                .withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isCompleted
                        ? AppStrings.completed
                        : isOverdue
                            ? AppStrings.overdue
                            : AppStrings.pending,
                    style: AppTypography.labelMedium.copyWith(
                      color: isCompleted
                          ? AppColors.success
                          : isOverdue
                              ? AppColors.overdue
                              : AppColors.accentPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Description
                if (task.description != null &&
                    task.description!.isNotEmpty) ...[
                  _DetailRow(
                    icon: Icons.notes_rounded,
                    label: 'Description',
                    child: Text(
                      task.description!,
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                // Due date
                if (task.dueDate != null) ...[
                  _DetailRow(
                    icon: Icons.calendar_today_rounded,
                    label: AppStrings.dueDate,
                    child: Text(
                      AppDateUtils.fullDate(task.dueDate!),
                      style: AppTypography.bodyMedium.copyWith(
                        color: isOverdue
                            ? AppColors.overdue
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                // Reminder
                if (task.hasReminder && task.reminderAt != null) ...[
                  _DetailRow(
                    icon: Icons.notifications_active_rounded,
                    label: AppStrings.reminder,
                    child: Text(
                      '${AppDateUtils.relativeDate(task.reminderAt!)} at ${AppDateUtils.time(task.reminderAt!)}',
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                // Created
                _DetailRow(
                  icon: Icons.access_time_rounded,
                  label: 'Created',
                  child: Text(
                    AppDateUtils.fullDate(task.createdAt),
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // Toggle button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      ref.read(taskActionsProvider).toggleTaskStatus(task);
                    },
                    icon: Icon(isCompleted
                        ? Icons.replay_rounded
                        : Icons.check_rounded),
                    label: Text(isCompleted
                        ? 'Mark as Pending'
                        : 'Mark as Complete'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.child,
  });

  final IconData icon;
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.textMuted),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 4),
              child,
            ],
          ),
        ),
      ],
    );
  }
}
