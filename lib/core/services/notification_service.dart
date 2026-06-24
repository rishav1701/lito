import 'package:flutter/foundation.dart';

/// Manages local notifications for task reminders and daily habit reminders.
/// Currently a no-op stub — notifications can be re-enabled with a
/// web-compatible approach (e.g. the browser Notification API) in the future.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  bool _isInitialized = false;

  /// Initialize the notification plugin. Must be called before [runApp].
  Future<void> initialize() async {
    if (_isInitialized) return;
    _isInitialized = true;
    debugPrint('NotificationService: initialized (no-op stub)');
  }

  /// Request notification permissions.
  Future<bool> requestPermissions() async {
    return false;
  }

  /// Schedule an exact-time notification for a task reminder.
  Future<void> scheduleTaskReminder({
    required String taskId,
    required String title,
    required String body,
    required DateTime scheduledAt,
  }) async {
    debugPrint('NotificationService: scheduleTaskReminder($taskId) — no-op');
  }

  /// Cancel a scheduled notification by its ID.
  Future<void> cancelNotification(String id) async {
    debugPrint('NotificationService: cancelNotification($id) — no-op');
  }

  /// Schedule a daily repeating notification for a habit reminder.
  Future<void> scheduleDailyHabitReminder({
    required String habitId,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {
    debugPrint(
        'NotificationService: scheduleDailyHabitReminder($habitId) — no-op');
  }

  /// Cancel a habit's daily reminder.
  Future<void> cancelHabitReminder(String habitId) async {
    debugPrint('NotificationService: cancelHabitReminder($habitId) — no-op');
  }
}
