import '../../core/utils/date_utils.dart';
import '../../core/utils/streak_calculator.dart';
import '../enums/habit_frequency.dart';

/// Immutable domain model for a habit.
class Habit {
  const Habit({
    required this.id,
    required this.title,
    this.description,
    required this.frequency,
    this.targetDaysPerWeek,
    required this.completionDates,
    required this.currentStreak,
    required this.longestStreak,
    required this.colorHex,
    required this.iconCodePoint,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String? description;
  final HabitFrequency frequency;
  final int? targetDaysPerWeek;
  final List<DateTime> completionDates;
  final int currentStreak;
  final int longestStreak;
  final String colorHex;
  final int iconCodePoint;
  final DateTime createdAt;

  /// Consistency percentage: (unique completion days / total days since creation) * 100.
  double get consistencyPercentage {
    return StreakCalculator.consistencyPercentage(
      completionDates: completionDates,
      createdAt: createdAt,
    );
  }

  /// Whether the habit has been completed today.
  bool get isCompletedToday {
    return completionDates.any((d) => AppDateUtils.isToday(d));
  }

  /// Creates a copy with the given fields replaced.
  Habit copyWith({
    String? id,
    String? title,
    String? Function()? description,
    HabitFrequency? frequency,
    int? Function()? targetDaysPerWeek,
    List<DateTime>? completionDates,
    int? currentStreak,
    int? longestStreak,
    String? colorHex,
    int? iconCodePoint,
    DateTime? createdAt,
  }) {
    return Habit(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description != null ? description() : this.description,
      frequency: frequency ?? this.frequency,
      targetDaysPerWeek: targetDaysPerWeek != null
          ? targetDaysPerWeek()
          : this.targetDaysPerWeek,
      completionDates: completionDates ?? this.completionDates,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      colorHex: colorHex ?? this.colorHex,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Converts this habit to a Firestore-compatible map.
  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'frequency': frequency.name,
      'targetDaysPerWeek': targetDaysPerWeek,
      'completionDates':
          completionDates.map((d) => d.toIso8601String()).toList(),
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      'colorHex': colorHex,
      'iconCodePoint': iconCodePoint,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  /// Creates a Habit from a Firestore document snapshot.
  factory Habit.fromFirestore(String docId, Map<String, dynamic> data) {
    final rawDates = data['completionDates'] as List<dynamic>? ?? [];
    final completionDates = rawDates
        .map((e) => DateTime.parse(e as String))
        .toList()
      ..sort();

    return Habit(
      id: docId,
      title: data['title'] as String? ?? '',
      description: data['description'] as String?,
      frequency: HabitFrequency.values.firstWhere(
        (f) => f.name == data['frequency'],
        orElse: () => HabitFrequency.daily,
      ),
      targetDaysPerWeek: data['targetDaysPerWeek'] as int?,
      completionDates: completionDates,
      currentStreak: data['currentStreak'] as int? ?? 0,
      longestStreak: data['longestStreak'] as int? ?? 0,
      colorHex: data['colorHex'] as String? ?? '#6366F1',
      iconCodePoint: data['iconCodePoint'] as int? ?? 0xe3ae,
      createdAt: data['createdAt'] != null
          ? DateTime.parse(data['createdAt'] as String)
          : DateTime.now(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Habit &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          description == other.description &&
          frequency == other.frequency &&
          targetDaysPerWeek == other.targetDaysPerWeek &&
          currentStreak == other.currentStreak &&
          longestStreak == other.longestStreak &&
          colorHex == other.colorHex &&
          iconCodePoint == other.iconCodePoint;

  @override
  int get hashCode => Object.hash(
        id,
        title,
        description,
        frequency,
        targetDaysPerWeek,
        currentStreak,
        longestStreak,
        colorHex,
        iconCodePoint,
      );

  @override
  String toString() =>
      'Habit(id: $id, title: $title, frequency: $frequency, streak: $currentStreak)';
}
