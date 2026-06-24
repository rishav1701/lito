import '../utils/date_utils.dart';

/// Pure functions for calculating habit streaks and consistency.
abstract final class StreakCalculator {
  /// Calculates the current streak of consecutive days (backwards from today).
  ///
  /// For daily habits: counts consecutive calendar days ending today/yesterday.
  /// For weekly habits: counts consecutive weeks with at least [targetDaysPerWeek]
  /// completions.
  static int currentStreak({
    required List<DateTime> completionDates,
    required bool isDaily,
    int targetDaysPerWeek = 1,
  }) {
    if (completionDates.isEmpty) return 0;

    if (isDaily) {
      return _currentDailyStreak(completionDates);
    }
    return _currentWeeklyStreak(completionDates, targetDaysPerWeek);
  }

  /// Calculates the longest streak ever achieved.
  static int longestStreak({
    required List<DateTime> completionDates,
    required bool isDaily,
    int targetDaysPerWeek = 1,
  }) {
    if (completionDates.isEmpty) return 0;

    if (isDaily) {
      return _longestDailyStreak(completionDates);
    }
    return _longestWeeklyStreak(completionDates, targetDaysPerWeek);
  }

  /// Consistency percentage = (totalCompletions / totalDaysSinceCreation) * 100
  static double consistencyPercentage({
    required List<DateTime> completionDates,
    required DateTime createdAt,
  }) {
    final totalDays = AppDateUtils.daysBetween(createdAt, DateTime.now()) + 1;
    if (totalDays <= 0) return 0.0;

    // Count unique completion days
    final uniqueDays = <String>{};
    for (final date in completionDates) {
      uniqueDays.add('${date.year}-${date.month}-${date.day}');
    }
    return (uniqueDays.length / totalDays * 100).clamp(0.0, 100.0);
  }

  // ── Private: Daily streak helpers ──

  static int _currentDailyStreak(List<DateTime> dates) {
    final sorted = _sortedUniqueDays(dates);
    if (sorted.isEmpty) return 0;

    final today = DateTime.now();
    final todayNorm = DateTime(today.year, today.month, today.day);
    final yesterdayNorm = todayNorm.subtract(const Duration(days: 1));

    // Streak must include today or yesterday
    final lastDay = sorted.last;
    if (!AppDateUtils.isSameDay(lastDay, todayNorm) &&
        !AppDateUtils.isSameDay(lastDay, yesterdayNorm)) {
      return 0;
    }

    int streak = 1;
    for (int i = sorted.length - 2; i >= 0; i--) {
      final diff = sorted[i + 1].difference(sorted[i]).inDays;
      if (diff == 1) {
        streak++;
      } else {
        break;
      }
    }
    return streak;
  }

  static int _longestDailyStreak(List<DateTime> dates) {
    final sorted = _sortedUniqueDays(dates);
    if (sorted.isEmpty) return 0;

    int longest = 1;
    int current = 1;
    for (int i = 1; i < sorted.length; i++) {
      final diff = sorted[i].difference(sorted[i - 1]).inDays;
      if (diff == 1) {
        current++;
        if (current > longest) longest = current;
      } else {
        current = 1;
      }
    }
    return longest;
  }

  // ── Private: Weekly streak helpers ──

  static int _currentWeeklyStreak(List<DateTime> dates, int target) {
    final weekMap = _weekCompletionMap(dates);
    if (weekMap.isEmpty) return 0;

    final sortedWeeks = weekMap.keys.toList()..sort();
    final today = DateTime.now();
    final currentWeekKey = _weekKey(today);
    final lastWeekKey =
        _weekKey(today.subtract(const Duration(days: 7)));

    // Must include current or last week
    if (!sortedWeeks.contains(currentWeekKey) &&
        !sortedWeeks.contains(lastWeekKey)) {
      return 0;
    }

    int streak = 0;
    for (int i = sortedWeeks.length - 1; i >= 0; i--) {
      if ((weekMap[sortedWeeks[i]] ?? 0) >= target) {
        streak++;
      } else {
        break;
      }
    }
    return streak;
  }

  static int _longestWeeklyStreak(List<DateTime> dates, int target) {
    final weekMap = _weekCompletionMap(dates);
    if (weekMap.isEmpty) return 0;

    final sortedWeeks = weekMap.keys.toList()..sort();
    int longest = 0;
    int current = 0;
    for (final week in sortedWeeks) {
      if ((weekMap[week] ?? 0) >= target) {
        current++;
        if (current > longest) longest = current;
      } else {
        current = 0;
      }
    }
    return longest;
  }

  // ── Helpers ──

  static List<DateTime> _sortedUniqueDays(List<DateTime> dates) {
    final unique = <String, DateTime>{};
    for (final d in dates) {
      final key = '${d.year}-${d.month}-${d.day}';
      unique[key] = DateTime(d.year, d.month, d.day);
    }
    final sorted = unique.values.toList()..sort();
    return sorted;
  }

  static Map<String, int> _weekCompletionMap(List<DateTime> dates) {
    final map = <String, int>{};
    for (final d in dates) {
      final key = _weekKey(d);
      map[key] = (map[key] ?? 0) + 1;
    }
    return map;
  }

  /// Week key as "YYYY-WW" based on ISO week number.
  static String _weekKey(DateTime date) {
    // ISO week calculation
    final thursday = date.add(Duration(days: 4 - (date.weekday)));
    final jan1 = DateTime(thursday.year, 1, 1);
    final weekNum =
        ((thursday.difference(jan1).inDays) / 7).ceil() + 1;
    return '${thursday.year}-${weekNum.toString().padLeft(2, '0')}';
  }
}
