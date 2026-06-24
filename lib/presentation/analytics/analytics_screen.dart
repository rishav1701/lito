import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/app_strings.dart';
import '../../core/utils/date_utils.dart';
import '../../core/widgets/empty_state_widget.dart';
import 'analytics_provider.dart';

/// Analytics screen with task completion charts and habit heatmaps.
class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taskAnalytics = ref.watch(taskAnalyticsProvider);
    final habitAnalytics = ref.watch(habitAnalyticsProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                child: Text(
                  AppStrings.navAnalytics,
                  style: AppTypography.displayLarge,
                ),
              ),
            ),

            // ── Task Analytics ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Text(AppStrings.taskAnalytics,
                    style: AppTypography.titleMedium),
              ),
            ),
            SliverToBoxAdapter(
              child: taskAnalytics.when(
                loading: () => const SizedBox(
                  height: 200,
                  child: Center(
                      child:
                          CircularProgressIndicator(strokeWidth: 2)),
                ),
                error: (_, _) => const SizedBox.shrink(),
                data: (data) {
                  final hasData = data.highCount +
                          data.mediumCount +
                          data.lowCount >
                      0;
                  if (!hasData) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: EmptyStateWidget(
                        icon: Icons.bar_chart_rounded,
                        title: AppStrings.noData,
                        subtitle: AppStrings.noDataSubtitle,
                      ),
                    );
                  }
                  return Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        // Bar chart — last 30 days
                        _AnalyticsCard(
                          title: AppStrings.completionRate,
                          subtitle: AppStrings.last30Days,
                          child: SizedBox(
                            height: 180,
                            child:
                                _CompletionBarChart(data: data),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Priority donut + avg time
                        Row(
                          children: [
                            Expanded(
                              child: _AnalyticsCard(
                                title: AppStrings.tasksByPriority,
                                child: SizedBox(
                                  height: 140,
                                  child: _PriorityDonutChart(
                                      data: data),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _AnalyticsCard(
                                title: AppStrings.avgCompletionTime,
                                child: SizedBox(
                                  height: 140,
                                  child: Center(
                                    child: Column(
                                      mainAxisSize:
                                          MainAxisSize.min,
                                      children: [
                                        Text(
                                          data.avgCompletionDays
                                              .toStringAsFixed(1),
                                          style: AppTypography
                                              .displayLarge
                                              .copyWith(
                                            color: AppColors
                                                .accentPrimary,
                                          ),
                                        ),
                                        Text(
                                          AppStrings.days,
                                          style: AppTypography
                                              .labelSmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // ── Habit Analytics ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 8),
                child: Text(AppStrings.habitAnalytics,
                    style: AppTypography.titleMedium),
              ),
            ),
            SliverToBoxAdapter(
              child: habitAnalytics.when(
                loading: () => const SizedBox(
                  height: 200,
                  child: Center(
                      child:
                          CircularProgressIndicator(strokeWidth: 2)),
                ),
                error: (_, _) => const SizedBox.shrink(),
                data: (habits) {
                  if (habits.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: EmptyStateWidget(
                        icon: Icons.loop_rounded,
                        title: AppStrings.noData,
                        subtitle: 'Start tracking habits to see analytics',
                      ),
                    );
                  }
                  return Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: habits.map((h) {
                        final color = Color(int.tryParse(
                                h.colorHex
                                    .replaceFirst('#', '0xFF')) ??
                            0xFF6366F1);
                        return Padding(
                          padding:
                              const EdgeInsets.only(bottom: 12),
                          child: _AnalyticsCard(
                            title: h.habitName,
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                // Stats row
                                Row(
                                  children: [
                                    _StatChip(
                                      icon: Icons
                                          .local_fire_department_rounded,
                                      label:
                                          '${h.currentStreak}d ${AppStrings.currentStreak}',
                                      color:
                                          AppColors.streakFire,
                                    ),
                                    const SizedBox(width: 8),
                                    _StatChip(
                                      icon: Icons.emoji_events_rounded,
                                      label:
                                          '${h.longestStreak}d ${AppStrings.longestStreak}',
                                      color:
                                          AppColors.accentSecondary,
                                    ),
                                    const SizedBox(width: 8),
                                    _StatChip(
                                      icon: Icons
                                          .percent_rounded,
                                      label:
                                          '${h.consistencyPercentage.toStringAsFixed(0)}%',
                                      color: color,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),

                                // Heatmap
                                SizedBox(
                                  height: 90,
                                  child: _ContributionHeatmap(
                                    completionDates:
                                        h.completionDates,
                                    color: color,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  );
                },
              ),
            ),

            const SliverToBoxAdapter(
                child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
// Card wrapper
// ══════════════════════════════════════════════════════════════════

class _AnalyticsCard extends StatelessWidget {
  const _AnalyticsCard({
    required this.title,
    this.subtitle,
    required this.child,
  });

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.titleSmall),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(subtitle!,
                style: AppTypography.labelSmall),
          ],
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
// Bar chart — completion rate last 30 days
// ══════════════════════════════════════════════════════════════════

class _CompletionBarChart extends StatelessWidget {
  const _CompletionBarChart({required this.data});

  final TaskAnalyticsData data;

  @override
  Widget build(BuildContext context) {
    final entries = data.last30DaysCompletion.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    final maxY = entries.fold<int>(
            0, (max, e) => e.value > max ? e.value : max)
        .toDouble();

    return BarChart(
      BarChartData(
        maxY: maxY < 1 ? 1 : maxY + 1,
        barGroups: entries.asMap().entries.map((entry) {
          return BarChartGroupData(
            x: entry.key,
            barRods: [
              BarChartRodData(
                toY: entry.value.value.toDouble(),
                color: AppColors.accentPrimary,
                width: 6,
                borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(3)),
              ),
            ],
          );
        }).toList(),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 20,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                // Show label every 7 days
                if (index % 7 == 0 && index < entries.length) {
                  final dayOffset = entries[index].key;
                  final date = DateTime.now()
                      .add(Duration(days: dayOffset));
                  return Text(
                    AppDateUtils.shortDate(date),
                    style: AppTypography.labelSmall
                        .copyWith(fontSize: 9),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => AppColors.backgroundElevated,
            tooltipPadding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              return BarTooltipItem(
                '${rod.toY.toInt()} completed',
                AppTypography.labelSmall
                    .copyWith(color: AppColors.textPrimary),
              );
            },
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
// Donut chart — tasks by priority
// ══════════════════════════════════════════════════════════════════

class _PriorityDonutChart extends StatelessWidget {
  const _PriorityDonutChart({required this.data});

  final TaskAnalyticsData data;

  @override
  Widget build(BuildContext context) {
    final total = data.highCount + data.mediumCount + data.lowCount;
    if (total == 0) return const SizedBox.shrink();

    return PieChart(
      PieChartData(
        sectionsSpace: 2,
        centerSpaceRadius: 28,
        sections: [
          if (data.highCount > 0)
            PieChartSectionData(
              value: data.highCount.toDouble(),
              color: AppColors.priorityHigh,
              radius: 24,
              title: '${data.highCount}',
              titleStyle: AppTypography.labelSmall
                  .copyWith(color: Colors.white, fontSize: 10),
            ),
          if (data.mediumCount > 0)
            PieChartSectionData(
              value: data.mediumCount.toDouble(),
              color: AppColors.priorityMedium,
              radius: 24,
              title: '${data.mediumCount}',
              titleStyle: AppTypography.labelSmall
                  .copyWith(color: Colors.white, fontSize: 10),
            ),
          if (data.lowCount > 0)
            PieChartSectionData(
              value: data.lowCount.toDouble(),
              color: AppColors.priorityLow,
              radius: 24,
              title: '${data.lowCount}',
              titleStyle: AppTypography.labelSmall
                  .copyWith(color: Colors.white, fontSize: 10),
            ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
// GitHub-style contribution heatmap
// ══════════════════════════════════════════════════════════════════

class _ContributionHeatmap extends StatelessWidget {
  const _ContributionHeatmap({
    required this.completionDates,
    required this.color,
  });

  final List<DateTime> completionDates;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(double.infinity, 90),
      painter: _HeatmapPainter(
        completionDates: completionDates,
        color: color,
      ),
    );
  }
}

class _HeatmapPainter extends CustomPainter {
  _HeatmapPainter({
    required this.completionDates,
    required this.color,
  });

  final List<DateTime> completionDates;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const weeks = 12; // 12 weeks = ~3 months
    const daysPerWeek = 7;
    const gap = 3.0;

    final cellSize =
        (size.height - (daysPerWeek - 1) * gap) / daysPerWeek;
    final adjustedWidth =
        (size.width - (weeks - 1) * gap) / weeks;
    final finalCellSize =
        math.min(cellSize, adjustedWidth);

    // Build a set of completed day keys for fast lookup
    final completedDays = <String>{};
    for (final d in completionDates) {
      completedDays.add('${d.year}-${d.month}-${d.day}');
    }

    final today = DateTime.now();
    final startDate =
        today.subtract(const Duration(days: weeks * daysPerWeek - 1));

    for (int week = 0; week < weeks; week++) {
      for (int day = 0; day < daysPerWeek; day++) {
        final dayIndex = week * daysPerWeek + day;
        final date = startDate.add(Duration(days: dayIndex));
        final key = '${date.year}-${date.month}-${date.day}';
        final isCompleted = completedDays.contains(key);
        final isFuture = date.isAfter(today);

        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(
            week * (finalCellSize + gap),
            day * (finalCellSize + gap),
            finalCellSize,
            finalCellSize,
          ),
          const Radius.circular(2),
        );

        final paint = Paint()
          ..color = isFuture
              ? Colors.transparent
              : isCompleted
                  ? color
                  : AppColors.border.withValues(alpha: 0.4);

        canvas.drawRRect(rect, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _HeatmapPainter oldDelegate) {
    return oldDelegate.completionDates != completionDates ||
        oldDelegate.color != color;
  }
}

// ══════════════════════════════════════════════════════════════════

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: color,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
