// ignore_for_file: argument_type_not_assignable
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/app_strings.dart';
import '../../core/widgets/empty_state_widget.dart';
import '../../core/widgets/progress_ring.dart';
import '../../domain/models/habit.dart';
import 'add_edit_habit_sheet.dart';
import 'habits_provider.dart';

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
    return Icon(
      // ignore: non_const_argument_for_const_parameter
      IconData(codePoint, fontFamily: 'MaterialIcons'),
      color: color,
      size: size,
    );
  }
}

/// Habit list screen with cards showing progress, streaks, and one-tap completion.
class HabitsScreen extends ConsumerWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitsAsync = ref.watch(allHabitsProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: Text(
                AppStrings.navHabits,
                style: AppTypography.displayLarge,
              ),
            ),
            Expanded(
              child: habitsAsync.when(
                loading: () => const Center(
                    child: CircularProgressIndicator(strokeWidth: 2)),
                error: (e, _) => Center(
                    child: Text('Error: $e',
                        style: AppTypography.bodyMedium)),
                data: (habits) {
                  if (habits.isEmpty) {
                    return const EmptyStateWidget(
                      icon: Icons.loop_rounded,
                      title: AppStrings.noHabits,
                      subtitle: AppStrings.noHabitsSubtitle,
                    );
                  }
                  return ListView.separated(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: habits.length + 1,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      if (index == habits.length) {
                        return const SizedBox(height: 100);
                      }
                      return _HabitCard(habit: habits[index]);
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
            builder: (_) => const AddEditHabitSheet(),
          );
        },
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════

class _HabitCard extends ConsumerWidget {
  const _HabitCard({required this.habit});

  final Habit habit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = Color(
        int.tryParse(habit.colorHex.replaceFirst('#', '0xFF')) ??
            0xFF6366F1);
    final isCompleted = habit.isCompletedToday;

    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => AddEditHabitSheet(existingHabit: habit),
        );
      },
      onLongPress: () {
        HapticFeedback.mediumImpact();
        _showDeleteDialog(context, ref);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.backgroundCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border, width: 1),
        ),
        child: Row(
          children: [
            // Left accent bar
            Container(
              width: 4,
              height: 56,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 14),

            // Icon
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: _DynamicIcon(
                codePoint: habit.iconCodePoint,
                color: color,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),

            // Title + streak
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(habit.title,
                      style: AppTypography.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (habit.currentStreak > 0) ...[
                        const Icon(Icons.local_fire_department_rounded,
                            size: 14, color: AppColors.streakFire),
                        const SizedBox(width: 3),
                        Text(
                          '${habit.currentStreak}d ${AppStrings.currentStreak}',
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColors.streakFire,
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Text(
                        '${habit.consistencyPercentage.toStringAsFixed(0)}%',
                        style: AppTypography.labelSmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Progress ring
            ProgressRing(
              progress: isCompleted ? 1.0 : 0.0,
              size: 42,
              strokeWidth: 3.5,
              fillColor: color,
              child: isCompleted
                  ? Icon(Icons.check_rounded,
                      size: 18, color: color)
                  : null,
            ),
            const SizedBox(width: 10),

            // Mark complete button
            GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                final actions = ref.read(habitActionsProvider);
                if (isCompleted) {
                  actions.unmarkComplete(habit.id);
                } else {
                  actions.markComplete(habit.id);
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: isCompleted
                      ? color.withValues(alpha: 0.15)
                      : AppColors.accentPrimary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  isCompleted
                      ? AppStrings.completedToday
                      : AppStrings.markComplete,
                  style: AppTypography.labelMedium.copyWith(
                    color: isCompleted ? color : Colors.white,
                    fontSize: 11,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppStrings.delete,
            style: AppTypography.titleMedium),
        content: Text(
            'Delete "${habit.title}"? This cannot be undone.',
            style: AppTypography.bodyMedium),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () {
              ref.read(habitActionsProvider).deleteHabit(habit.id);
              Navigator.pop(ctx);
            },
            style: TextButton.styleFrom(
                foregroundColor: AppColors.error),
            child: const Text(AppStrings.delete),
          ),
        ],
      ),
    );
  }
}
