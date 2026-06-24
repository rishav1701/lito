import 'package:intl/intl.dart';

/// Date formatting and comparison utilities.
abstract final class AppDateUtils {
  static final DateFormat _dayMonth = DateFormat('d MMM');
  static final DateFormat _dayMonthYear = DateFormat('d MMM yyyy');
  static final DateFormat _time = DateFormat('h:mm a');
  static final DateFormat _fullDate = DateFormat('EEEE, d MMMM yyyy');
  static final DateFormat _monthDay = DateFormat('MMM d');

  /// Returns true if [date] is today.
  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  /// Returns true if [date] is yesterday.
  static bool isYesterday(DateTime date) {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return date.year == yesterday.year &&
        date.month == yesterday.month &&
        date.day == yesterday.day;
  }

  /// Returns true if [date] is tomorrow.
  static bool isTomorrow(DateTime date) {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return date.year == tomorrow.year &&
        date.month == tomorrow.month &&
        date.day == tomorrow.day;
  }

  /// Returns true if [date] is before today (ignoring time).
  static bool isOverdue(DateTime date) {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final dateDay = DateTime(date.year, date.month, date.day);
    return dateDay.isBefore(todayStart);
  }

  /// Returns true if [a] and [b] are the same calendar day.
  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  /// Returns a relative label for dates near today, or a formatted date.
  static String relativeDate(DateTime date) {
    if (isToday(date)) return 'Today';
    if (isTomorrow(date)) return 'Tomorrow';
    if (isYesterday(date)) return 'Yesterday';
    final now = DateTime.now();
    if (date.year == now.year) {
      return _dayMonth.format(date);
    }
    return _dayMonthYear.format(date);
  }

  /// Formats a date as "d MMM" (e.g. "15 Jun").
  static String shortDate(DateTime date) => _dayMonth.format(date);

  /// Formats a date as "d MMM yyyy".
  static String fullShortDate(DateTime date) => _dayMonthYear.format(date);

  /// Formats time as "3:30 PM".
  static String time(DateTime date) => _time.format(date);

  /// Formats as "Monday, 15 June 2026".
  static String fullDate(DateTime date) => _fullDate.format(date);

  /// Formats as "Jun 15".
  static String monthDay(DateTime date) => _monthDay.format(date);

  /// Returns the start of today (midnight).
  static DateTime get todayStart {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  /// Returns the end of today (23:59:59).
  static DateTime get todayEnd {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, 23, 59, 59);
  }

  /// Number of days between two dates.
  static int daysBetween(DateTime from, DateTime to) {
    final fromDate = DateTime(from.year, from.month, from.day);
    final toDate = DateTime(to.year, to.month, to.day);
    return toDate.difference(fromDate).inDays;
  }

  /// Greeting based on time of day.
  static String greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  /// Today's date formatted for the dashboard header.
  static String todayFormatted() {
    return _fullDate.format(DateTime.now());
  }
}
