import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/app_strings.dart';
import '../../core/utils/date_utils.dart';
import '../../core/widgets/empty_state_widget.dart';
import '../../core/widgets/priority_badge.dart';
import '../../domain/enums/task_status.dart';
import '../../domain/models/task.dart';
import 'add_edit_task_sheet.dart';
import 'tasks_provider.dart';

/// Task list screen with filter chips and grouped sections.
class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(taskFilterProvider);
    final tasksAsync = ref.watch(filteredTasksProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Title ──
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
              child: Text(
                AppStrings.navTasks,
                style: AppTypography.displayLarge,
              ),
            ),

            // ── Filter Chips ──
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                  horizontal: 20, vertical: 12),
              child: Row(
                children: TaskFilter.values.map((f) {
                  final isSelected = f == filter;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      selected: isSelected,
                      label: Text(_filterLabel(f)),
                      onSelected: (_) {
                        HapticFeedback.selectionClick();
                        ref.read(taskFilterProvider.notifier).state = f;
                      },
                      selectedColor: AppColors.accentPrimaryMuted,
                      checkmarkColor: AppColors.accentPrimary,
                      labelStyle: AppTypography.labelMedium.copyWith(
                        color: isSelected
                            ? AppColors.accentPrimary
                            : AppColors.textSecondary,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            // ── Task List ──
            Expanded(
              child: tasksAsync.when(
                loading: () => const Center(
                    child: CircularProgressIndicator(strokeWidth: 2)),
                error: (e, _) => Center(
                    child: Text('Error: $e',
                        style: AppTypography.bodyMedium)),
                data: (tasks) {
                  if (tasks.isEmpty) {
                    return EmptyStateWidget(
                      icon: Icons.check_circle_outline_rounded,
                      title: filter == TaskFilter.all
                          ? AppStrings.noTasks
                          : AppStrings.noPendingTasks,
                      subtitle: filter == TaskFilter.all
                          ? AppStrings.noTasksSubtitle
                          : AppStrings.noPendingTasksSubtitle,
                    );
                  }

                  // Group into pending + completed (only for "all" filter)
                  if (filter == TaskFilter.all) {
                    final pending = tasks
                        .where((t) =>
                            t.status == TaskStatus.pending)
                        .toList();
                    final completed = tasks
                        .where((t) =>
                            t.status == TaskStatus.completed)
                        .toList();

                    return ListView(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20),
                      children: [
                        if (pending.isNotEmpty) ...[
                          _SectionHeader(
                            title: AppStrings.pending,
                            count: pending.length,
                          ),
                          ...pending.map((t) =>
                              _TaskCard(key: ValueKey(t.id), task: t)),
                        ],
                        if (completed.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          _SectionHeader(
                            title: AppStrings.completed,
                            count: completed.length,
                          ),
                          ...completed.map((t) =>
                              _TaskCard(key: ValueKey(t.id), task: t)),
                        ],
                        const SizedBox(height: 100),
                      ],
                    );
                  }

                  return ListView.builder(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: tasks.length + 1,
                    itemBuilder: (context, index) {
                      if (index == tasks.length) {
                        return const SizedBox(height: 100);
                      }
                      return _TaskCard(
                        key: ValueKey(tasks[index].id),
                        task: tasks[index],
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          HapticFeedback.lightImpact();
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => const AddEditTaskSheet(),
          );
        },
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  String _filterLabel(TaskFilter f) {
    switch (f) {
      case TaskFilter.all:
        return AppStrings.all;
      case TaskFilter.pending:
        return AppStrings.pending;
      case TaskFilter.completed:
        return AppStrings.completed;
      case TaskFilter.overdue:
        return AppStrings.overdue;
    }
  }
}

// ══════════════════════════════════════════════════════════════════

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.count});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Row(
        children: [
          Text(title, style: AppTypography.titleSmall),
          const SizedBox(width: 8),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.backgroundElevated,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$count',
              style: AppTypography.labelSmall,
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════

class _TaskCard extends ConsumerWidget {
  const _TaskCard({super.key, required this.task});

  final Task task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isCompleted = task.status == TaskStatus.completed;
    final isOverdue =
        task.dueDate != null && AppDateUtils.isOverdue(task.dueDate!) && !isCompleted;

    return Dismissible(
      key: ValueKey('dismiss-${task.id}'),
      direction: DismissDirection.horizontal,
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: AppColors.warning.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.archive_rounded, color: AppColors.warning),
      ),
      secondaryBackground: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_rounded, color: AppColors.error),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.endToStart) {
          // Delete
          await ref.read(taskActionsProvider).deleteTask(task.id);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(AppStrings.taskDeleted),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
          return true;
        } else {
          // Archive
          await ref.read(taskActionsProvider).archiveTask(task);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(AppStrings.taskArchived),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
          return true;
        }
      },
      child: GestureDetector(
        onTap: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => AddEditTaskSheet(existingTask: task),
          );
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.backgroundCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border, width: 1),
          ),
          child: Row(
            children: [
              // Checkbox
              GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  ref.read(taskActionsProvider).toggleTaskStatus(task);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? AppColors.accentPrimary
                        : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isCompleted
                          ? AppColors.accentPrimary
                          : AppColors.textMuted,
                      width: isCompleted ? 0 : 2,
                      strokeAlign: BorderSide.strokeAlignInside,
                    ),
                  ),
                  child: isCompleted
                      ? const Icon(Icons.check_rounded,
                          color: Colors.white, size: 16)
                      : null,
                ),
              ),
              const SizedBox(width: 12),

              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 250),
                      style: isCompleted
                          ? AppTypography.titleSmall.copyWith(
                              decoration: TextDecoration.lineThrough,
                              color: AppColors.textMuted,
                            )
                          : AppTypography.titleSmall,
                      child: Text(
                        task.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        if (task.dueDate != null) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: isOverdue
                                  ? AppColors.overdue
                                      .withValues(alpha: 0.15)
                                  : AppDateUtils.isToday(task.dueDate!)
                                      ? AppColors.warning
                                          .withValues(alpha: 0.15)
                                      : AppColors.backgroundElevated,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              AppDateUtils.relativeDate(task.dueDate!),
                              style: AppTypography.labelSmall.copyWith(
                                fontSize: 10,
                                color: isOverdue
                                    ? AppColors.overdue
                                    : AppDateUtils.isToday(
                                            task.dueDate!)
                                        ? AppColors.warning
                                        : AppColors.textSecondary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                        PriorityBadge(priority: task.priority),
                      ],
                    ),
                  ],
                ),
              ),

              if (task.hasReminder)
                const Padding(
                  padding: EdgeInsets.only(left: 8),
                  child: Icon(Icons.notifications_active_rounded,
                      size: 16, color: AppColors.textMuted),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
