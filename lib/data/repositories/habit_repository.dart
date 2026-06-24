import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/utils/streak_calculator.dart';
import '../../domain/enums/habit_frequency.dart';
import '../../domain/models/habit.dart';

/// Repository that manages habits in Firebase Firestore.
class HabitRepository {
  HabitRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _habitsRef =>
      _firestore.collection('habits');

  /// Watch all habits ordered by creation date (newest first).
  Stream<List<Habit>> watchAllHabits() {
    return _habitsRef
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => Habit.fromFirestore(doc.id, doc.data()))
            .toList());
  }

  /// Get a single habit by ID.
  Future<Habit?> getHabitById(String id) async {
    final doc = await _habitsRef.doc(id).get();
    if (!doc.exists || doc.data() == null) return null;
    return Habit.fromFirestore(doc.id, doc.data()!);
  }

  /// Create a new habit. Returns the new document ID.
  Future<String> createHabit({
    required String title,
    String? description,
    required HabitFrequency frequency,
    int? targetDaysPerWeek,
    required String colorHex,
    required int iconCodePoint,
  }) async {
    final habit = Habit(
      id: '', // placeholder, will be replaced by Firestore doc ID
      title: title,
      description: description,
      frequency: frequency,
      targetDaysPerWeek: targetDaysPerWeek,
      completionDates: [],
      currentStreak: 0,
      longestStreak: 0,
      colorHex: colorHex,
      iconCodePoint: iconCodePoint,
      createdAt: DateTime.now(),
    );
    final docRef = await _habitsRef.add(habit.toFirestore());
    return docRef.id;
  }

  /// Update an existing habit's metadata (not completion dates).
  Future<bool> updateHabit(Habit habit) async {
    try {
      await _habitsRef.doc(habit.id).update({
        'title': habit.title,
        'description': habit.description,
        'frequency': habit.frequency.name,
        'targetDaysPerWeek': habit.targetDaysPerWeek,
        'colorHex': habit.colorHex,
        'iconCodePoint': habit.iconCodePoint,
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Mark a habit as completed for today.
  ///
  /// Adds today's date to completionDates (if not already present),
  /// recalculates streaks, and persists.
  Future<bool> markHabitComplete(String habitId) async {
    final habit = await getHabitById(habitId);
    if (habit == null) return false;

    final dates = List<DateTime>.from(habit.completionDates);
    final today = DateTime.now();
    final todayNorm = DateTime(today.year, today.month, today.day);

    // Check if already completed today
    final alreadyDone = dates.any((d) =>
        d.year == todayNorm.year &&
        d.month == todayNorm.month &&
        d.day == todayNorm.day);

    if (alreadyDone) return true;

    dates.add(todayNorm);
    final isDaily = habit.frequency == HabitFrequency.daily;
    final target = habit.targetDaysPerWeek ?? 1;

    final newCurrentStreak = StreakCalculator.currentStreak(
      completionDates: dates,
      isDaily: isDaily,
      targetDaysPerWeek: target,
    );
    final newLongestStreak = StreakCalculator.longestStreak(
      completionDates: dates,
      isDaily: isDaily,
      targetDaysPerWeek: target,
    );

    try {
      await _habitsRef.doc(habitId).update({
        'completionDates': dates.map((d) => d.toIso8601String()).toList(),
        'currentStreak': newCurrentStreak,
        'longestStreak': newLongestStreak,
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Undo today's completion for a habit.
  Future<bool> unmarkHabitComplete(String habitId) async {
    final habit = await getHabitById(habitId);
    if (habit == null) return false;

    final dates = List<DateTime>.from(habit.completionDates);
    final today = DateTime.now();
    dates.removeWhere((d) =>
        d.year == today.year &&
        d.month == today.month &&
        d.day == today.day);

    final isDaily = habit.frequency == HabitFrequency.daily;
    final target = habit.targetDaysPerWeek ?? 1;

    final newCurrentStreak = StreakCalculator.currentStreak(
      completionDates: dates,
      isDaily: isDaily,
      targetDaysPerWeek: target,
    );
    final newLongestStreak = StreakCalculator.longestStreak(
      completionDates: dates,
      isDaily: isDaily,
      targetDaysPerWeek: target,
    );

    try {
      await _habitsRef.doc(habitId).update({
        'completionDates': dates.map((d) => d.toIso8601String()).toList(),
        'currentStreak': newCurrentStreak,
        'longestStreak': newLongestStreak,
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Delete a habit by ID.
  Future<void> deleteHabit(String id) async {
    await _habitsRef.doc(id).delete();
  }
}
